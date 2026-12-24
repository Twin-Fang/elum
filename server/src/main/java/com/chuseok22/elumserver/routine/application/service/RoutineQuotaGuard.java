package com.chuseok22.elumserver.routine.application.service;

import com.chuseok22.elumserver.ai.core.AiCallType;
import com.chuseok22.elumserver.ai.infrastructure.repository.AiCallLogRepository;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.credit.application.service.CreditPolicyService;
import com.chuseok22.elumserver.license.application.service.EntitlementService;
import com.chuseok22.elumserver.license.core.Entitlement;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.routine.infrastructure.repository.RoutineRepository;
import java.time.Clock;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.TemporalAdjusters;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

/**
 * 요금제 한도를 일과 생성 길목에서 확인한다. {@code RoutineRequestCooldownGuard} 옆에 선다.
 *
 * <p>쿨다운이 "짧은 시간에 몰아치는 것"을 막는다면 여기는 "오늘·이번 주에 얼마나 썼는가"를
 * 본다. 하루 한도는 하루에 터지는 비용을, 주간 한도는 한 주 총량을 묶는다.
 * 둘 다 -1 이면 꺼진다.
 *
 * <p>집계 실패 > 막음(fail-closed, {@code ROUTINE_QUOTA_UNAVAILABLE}, 다시 시도 가능).
 * 일과 글 무료 요금제는 이 한도가 AI 글 비용의 유일한 방어선 (#1110, #1192). 무제한 한도는 세지 않음
 */
@Slf4j
@Component
public class RoutineQuotaGuard {

  private final EntitlementService entitlementService;
  private final AiCallLogRepository aiCallLogRepository;
  private final RoutineRepository routineRepository;
  /// 크레딧이 켜져 있으면 하루·주간 횟수 대신 크레딧이 사용량을 묶는다.
  private final CreditPolicyService creditPolicyService;
  /// 하루·주 경계를 정하는 시계. 테스트가 요일을 고정할 수 있게 밖에서 받는다.
  private final Clock clock;

  // 생성자가 둘이라 스프링이 쓸 것을 명시한다. 빠뜨리면 서버가 뜨지 않는다.
  @Autowired
  public RoutineQuotaGuard(
    EntitlementService entitlementService, AiCallLogRepository aiCallLogRepository,
    RoutineRepository routineRepository, CreditPolicyService creditPolicyService
  ) {
    this(entitlementService, aiCallLogRepository, routineRepository, creditPolicyService, Clock.systemDefaultZone());
  }

  RoutineQuotaGuard(
    EntitlementService entitlementService, AiCallLogRepository aiCallLogRepository,
    RoutineRepository routineRepository, CreditPolicyService creditPolicyService, Clock clock
  ) {
    this.entitlementService = entitlementService;
    this.aiCallLogRepository = aiCallLogRepository;
    this.routineRepository = routineRepository;
    this.creditPolicyService = creditPolicyService;
    this.clock = clock;
  }

  public void guard(String memberId) {
    // 플랜을 한 번만 읽어 모든 검사가 함께 쓴다. 검사마다 구독을 다시 조회하면
    // 일과 생성 한 번에 쿼리가 검사 수만큼 늘어난다.
    PlanType plan = entitlementService.planOf(memberId);
    // 크레딧이 켜져 있으면 하루·주간 횟수는 보지 않는다 — 크레딧 예약이 대신 막는다.
    // 보유 일과 최대 수는 저장 공간 한도라 크레딧과 무관하게 남긴다.
    // 일과 글 무료 요금제는 크레딧이 글 몫을 못 묶으므로 크레딧이 켜져 있어도 횟수를 센다 (#1110)
    if (!isCreditEnabled() || entitlementService.isAllowed(plan, Entitlement.ROUTINE_CREATE_FREE)) {
      // 주간을 먼저 본다. 주간이 다 찼는데 하루 한도로 거절하면 "내일 다시" 라고 안내하게
      // 되는데, 내일도 막힌다.
      guardCreateCount(memberId, plan, Entitlement.ROUTINE_CREATE_PER_WEEK, weekStart(),
        ErrorCode.ROUTINE_CREATE_LIMIT_EXCEEDED);
      guardCreateCount(memberId, plan, Entitlement.ROUTINE_CREATE_PER_DAY, dayStart(),
        ErrorCode.ROUTINE_CREATE_DAILY_LIMIT_EXCEEDED);
    }
    guardOwnedCount(memberId, plan);
  }

  /**
   * 크레딧 정책이 켜져 있는가. 정책을 못 읽으면 꺼진 것으로 보고 횟수 한도를 건다 —
   * 한도 없이 열어 두는 쪽보다 낫고, 어차피 뒤이은 크레딧 예약이 장부 오류로 막는다.
   */
  private boolean isCreditEnabled() {
    try {
      return creditPolicyService.current().isEnabled();
    } catch (Exception e) {
      log.warn("[routine quota] credit policy lookup failed, applying legacy count limit", e);
      return false;
    }
  }

  /**
   * {@code from} 이후 몇 개나 만들었는가. 하루·주간 한도가 기간만 바꿔 함께 쓴다.
   *
   * <p>일과 표가 아니라 AI 호출 기록을 센다. <b>일과를 지우면 행이 사라져 우회되기
   * 때문</b>이다 — 만들고 지우고 다시 만들면 보유 개수는 그대로인데 비용은 그때마다
   * 나간다. 호출 기록은 지워지지 않으므로 실제로 쓴 것을 센다.
   *
   * <p><b>제공자를 가리지 않고 센다.</b> 텍스트 제공자는 관리자 화면에서 바뀐다. 한 제공자
   * 유형만 세면 바꾸는 순간 사용량이 0 이 되어 한도가 풀린다.
   */
  private void guardCreateCount(
    String memberId, PlanType plan, Entitlement limit, LocalDateTime from, ErrorCode onExceeded
  ) {
    if (isUnlimited(plan, limit)) {
      return;
    }
    long used;
    try {
      used = aiCallLogRepository
        .countByMemberIdAndCallTypeInAndSuccessIsTrueAndCreatedAtGreaterThanEqual(
          memberId, AiCallType.routineCreateTypes(), from);
    } catch (Exception e) {
      throw quotaUnavailable(memberId, limit, e);
    }
    if (!entitlementService.isWithinLimit(plan, limit, used)) {
      log.info("[routine quota] creation limit exceeded : memberId={}, limit={}, used={}", memberId, limit, used);
      throw new CustomException(onExceeded);
    }
  }

  private void guardOwnedCount(String memberId, PlanType plan) {
    if (isUnlimited(plan, Entitlement.ROUTINE_MAX_COUNT)) {
      return;
    }
    long owned;
    try {
      owned = routineRepository.countByCreatedByAndIsExampleFalse(memberId);
    } catch (Exception e) {
      throw quotaUnavailable(memberId, Entitlement.ROUTINE_MAX_COUNT, e);
    }
    if (!entitlementService.isWithinLimit(plan, Entitlement.ROUTINE_MAX_COUNT, owned)) {
      log.info("[routine quota] owned routine limit exceeded : memberId={}, owned={}", memberId, owned);
      throw new CustomException(ErrorCode.ROUTINE_COUNT_LIMIT_EXCEEDED);
    }
  }

  private boolean isUnlimited(PlanType plan, Entitlement limit) {
    return entitlementService.limitOf(plan, limit) == Entitlement.UNLIMITED;
  }

  // 집계 실패 > 거절 (예외 원인은 로그에만)
  private CustomException quotaUnavailable(String memberId, Entitlement limit, Exception cause) {
    log.warn("[routine quota] rejected 503 : count failed, member={}, limit={}, cause={}",
      memberId, limit, cause.getClass().getSimpleName(), cause);
    return new CustomException(ErrorCode.ROUTINE_QUOTA_UNAVAILABLE);
  }

  /**
   * 이번 주 월요일 0시.
   *
   * <p>타임존을 고정하지 않고 시스템 기본을 쓴다. 비교 대상인 {@code createdAt}이
   * {@code @CreatedDate}로 같은 기준에서 찍히기 때문이다 — 여기만 다른 타임존을 쓰면
   * 주 경계가 어긋난다.
   */
  LocalDateTime weekStart() {
    return LocalDate.now(clock)
      .with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY))
      .atStartOfDay();
  }

  /// 오늘 0시. 주 경계와 같은 시계를 쓴다 — 운영은 컨테이너 TZ=Asia/Seoul 이라 한국 시각 0시다.
  LocalDateTime dayStart() {
    return LocalDate.now(clock).atStartOfDay();
  }
}
