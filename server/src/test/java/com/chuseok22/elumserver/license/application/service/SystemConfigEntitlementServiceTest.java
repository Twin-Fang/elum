package com.chuseok22.elumserver.license.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.license.core.AppliedPlan;
import com.chuseok22.elumserver.license.core.Entitlement;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.license.core.SubscriptionStatus;
import com.chuseok22.elumserver.license.infrastructure.entity.Subscription;
import com.chuseok22.elumserver.license.infrastructure.repository.SubscriptionRepository;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.IntStream;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;

@ExtendWith(MockitoExtension.class)
class SystemConfigEntitlementServiceTest {

  private static final String MEMBER_ID = "m1";

  @Mock
  private SubscriptionRepository subscriptionRepository;

  @Mock
  private SubscriptionService subscriptionService;

  @Mock
  private SystemConfigService systemConfigService;

  @Mock
  private MemberProPromotion memberProPromotion;

  @Mock
  private PurchasedCreditChecker purchasedCreditChecker;

  @InjectMocks
  private SystemConfigEntitlementService entitlementService;

  private Subscription subscription(PlanType plan, SubscriptionStatus status, LocalDateTime expiresAt) {
    Subscription s = new Subscription();
    s.setPlan(plan);
    s.setStatus(status);
    s.setExpiresAt(expiresAt);
    return s;
  }

  // --- 플랜 판정 ---

  @Test
  @DisplayName("구독 행이 없으면 Free다 — 기존 회원을 옮기지 않아도 되는 이유")
  void noSubscription_isFree() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.FREE);
  }

  // --- 선물·신규가입 체험 (구독 없이 받는 Pro) ---

  private Subscription signupFreeRow() {
    Subscription row = subscription(PlanType.FREE, SubscriptionStatus.ACTIVE, null);
    row.setSource(SubscriptionSource.SIGNUP);
    return row;
  }

  private void givenPromotion(Optional<MemberProPromotion.Promotion> promotion) {
    lenient().when(memberProPromotion.findPromotion(eq(MEMBER_ID), any(), any())).thenReturn(promotion);
  }

  private static Optional<MemberProPromotion.Promotion> trialEndingIn30Days() {
    return Optional.of(new MemberProPromotion.Promotion(SubscriptionSource.PROMO, LocalDateTime.now().plusDays(30)));
  }

  @Test
  @DisplayName("혜택 대상이고 구독 행이 없으면 Pro 다")
  void promotion_appliesWithoutRow() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    givenPromotion(trialEndingIn30Days());

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.PRO);
  }

  @Test
  @DisplayName("가입 때 만든 기본 Free 행이 있어도 혜택을 받는다 — 행 없음만 보면 가입 체험을 아무도 못 받는다")
  void promotion_appliesToDefaultSignupRow() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.of(signupFreeRow()));
    givenPromotion(trialEndingIn30Days());

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.PRO);
  }

  @Test
  @DisplayName("혜택 대상이 아니거나 기간이 끝났으면 기본 Free 행은 Free 그대로다")
  void promotion_notTarget_defaultRowStaysFree() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.of(signupFreeRow()));
    givenPromotion(Optional.empty());

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.FREE);
  }

  @Test
  @DisplayName("관리자 수동 Pro 가 끝난 기존 가입자는 선물로 Pro 다 — 수동 행이 선물을 가려 Free 로 떨어지던 문제(#1500)")
  void endedManualPro_withGift_isPro() {
    Subscription endedManual = subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, LocalDateTime.now().minusDays(1));
    endedManual.setSource(SubscriptionSource.MANUAL);
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.of(endedManual));
    givenPromotion(Optional.of(new MemberProPromotion.Promotion(SubscriptionSource.PRO_GIFT, LocalDateTime.now().plusDays(80))));

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.PRO);
  }

  @Test
  @DisplayName("이용 중인 Pro는 Pro다")
  void activePro_isPro() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.PRO);
  }

  @Test
  @DisplayName("만료된 Pro는 Free로 떨어진다")
  void expiredPro_isFree() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.of(
      subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, LocalDateTime.now().minusDays(1))));

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.FREE);
  }

  @Test
  @DisplayName("구독 조회가 실패해도 막지 않고 Free로 계속한다")
  void repositoryFailure_isFree() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenThrow(new RuntimeException("DB 장애"));

    assertThat(entitlementService.planOf(MEMBER_ID)).isEqualTo(PlanType.FREE);
  }

  @Test
  @DisplayName("회원 식별자가 없으면 조회 없이 Free다")
  void blankMemberId_isFreeWithoutQuery() {
    assertThat(entitlementService.planOf(null)).isEqualTo(PlanType.FREE);
    assertThat(entitlementService.planOf(" ")).isEqualTo(PlanType.FREE);
  }

  // --- 적용 요금제: 출처와 종료 시각 (관리자 화면 배지) ---

  @Test
  @DisplayName("적용 요금제는 planOf 와 같은 판정에 출처·종료 시각을 붙인다 — 구독 행 출처, 선물, 체험, Free")
  void appliedPlanOf_carriesSourceAndEnd() {
    LocalDateTime proEndsAt = LocalDateTime.now().plusDays(5);
    Subscription manualPro = subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, proEndsAt);
    manualPro.setSource(SubscriptionSource.MANUAL);
    when(subscriptionRepository.findByMemberId("manual")).thenReturn(Optional.of(manualPro));
    when(subscriptionRepository.findByMemberId("gift")).thenReturn(Optional.empty());
    when(subscriptionRepository.findByMemberId("free")).thenReturn(Optional.of(signupFreeRow()));
    LocalDateTime giftEndsAt = LocalDateTime.now().plusDays(80);
    when(memberProPromotion.findPromotion(eq("gift"), any(), any()))
      .thenReturn(Optional.of(new MemberProPromotion.Promotion(SubscriptionSource.PRO_GIFT, giftEndsAt)));
    when(memberProPromotion.findPromotion(eq("free"), any(), any())).thenReturn(Optional.empty());

    assertThat(entitlementService.appliedPlanOf("manual")).isEqualTo(AppliedPlan.pro(SubscriptionSource.MANUAL, proEndsAt));
    assertThat(entitlementService.appliedPlanOf("gift")).isEqualTo(AppliedPlan.pro(SubscriptionSource.PRO_GIFT, giftEndsAt));
    assertThat(entitlementService.appliedPlanOf("free")).isEqualTo(AppliedPlan.FREE);
    // 구독 행이 이미 Pro 면 선물·체험은 묻지 않는다 (구독이 우선)
    verify(memberProPromotion, never()).findPromotion(eq("manual"), any(), any());
  }

  @Test
  @DisplayName("일괄 판정은 구독 행을 한 번에 읽고, 지금 Pro 구독이 아닌 회원만 선물·체험 판정에 넘긴다 — 회원마다 단건 조회하지 않는다")
  void appliedPlansOf_readsSubscriptionsOnce_askingPromotionOnlyForNonProSubscribers() {
    Subscription manualPro = subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null);
    manualPro.setSource(SubscriptionSource.MANUAL);
    Subscription endedPro = subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, LocalDateTime.now().minusDays(1));
    endedPro.setSource(SubscriptionSource.MANUAL);
    Map<String, Subscription> rows = Map.of("manual", manualPro, "ended", endedPro);
    LocalDateTime giftEndsAt = LocalDateTime.now().plusDays(80);
    when(subscriptionService.findAllByMemberIds(List.of("manual", "ended", "gift", "free"))).thenReturn(rows);
    when(memberProPromotion.findPromotions(eq(List.of("ended", "gift", "free")), eq(rows), any()))
      .thenReturn(Map.of("gift", new MemberProPromotion.Promotion(SubscriptionSource.PRO_GIFT, giftEndsAt)));

    Map<String, AppliedPlan> plans = entitlementService.appliedPlansOf(List.of("manual", "ended", "gift", "free", "gift", " "));

    assertThat(plans).containsOnlyKeys("manual", "ended", "gift", "free");
    assertThat(plans.get("manual")).isEqualTo(AppliedPlan.pro(SubscriptionSource.MANUAL, null));
    assertThat(plans.get("ended")).isEqualTo(AppliedPlan.FREE);
    assertThat(plans.get("gift")).isEqualTo(AppliedPlan.pro(SubscriptionSource.PRO_GIFT, giftEndsAt));
    assertThat(plans.get("free")).isEqualTo(AppliedPlan.FREE);
    verify(subscriptionRepository, never()).findByMemberId(any());
  }

  @Test
  @DisplayName("일괄 판정은 회원을 1000명씩 끊어 조회한다 — 한 번에 너무 많은 IN 값을 넘기지 않는다")
  void appliedPlansOf_splitsLargeBatchesIntoChunks() {
    List<String> memberIds = IntStream.range(0, SystemConfigEntitlementService.BATCH_QUERY_CHUNK_SIZE + 1)
      .mapToObj(index -> "m" + index).toList();
    when(subscriptionService.findAllByMemberIds(any())).thenReturn(Map.of());
    when(memberProPromotion.findPromotions(any(), any(), any())).thenReturn(Map.of());

    Map<String, AppliedPlan> plans = entitlementService.appliedPlansOf(memberIds);

    assertThat(plans).hasSize(memberIds.size());
    verify(subscriptionService, times(2)).findAllByMemberIds(any());
  }

  @Test
  @DisplayName("일괄 판정의 조회 실패는 Free 로 바꾸지 않고 예외로 알린다 — 관리자 숫자가 조용히 틀리지 않게")
  void appliedPlansOf_failureIsNotHiddenAsFree() {
    when(subscriptionService.findAllByMemberIds(any())).thenThrow(new RuntimeException("DB 장애"));

    assertThatThrownBy(() -> entitlementService.appliedPlansOf(List.of("m1")))
      .isInstanceOf(RuntimeException.class).hasMessage("DB 장애");
  }

  // --- 권한 조회 ---

  @Test
  @DisplayName("플랜에 맞는 설정 키를 읽는다")
  void readsConfigKeyOfCurrentPlan() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    when(systemConfigService.getBoolean(ConfigKey.PRO_AI_IMAGE_GENERATION)).thenReturn(true);

    assertThat(entitlementService.isAllowed(MEMBER_ID, Entitlement.AI_IMAGE_GENERATION)).isTrue();
  }

  // --- Pro 검문 ---

  @Test
  @DisplayName("Pro 검문: 꺼진 플랜은 그 기능의 403 코드로 거절, 켜진 플랜은 통과")
  void requireAllowed_rejectsWithEntitlementCode() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    assertThatThrownBy(() -> entitlementService.requireAllowed(MEMBER_ID, Entitlement.WEEKLY_REPORT))
      .isInstanceOf(CustomException.class)
      .hasFieldOrPropertyWithValue("errorCode", ErrorCode.WEEKLY_REPORT_NOT_ALLOWED);

    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    when(systemConfigService.getBoolean(ConfigKey.PRO_WEEKLY_REPORT)).thenReturn(true);
    assertThatCode(() -> entitlementService.requireAllowed(MEMBER_ID, Entitlement.WEEKLY_REPORT))
      .doesNotThrowAnyException();
  }

  @Test
  @DisplayName("Pro 검문 거절 코드 표: 기능 6개 > 각자의 403 코드 (앱이 코드로 안내 문구를 고름), 검문 대상 아닌 권한은 호출 오류")
  void rejectionCodeTable_mapsEachGatedEntitlement() {
    Map<Entitlement, ErrorCode> expectedRejectionCodes = Map.of(
      Entitlement.AI_IMAGE_GENERATION, ErrorCode.AI_IMAGE_NOT_ALLOWED,
      Entitlement.WEEKLY_REPORT, ErrorCode.WEEKLY_REPORT_NOT_ALLOWED,
      Entitlement.ROUTINE_SCHEDULE, ErrorCode.ROUTINE_SCHEDULE_NOT_ALLOWED,
      Entitlement.GUARDIAN_VOICE, ErrorCode.GUARDIAN_VOICE_NOT_ALLOWED,
      Entitlement.ROUTINE_MEMORY, ErrorCode.ROUTINE_MEMORY_PRO_REQUIRED,
      Entitlement.CARD_SPLIT, ErrorCode.CARD_SPLIT_PRO_REQUIRED);

    expectedRejectionCodes.forEach((entitlement, code) -> {
      assertThat(entitlement.rejectionCode()).as(entitlement.name()).isEqualTo(code);
      assertThat(code.getStatus()).isEqualTo(HttpStatus.FORBIDDEN);
    });
    assertThatThrownBy(Entitlement.ADS_REMOVED::rejectionCode).isInstanceOf(IllegalStateException.class);
  }

  // --- 한도 판정 ---

  @Test
  @DisplayName("-1은 무제한이라 사용량이 아무리 많아도 통과한다")
  void unlimited_alwaysWithin() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    when(systemConfigService.getInt(any())).thenReturn(Entitlement.UNLIMITED);

    assertThat(entitlementService.isWithinLimit(
      MEMBER_ID, Entitlement.ROUTINE_CREATE_PER_WEEK, 9_999)).isTrue();
  }

  @Test
  @DisplayName("한도 미만이면 통과하고 도달하면 막는다")
  void limitBoundary() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    when(systemConfigService.getInt(any())).thenReturn(5);

    assertThat(entitlementService.isWithinLimit(
      MEMBER_ID, Entitlement.ROUTINE_CREATE_PER_WEEK, 4)).isTrue();
    assertThat(entitlementService.isWithinLimit(
      MEMBER_ID, Entitlement.ROUTINE_CREATE_PER_WEEK, 5)).isFalse();
  }

  @Test
  @DisplayName("0이면 한 번도 못 쓴다")
  void zeroLimit_blocksEverything() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    when(systemConfigService.getInt(any())).thenReturn(0);

    assertThat(entitlementService.isWithinLimit(
      MEMBER_ID, Entitlement.ROUTINE_CREATE_PER_WEEK, 0)).isFalse();
  }

  @Test
  @DisplayName("-1이 아닌 이상한 음수가 들어와도 사용자를 막지 않는다")
  void invalidNegativeLimit_passesThrough() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    when(systemConfigService.getInt(any())).thenReturn(-7);

    assertThat(entitlementService.isWithinLimit(
      MEMBER_ID, Entitlement.ROUTINE_CREATE_PER_WEEK, 100)).isTrue();
  }

  @Test
  @DisplayName("하루 한도는 플랜별 하루 설정 키를 읽는다 — 주간 키와 섞이지 않는다 (#368)")
  void dailyLimit_readsDailyKeyOfPlan() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    when(systemConfigService.getInt(ConfigKey.FREE_ROUTINE_CREATE_PER_DAY)).thenReturn(5);
    lenient().when(systemConfigService.getInt(ConfigKey.FREE_ROUTINE_CREATE_PER_WEEK)).thenReturn(1);

    assertThat(entitlementService.isWithinLimit(
      MEMBER_ID, Entitlement.ROUTINE_CREATE_PER_DAY, 3)).isTrue();
  }

  @Test
  @DisplayName("Pro 의 하루 한도는 Pro 하루 키를 읽는다")
  void dailyLimit_proReadsProKey() {
    when(systemConfigService.getInt(ConfigKey.PRO_ROUTINE_CREATE_PER_DAY)).thenReturn(2);

    assertThat(entitlementService.isWithinLimit(
      PlanType.PRO, Entitlement.ROUTINE_CREATE_PER_DAY, 2)).isFalse();
  }

  // --- 스냅샷 ---

  @Test
  @DisplayName("스냅샷에 하루 한도가 실린다")
  void snapshot_includesDailyLimit() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(3);
    when(systemConfigService.getInt(ConfigKey.FREE_ROUTINE_CREATE_PER_DAY)).thenReturn(2);

    EntitlementSnapshot snapshot = entitlementService.snapshot(MEMBER_ID);

    assertThat(snapshot.routineCreatePerDay()).isEqualTo(2);
    assertThat(snapshot.routineCreatePerWeek()).isEqualTo(3);
  }

  @Test
  @DisplayName("스냅샷은 현재 플랜의 값으로 채워진다")
  void snapshot_usesCurrentPlanValues() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(3);
    when(systemConfigService.getBoolean(ConfigKey.FREE_AI_IMAGE_GENERATION)).thenReturn(true);

    EntitlementSnapshot snapshot = entitlementService.snapshot(MEMBER_ID);

    assertThat(snapshot.plan()).isEqualTo(PlanType.FREE);
    assertThat(snapshot.aiImageGeneration()).isTrue();
    assertThat(snapshot.adsRemoved()).isFalse();
    assertThat(snapshot.routineCreatePerWeek()).isEqualTo(3);
  }

  @Test
  @DisplayName("스냅샷의 카드 내보내기 권한은 Pro 키를 읽는다 (Free 는 워터마크가 남는다)")
  void snapshot_cardExportReadsPlanKeys() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_CARD_EXPORT_WITHOUT_WATERMARK)).thenReturn(true);
    when(systemConfigService.getBoolean(ConfigKey.PRO_CARD_EXPORT_ALL_THEMES)).thenReturn(true);

    EntitlementSnapshot snapshot = entitlementService.snapshot(MEMBER_ID);

    assertThat(snapshot.cardExportWithoutWatermark()).isTrue();
    assertThat(snapshot.cardExportAllThemes()).isTrue();
  }

  @Test
  @DisplayName("카드 내보내기 형태·배치: Free 는 기본 꺼짐(카드 한 장씩만), Pro 키가 켜지면 Pro 는 전부 고른다")
  void snapshot_cardExportAllLayoutsReadsPlanKey() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_CARD_EXPORT_ALL_LAYOUTS)).thenReturn(true);

    EntitlementSnapshot snapshot = entitlementService.snapshot(MEMBER_ID);

    assertThat(snapshot.cardExportAllLayouts()).isTrue();
    assertThat(ConfigKey.FREE_CARD_EXPORT_ALL_LAYOUTS.getDefaultValue()).isEqualTo("false");
    assertThat(ConfigKey.PRO_CARD_EXPORT_ALL_LAYOUTS.getDefaultValue()).isEqualTo("true");
  }

  @Test
  @DisplayName("스냅샷의 주간 리포트 권한은 그 플랜 키를 읽는다 (관리자가 Free 키를 켜면 Free 도 보인다)")
  void snapshot_weeklyReportReadsPlanKey() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.FREE_WEEKLY_REPORT)).thenReturn(true);

    EntitlementSnapshot snapshot = entitlementService.snapshot(MEMBER_ID);

    assertThat(snapshot.plan()).isEqualTo(PlanType.FREE);
    assertThat(snapshot.weeklyReport()).isTrue();
  }

  @Test
  @DisplayName("스냅샷의 요일별 반복 일과 권한은 플랜 키를 읽는다 (Free 기본 꺼짐 · Pro 켜짐)")
  void snapshot_routineScheduleReadsPlanKeys() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_ROUTINE_SCHEDULE)).thenReturn(true);

    assertThat(entitlementService.snapshot(MEMBER_ID).routineSchedule()).isTrue();
    assertThat(ConfigKey.FREE_ROUTINE_SCHEDULE.getDefaultValue()).isEqualTo("false");
    assertThat(ConfigKey.PRO_ROUTINE_SCHEDULE.getDefaultValue()).isEqualTo("true");
  }

  @Test
  @DisplayName("스냅샷의 보호자 목소리 권한은 요금제 키를 읽는다 (Free 는 꺼짐, 앱이 녹음 칸을 숨긴다)")
  void snapshot_guardianVoiceReadsPlanKeys() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_GUARDIAN_VOICE)).thenReturn(true);

    assertThat(entitlementService.snapshot(MEMBER_ID).guardianVoice()).isTrue();
  }

  @Test
  @DisplayName("AI 메모 권한은 Free·Pro 모두 기본 꺼짐 — 개인정보처리방침(#1079) 시행 전 배포만으로 메모가 만들어지면 안 된다 (#1082)")
  void routineMemory_isOffByDefaultForBothPlans() {
    assertThat(ConfigKey.FREE_ROUTINE_MEMORY.getDefaultValue()).isEqualTo("false");
    assertThat(ConfigKey.PRO_ROUTINE_MEMORY.getDefaultValue()).isEqualTo("false");
  }

  @Test
  @DisplayName("카드 나누기 권한은 Free·Pro 모두 기본 꺼짐 — 배포만으로 AI 호출이 열리면 안 된다")
  void cardSplit_isOffByDefaultForBothPlans() {
    assertThat(ConfigKey.FREE_CARD_SPLIT.getDefaultValue()).isEqualTo("false");
    assertThat(ConfigKey.PRO_CARD_SPLIT.getDefaultValue()).isEqualTo("false");
  }

  @Test
  @DisplayName("스냅샷 cardSplit 은 플랜 키를 읽는다 — Pro 켬이면 Pro 회원만 true")
  void snapshot_cardSplitReadsPlanKeys() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_CARD_SPLIT)).thenReturn(true);

    assertThat(entitlementService.snapshot(MEMBER_ID).cardSplit()).isTrue();
    assertThat(entitlementService.planSnapshot(PlanType.FREE).cardSplit()).isFalse();
  }

  @Test
  @DisplayName("지운 설정의 권한 필드는 이름을 남기고 값이 고정이다 — 설정 값을 켜 둬도 바뀌지 않는다 (출시된 앱 계약)")
  void snapshot_removedLimitFieldsAreFixed() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(true);
    lenient().when(systemConfigService.getInt(any())).thenReturn(7);

    EntitlementSnapshot snapshot = entitlementService.snapshot(MEMBER_ID);

    assertThat(snapshot.profileMaxCount()).isEqualTo(-1);
    assertThat(snapshot.historyRetentionDays()).isEqualTo(-1);
    assertThat(snapshot.imageHighQuality()).isFalse();
  }

  @Test
  @DisplayName("스냅샷의 그림 권한은 플랜 키를 읽고, 기본값은 다시 그리기 무료만 Pro 켜짐이다 (#1075)")
  void snapshot_imageEntitlementsReadPlanKeys() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_IMAGE_REGENERATE_FREE)).thenReturn(true);

    EntitlementSnapshot snapshot = entitlementService.snapshot(MEMBER_ID);

    assertThat(snapshot.imageRegenerateFree()).isTrue();
    assertThat(snapshot.imageHighQuality()).isFalse();
    assertThat(ConfigKey.FREE_IMAGE_REGENERATE_FREE.getDefaultValue()).isEqualTo("false");
    assertThat(ConfigKey.PRO_IMAGE_REGENERATE_FREE.getDefaultValue()).isEqualTo("true");
    assertThat(ConfigKey.IMAGE_REGENERATE_FREE_DAILY_CAP.getDefaultValue()).isEqualTo("5");
  }

  @Test
  @DisplayName("일과 생성 글 무료 권한은 플랜 키를 읽고 기본값은 Pro 만 켜짐, Pro 하루 일과 생성 횟수 기본은 무제한 그대로 (#1110)")
  void snapshot_routineCreateFreeReadsPlanKeys() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_ROUTINE_CREATE_FREE)).thenReturn(true);

    assertThat(entitlementService.snapshot(MEMBER_ID).routineCreateFree()).isTrue();
    assertThat(Entitlement.ROUTINE_CREATE_FREE.configKeyFor(PlanType.FREE)).isEqualTo(ConfigKey.FREE_ROUTINE_CREATE_FREE);
    assertThat(ConfigKey.FREE_ROUTINE_CREATE_FREE.getDefaultValue()).isEqualTo("false");
    assertThat(ConfigKey.PRO_ROUTINE_CREATE_FREE.getDefaultValue()).isEqualTo("true");
    assertThat(ConfigKey.PRO_ROUTINE_CREATE_PER_DAY.getDefaultValue()).isEqualTo("-1");
  }

  // --- 광고 항상 노출 회원 ---

  private void givenProWithAdsRemoved(String alwaysShownMemberIds) {
    when(subscriptionRepository.findByMemberId(MEMBER_ID))
      .thenReturn(Optional.of(subscription(PlanType.PRO, SubscriptionStatus.ACTIVE, null)));
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(false);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    lenient().when(systemConfigService.getBoolean(ConfigKey.PRO_ADS_REMOVED)).thenReturn(true);
    lenient().when(systemConfigService.getString(ConfigKey.ADS_ALWAYS_SHOWN_MEMBER_IDS)).thenReturn(alwaysShownMemberIds);
  }

  @Test
  @DisplayName("목록에 있는 회원은 Pro여도 광고가 제거되지 않는다")
  void adsAlwaysShown_listedProMember_adsNotRemoved() {
    givenProWithAdsRemoved("other, m1");

    assertThat(entitlementService.snapshot(MEMBER_ID).adsRemoved()).isFalse();
    assertThat(entitlementService.isAllowed(MEMBER_ID, Entitlement.ADS_REMOVED)).isFalse();
  }

  @Test
  @DisplayName("목록에 없는 Pro 회원은 광고 제거가 유지된다")
  void adsAlwaysShown_unlistedProMember_adsRemoved() {
    givenProWithAdsRemoved("other1,other2");

    assertThat(entitlementService.snapshot(MEMBER_ID).adsRemoved()).isTrue();
    assertThat(entitlementService.isAllowed(MEMBER_ID, Entitlement.ADS_REMOVED)).isTrue();
  }

  @Test
  @DisplayName("공백과 빈 항목이 섞인 목록도 읽는다")
  void adsAlwaysShown_listWithSpacesAndEmptyEntries() {
    givenProWithAdsRemoved(" , other ,  m1  ,, ");

    assertThat(entitlementService.snapshot(MEMBER_ID).adsRemoved()).isFalse();
  }

  @Test
  @DisplayName("목록이 비었거나 공백뿐이면 동작이 바뀌지 않는다")
  void adsAlwaysShown_blankList_unchanged() {
    givenProWithAdsRemoved("  ");

    assertThat(entitlementService.snapshot(MEMBER_ID).adsRemoved()).isTrue();
  }

  // 깨지면: 관리자가 끈 Pro 권한(예 PRO_ROUTINE_MEMORY)을 요금제 화면이 Pro 혜택으로 계속 팖 (#1165)
  @Test
  @DisplayName("Pro 요금제 권한 한 벌은 회원과 무관하게 PRO_* 설정값을 그대로 따른다")
  void planSnapshot_followsProConfigValues() {
    lenient().when(systemConfigService.getBoolean(any())).thenReturn(true);
    lenient().when(systemConfigService.getInt(any())).thenReturn(-1);
    when(systemConfigService.getBoolean(ConfigKey.PRO_ROUTINE_MEMORY)).thenReturn(false);

    EntitlementSnapshot proPlan = entitlementService.planSnapshot(PlanType.PRO);

    assertThat(proPlan.plan()).isEqualTo(PlanType.PRO);
    assertThat(proPlan.routineMemory()).isFalse();
    assertThat(proPlan.weeklyReport()).isTrue();
    assertThat(proPlan.adsRemoved()).isTrue();
  }

  // --- 구매 크레딧이 있으면 Free 도 AI 그림 ---

  private void givenFreeWithAiImageOff() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    when(systemConfigService.getBoolean(ConfigKey.FREE_AI_IMAGE_GENERATION)).thenReturn(false);
  }

  @Test
  @DisplayName("구매 크레딧이 남은 Free 는 AI 그림이 허용된다 — 막으면 산 크레딧으로 그림을 못 그린다")
  void freeWithPurchasedCredit_isAllowedAiImage() {
    givenFreeWithAiImageOff();
    when(purchasedCreditChecker.hasUsablePurchasedCredit(MEMBER_ID)).thenReturn(true);

    assertThat(entitlementService.isAllowed(MEMBER_ID, Entitlement.AI_IMAGE_GENERATION)).isTrue();
    assertThatCode(() -> entitlementService.requireAllowed(MEMBER_ID, Entitlement.AI_IMAGE_GENERATION))
      .doesNotThrowAnyException();
    assertThat(entitlementService.snapshot(MEMBER_ID).aiImageGeneration()).isTrue();
  }

  @Test
  @DisplayName("구매 크레딧을 다 쓴 Free 는 AI 그림이 다시 거절된다")
  void freeWithoutPurchasedCredit_isRejectedAiImage() {
    givenFreeWithAiImageOff();
    when(purchasedCreditChecker.hasUsablePurchasedCredit(MEMBER_ID)).thenReturn(false);

    assertThat(entitlementService.isAllowed(MEMBER_ID, Entitlement.AI_IMAGE_GENERATION)).isFalse();
    assertThat(entitlementService.snapshot(MEMBER_ID).aiImageGeneration()).isFalse();
  }

  @Test
  @DisplayName("요금제가 AI 그림을 허용하면 구매분을 조회하지 않는다 — 내 정보 조회마다 불리는 길에 쿼리를 더하지 않는다")
  void planAllowsAiImage_doesNotQueryPurchasedCredit() {
    when(subscriptionRepository.findByMemberId(MEMBER_ID)).thenReturn(Optional.empty());
    when(systemConfigService.getBoolean(ConfigKey.FREE_AI_IMAGE_GENERATION)).thenReturn(true);

    assertThat(entitlementService.isAllowed(MEMBER_ID, Entitlement.AI_IMAGE_GENERATION)).isTrue();
    org.mockito.Mockito.verifyNoInteractions(purchasedCreditChecker);
  }
}
