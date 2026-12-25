package com.chuseok22.elumserver.admin.infrastructure.security;

import com.chuseok22.elumserver.common.infrastructure.constant.SecurityPaths;
import com.chuseok22.elumserver.common.infrastructure.store.SharedStateStore;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.Duration;
import java.util.List;
import java.util.Locale;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpMethod;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * 관리자 로그인 시도 제한: 15분 안에 접속 주소별 100회, 접속 주소+아이디별 20회, 아이디별 50회 (#1102)
 * 로그인 성공 시 기록 초기화(AdminLoginSuccessHandler) > 실패만 쌓임
 * 접속 주소는 앞단 프록시가 덮어쓰는 X-Real-IP 만 믿음 (X-Forwarded-For 는 요청자가 앞부분을 채울 수 있음)
 * 한도 초과 > 인증을 거치지 않고 로그인 화면으로 되돌림 (거부된 시도는 창에 남기지 않아 시간이 지나면 풀림)
 */
@Slf4j
@RequiredArgsConstructor
public class AdminLoginAttemptFilter extends OncePerRequestFilter {

  // 허용 횟수 (마지막 성공 뒤 시도만 남는다: 테스트·이전 도구가 자주 드나들어도 막히지 않게)
  // 주소+아이디 상한이 아이디 상한보다 낮아야 한 곳에서의 시도만으로 계정이 잠기지 않는다
  private static final int MAX_ATTEMPTS_PER_CLIENT = 100;
  private static final int MAX_ATTEMPTS_PER_CLIENT_USERNAME = 20;
  private static final int MAX_ATTEMPTS_PER_USERNAME = 50;
  private static final Duration ATTEMPT_WINDOW = Duration.ofMinutes(15);
  private static final String CLIENT_KEY_PREFIX = "admin-login:client:";
  private static final String CLIENT_USERNAME_KEY_PREFIX = "admin-login:client-user:";
  private static final String USERNAME_KEY_PREFIX = "admin-login:user:";
  private static final String CLIENT_ADDRESS_HEADER = "X-Real-IP";
  // IPv6 최대 45자, 그보다 긴 값은 잘라 열쇠 크기를 묶는다
  private static final int MAX_CLIENT_KEY_LENGTH = 64;
  private static final String USERNAME_PARAMETER = "username";
  // 열쇠 길이 상한: 긴 아이디로 메모리를 채우지 못하게 한다
  private static final int MAX_USERNAME_KEY_LENGTH = 100;
  // 로그에 남길 아이디 길이 상한
  private static final int MAX_LOGGED_USERNAME_LENGTH = 50;
  // login.html 이 이 파라미터로 잠김 안내를 띄운다
  public static final String LOCKED_REDIRECT_PATH = SecurityPaths.ADMIN_LOGIN + "?locked";

  private final SharedStateStore sharedStateStore;

  @Override
  protected boolean shouldNotFilter(HttpServletRequest request) {
    boolean isLoginSubmit = HttpMethod.POST.matches(request.getMethod())
      && SecurityPaths.ADMIN_LOGIN.equals(request.getServletPath());
    return !isLoginSubmit;
  }

  @Override
  protected void doFilterInternal(
    HttpServletRequest request,
    HttpServletResponse response,
    FilterChain filterChain
  ) throws ServletException, IOException {
    String normalizedUsername = normalizeUsername(request.getParameter(USERNAME_PARAMETER));
    List<String> keys = toAttemptKeys(clientAddressOf(request), normalizedUsername);
    long now = System.currentTimeMillis();
    // 좁은 것부터 확인: 앞에서 거절되면 아이디별 횟수는 늘지 않는다 (순서 = 주소, 주소+아이디, 아이디)
    boolean isAttemptAllowed =
      sharedStateStore.tryRecordInWindow(keys.get(0), ATTEMPT_WINDOW, MAX_ATTEMPTS_PER_CLIENT, now)
        && sharedStateStore.tryRecordInWindow(keys.get(1), ATTEMPT_WINDOW, MAX_ATTEMPTS_PER_CLIENT_USERNAME, now)
        && sharedStateStore.tryRecordInWindow(keys.get(2), ATTEMPT_WINDOW, MAX_ATTEMPTS_PER_USERNAME, now);

    if (!isAttemptAllowed) {
      log.warn("[admin login] rejected 302 : too many attempts, username={}", sanitizeForLog(normalizedUsername));
      response.sendRedirect(request.getContextPath() + LOCKED_REDIRECT_PATH);
      return;
    }
    filterChain.doFilter(request, response);
  }

  /// 로그인 요청 > 시도 기록 열쇠들 (성공 처리기가 같은 열쇠로 기록을 지운다)
  static List<String> attemptKeysOf(HttpServletRequest request) {
    return toAttemptKeys(clientAddressOf(request), normalizeUsername(request.getParameter(USERNAME_PARAMETER)));
  }

  private static List<String> toAttemptKeys(String clientAddress, String normalizedUsername) {
    return List.of(
      CLIENT_KEY_PREFIX + clientAddress,
      CLIENT_USERNAME_KEY_PREFIX + clientAddress + " " + normalizedUsername,
      USERNAME_KEY_PREFIX + normalizedUsername);
  }

  // 프록시가 넣어 준 주소, 없으면(프록시 없는 로컬 실행) 연결 주소
  private static String clientAddressOf(HttpServletRequest request) {
    String address = request.getHeader(CLIENT_ADDRESS_HEADER);
    if (address == null || address.isBlank()) {
      address = request.getRemoteAddr();
    }
    String trimmed = address == null ? "" : address.trim();
    return trimmed.length() > MAX_CLIENT_KEY_LENGTH ? trimmed.substring(0, MAX_CLIENT_KEY_LENGTH) : trimmed;
  }

  // 대소문자 변형으로 횟수를 피해 가지 못하게 소문자로 통일
  private static String normalizeUsername(String rawUsername) {
    if (rawUsername == null) {
      return "";
    }
    String normalized = rawUsername.trim().toLowerCase(Locale.ROOT);
    return normalized.length() > MAX_USERNAME_KEY_LENGTH
      ? normalized.substring(0, MAX_USERNAME_KEY_LENGTH)
      : normalized;
  }

  // 로그용 값 정리 (제어문자·비ASCII > ?, 50자 제한)
  private String sanitizeForLog(String value) {
    String printable = value.replaceAll("[^\\x20-\\x7E]", "?");
    return printable.length() > MAX_LOGGED_USERNAME_LENGTH
      ? printable.substring(0, MAX_LOGGED_USERNAME_LENGTH)
      : printable;
  }
}
