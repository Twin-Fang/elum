package com.chuseok22.elumserver.common.application.alert;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.List;
import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

/**
 * 소셜 로그인 실패 급증 판정: 실패 1건 기록 > 창 밖 정리 > 창 안 건수가 기준 이상이면 알림 (#1733)
 * 대상: 로그인 요청의 4xx 만 (5xx 는 ServerErrorSurgeDetector). 가입 0명은 알리지 않음 (이용자가 적어 오경보)
 */
@Component
public class LoginFailureSurgeDetector {

  // 소셜 로그인 매핑 경로 (AuthController)
  private static final String SOCIAL_LOGIN_PATH_TEMPLATE = "/api/auth/oauth/{provider}";
  // 알림 기준: 10분 안에 실패 5건 (한 사람의 한두 번 재시도는 넘기고, 막힌 상태만 잡음)
  static final int FAILURE_THRESHOLD = 5;
  private static final Duration WINDOW = Duration.ofMinutes(10);
  private static final String SURGE_CAUSE_KEY = "login";

  private final Clock clock;
  private final Deque<Instant> failures = new ArrayDeque<>();

  @Autowired
  public LoginFailureSurgeDetector() {
    this(Clock.systemUTC());
  }

  LoginFailureSurgeDetector(Clock clock) {
    this.clock = clock;
  }

  /** 응답 1건 기록 > 기준 이상이면 알림 */
  public synchronized Optional<IncidentAlert> record(int status, String pathTemplate) {
    if (status < 400 || status >= 500 || !SOCIAL_LOGIN_PATH_TEMPLATE.equals(pathTemplate)) {
      return Optional.empty();
    }
    Instant now = clock.instant();
    failures.addLast(now);
    Instant cutoff = now.minus(WINDOW);
    while (!failures.isEmpty() && failures.peekFirst().isBefore(cutoff)) {
      failures.pollFirst();
    }
    // 메모리 상한: 기준 판정에 필요한 만큼만 보관
    while (failures.size() > FAILURE_THRESHOLD) {
      failures.pollFirst();
    }
    if (failures.size() < FAILURE_THRESHOLD) {
      return Optional.empty();
    }
    return Optional.of(new IncidentAlert(IncidentAlertType.LOGIN_FAILURE_SURGE, SURGE_CAUSE_KEY, List.of(
      new IncidentAlert.Detail("건수", "최근 " + WINDOW.toMinutes() + "분 " + FAILURE_THRESHOLD + "건 이상"),
      new IncidentAlert.Detail("마지막 응답", String.valueOf(status))
    )));
  }
}
