package com.chuseok22.elumserver.link.application.controller;

import com.chuseok22.elumserver.auth.application.dto.response.TokenResponse;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.link.application.dto.request.RedeemLinkRequest;
import com.chuseok22.elumserver.link.application.dto.response.LinkCodeResponse;
import com.chuseok22.elumserver.link.application.dto.response.LinkStatusResponse;
import com.chuseok22.elumserver.link.application.service.DeviceLinkService;
import com.chuseok22.elumserver.link.application.service.RedeemRateLimiter;
import com.chuseok22.elumserver.common.infrastructure.jwt.LinkRole;
import com.chuseok22.elumserver.member.application.service.Caller;
import com.chuseok22.logging.annotation.LogMonitoring;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/device-links")
@RequiredArgsConstructor
public class DeviceLinkController implements DeviceLinkControllerDocs {

  private final DeviceLinkService deviceLinkService;
  private final RedeemRateLimiter rateLimiter;

  @Override
  // 응답에 연결 암호 원문이 있어 결과 로그 끔
  @LogMonitoring(logResult = false, logExecutionTime = true)
  @PostMapping
  public ResponseEntity<LinkCodeResponse> issue(
    Authentication authentication,
    @RequestHeader(value = Caller.PROFILE_HEADER, required = false) String profileId
  ) {
    requireGuardian(authentication);
    return ResponseEntity.ok(deviceLinkService.issue(Caller.from(authentication, profileId)));
  }

  @Override
  @LogMonitoring(logParameters = false, logResult = false, logExecutionTime = true)
  @GetMapping
  public ResponseEntity<LinkStatusResponse> status(
    Authentication authentication,
    @RequestHeader(value = Caller.PROFILE_HEADER, required = false) String profileId
  ) {
    return ResponseEntity.ok(deviceLinkService.status(Caller.from(authentication, profileId)));
  }

  @Override
  @LogMonitoring(logExecutionTime = true)
  @DeleteMapping("/{linkId}")
  public ResponseEntity<Void> revoke(Authentication authentication, @PathVariable String linkId) {
    requireGuardian(authentication);
    deviceLinkService.revoke(authentication.getName(), linkId);
    return ResponseEntity.noContent().build();
  }

  /**
   * 이룸이 휴대폰이 자기 연결을 끊는다. 이룸이 휴대폰의 설정(로그아웃·회원 탈퇴)이 부른다.
   *
   * <p>{@code /{linkId}} 보다 앞에 있어도 되는 리터럴 경로다 — Spring 은 변수 경로보다 리터럴을 먼저 고른다.
   * 어느 연결인지는 토큰의 연결 ID 가 정하므로 요청에는 아무것도 싣지 않는다.
   */
  @Override
  @LogMonitoring(logExecutionTime = true)
  @DeleteMapping("/current")
  public ResponseEntity<Void> revokeCurrent(Authentication authentication) {
    // URL 규칙은 보호자도 이 경로까지 들여보낸다 — 코드가 있는 403 으로 답하려고 여기서 막는다.
    if (!isElumi(authentication)) {
      throw new CustomException(ErrorCode.DEVICE_LINK_ONLY_FOR_ELUMI);
    }
    deviceLinkService.revokeCurrent(Caller.from(authentication));
    return ResponseEntity.noContent().build();
  }

  /**
   * 이룸이 휴대폰이 암호를 넣는다. 인증 없이 열려 있어 속도 제한을 먼저 통과해야 한다.
   *
   * <p>암호는 로그에 남기지 않으므로 {@code logParameters}를 켜지 않는다.
   */
  @Override
  // 요청에 암호, 응답에 토큰이 있어 파라미터·결과 로그 끔
  @LogMonitoring(logParameters = false, logResult = false, logExecutionTime = true)
  @PostMapping("/redeem")
  public ResponseEntity<TokenResponse> redeem(
    Authentication authentication,
    @RequestBody @Valid RedeemLinkRequest request, HttpServletRequest http
  ) {
    // 주소 헤더는 위조될 수 있어 계정 단위 횟수도 함께 제한 (#1693)
    if (!rateLimiter.tryAcquire(callerKey(http)) || !rateLimiter.tryAcquire("member:" + authentication.getName())) {
      throw new CustomException(ErrorCode.DEVICE_LINK_TOO_MANY_ATTEMPTS);
    }
    return ResponseEntity.ok(deviceLinkService.redeem(request.code(), request.deviceName()));
  }

  /**
   * 이룸이 휴대폰에서는 연결을 만들거나 끊을 수 없다.
   *
   * <p>토큰만 보면 보호자와 memberId가 같아서, 막지 않으면 이룸이 휴대폰이 자기 연결을
   * 끊거나 새 암호를 뿌릴 수 있다.
   */
  private void requireGuardian(Authentication authentication) {
    if (isElumi(authentication)) {
      throw new CustomException(ErrorCode.DEVICE_LINK_FORBIDDEN_FOR_ELUMI);
    }
  }

  private boolean isElumi(Authentication authentication) {
    return authentication.getAuthorities().stream()
      .map(GrantedAuthority::getAuthority)
      .anyMatch(LinkRole.ELUMI.authority()::equals);
  }

  /** 프록시 뒤라 원격 주소가 전부 같을 수 있다. X-Real-IP가 있으면 그것을 쓴다. */
  private String callerKey(HttpServletRequest http) {
    String real = http.getHeader("X-Real-IP");
    if (real != null && !real.isBlank()) {
      return real;
    }
    String forwarded = http.getHeader("X-Forwarded-For");
    if (forwarded != null && !forwarded.isBlank()) {
      return forwarded.split(",")[0].trim();
    }
    return http.getRemoteAddr();
  }
}
