package com.chuseok22.elumserver.license.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyCollection;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.license.core.AppliedPlan;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.license.core.SubscriptionStatus;
import com.chuseok22.elumserver.license.infrastructure.entity.Subscription;
import com.chuseok22.elumserver.license.infrastructure.repository.SubscriptionRepository;
import com.chuseok22.elumserver.member.application.service.MemberSignupTimeService;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

/**
 * 관리자 화면의 일괄 판정과 앱의 단건 판정이 같은 결과를 내는지: 깨지면 관리자 화면이 앱과 다른 요금제를 보이거나(#1623, #1626),
 * 목록 한 페이지가 회원 수만큼 쿼리를 낸다
 * 선물·체험·구독 규칙은 진짜 구현을 쓰고, 구독 행·가입 시각·설정 읽기만 경계 가짜
 */
class AppliedPlanBatchParityTest {

  private static final LocalDateTime GIFT_ENDS_AT = LocalDateTime.of(2099, 5, 20, 0, 0);
  private static final LocalDateTime STORE_ENDS_AT = LocalDateTime.of(2099, 1, 1, 0, 0);
  private static final LocalDateTime TRIAL_SIGNUP_AT = LocalDateTime.of(2098, 6, 1, 0, 0);
  private static final int TRIAL_GRANT_DAYS = 30;

  private final SubscriptionRepository subscriptionRepository = mock(SubscriptionRepository.class);
  private final SubscriptionService subscriptionService = mock(SubscriptionService.class);
  private final MemberSignupTimeService memberSignupTimeService = mock(MemberSignupTimeService.class);
  private final SystemConfigService systemConfigService = mock(SystemConfigService.class);

  private final Map<String, Subscription> subscriptionRows = new LinkedHashMap<>();
  private final Map<String, LocalDateTime> signupAts = new HashMap<>();
  private SystemConfigEntitlementService entitlementService;

  private static Subscription row(SubscriptionSource source, PlanType plan, LocalDateTime expiresAt) {
    Subscription subscription = new Subscription();
    subscription.setSource(source);
    subscription.setPlan(plan);
    subscription.setStatus(SubscriptionStatus.ACTIVE);
    subscription.setExpiresAt(expiresAt);
    return subscription;
  }

  @BeforeEach
  void setUp() {
    // 선물: 2030 이전 가입자에게 2099-05-20 까지, 체험: 2098 가입자에게 30일
    when(systemConfigService.getBoolean(ConfigKey.EXISTING_MEMBER_PRO_GIFT_ENABLED)).thenReturn(true);
    when(systemConfigService.getString(ConfigKey.EXISTING_MEMBER_PRO_GIFT_JOINED_BEFORE)).thenReturn("2030-01-01T00:00");
    when(systemConfigService.getString(ConfigKey.EXISTING_MEMBER_PRO_GIFT_ENDS_AT)).thenReturn("2099-05-20T00:00");
    when(systemConfigService.getBoolean(ConfigKey.SIGNUP_PRO_EVENT_ENABLED)).thenReturn(true);
    when(systemConfigService.getString(ConfigKey.SIGNUP_PRO_EVENT_START_AT)).thenReturn("2098-01-01T00:00");
    when(systemConfigService.getString(ConfigKey.SIGNUP_PRO_EVENT_END_AT)).thenReturn("2098-12-31T00:00");
    when(systemConfigService.getInt(ConfigKey.SIGNUP_PRO_EVENT_GRANT_DAYS)).thenReturn(TRIAL_GRANT_DAYS);

    // 같은 데이터를 단건 조회와 일괄 조회가 각자 방식으로 돌려준다
    when(subscriptionRepository.findByMemberId(any())).thenAnswer(call -> Optional.ofNullable(subscriptionRows.get(call.<String>getArgument(0))));
    when(subscriptionService.findAllByMemberIds(anyCollection())).thenAnswer(call -> {
      Map<String, Subscription> found = new HashMap<>();
      call.<Collection<String>>getArgument(0).forEach(memberId -> {
        if (subscriptionRows.containsKey(memberId)) {
          found.put(memberId, subscriptionRows.get(memberId));
        }
      });
      return found;
    });
    when(memberSignupTimeService.findSignupAt(any())).thenAnswer(call -> Optional.ofNullable(signupAts.get(call.<String>getArgument(0))));
    when(memberSignupTimeService.findSignupAts(anyCollection())).thenAnswer(call -> {
      Map<String, LocalDateTime> found = new HashMap<>();
      call.<Collection<String>>getArgument(0).forEach(memberId -> {
        if (signupAts.containsKey(memberId)) {
          found.put(memberId, signupAts.get(memberId));
        }
      });
      return found;
    });

    ExistingMemberProGift gift = new ExistingMemberProGift(systemConfigService, memberSignupTimeService);
    SignupProEvent trial = new SignupProEvent(systemConfigService, memberSignupTimeService);
    MemberProPromotion promotion = new MemberProPromotion(gift, trial, memberSignupTimeService);
    entitlementService = new SystemConfigEntitlementService(
      subscriptionRepository, subscriptionService, systemConfigService, promotion, mock(PurchasedCreditChecker.class));

    // 구독 행 있음
    subscriptionRows.put("manualPro", row(SubscriptionSource.MANUAL, PlanType.PRO, null));
    subscriptionRows.put("storePro", row(SubscriptionSource.APPLE_IAP, PlanType.PRO, STORE_ENDS_AT));
    subscriptionRows.put("endedManualWithGift", row(SubscriptionSource.MANUAL, PlanType.PRO, LocalDateTime.of(2020, 1, 1, 0, 0)));
    subscriptionRows.put("endedStore", row(SubscriptionSource.APPLE_IAP, PlanType.PRO, LocalDateTime.of(2020, 1, 1, 0, 0)));
    subscriptionRows.put("trialWithDefaultRow", row(SubscriptionSource.SIGNUP, PlanType.FREE, null));
    // 가입 시각
    signupAts.put("manualPro", LocalDateTime.of(2026, 3, 1, 0, 0));
    signupAts.put("storePro", LocalDateTime.of(2026, 3, 1, 0, 0));
    signupAts.put("giftOnly", LocalDateTime.of(2026, 3, 1, 0, 0));
    signupAts.put("endedManualWithGift", LocalDateTime.of(2026, 3, 1, 0, 0));
    signupAts.put("endedStore", LocalDateTime.of(2026, 3, 1, 0, 0));
    signupAts.put("trialWithDefaultRow", TRIAL_SIGNUP_AT);
    signupAts.put("trialOnly", TRIAL_SIGNUP_AT);
    signupAts.put("freeNewMember", LocalDateTime.of(2031, 1, 1, 0, 0));
  }

  private static final List<String> ALL_MEMBER_IDS = List.of("manualPro", "storePro", "giftOnly", "trialOnly",
    "trialWithDefaultRow", "endedManualWithGift", "endedStore", "freeNewMember", "unknownMember");

  @Test
  @DisplayName("일괄 판정은 구독 Pro, 선물, 체험, 끝난 수동 Pro 의 선물, 끝난 스토어 행, 해당 없음을 단건과 같은 결과로 낸다")
  void batchEqualsSingleForEveryKindOfMember() {
    Map<String, AppliedPlan> batch = entitlementService.appliedPlansOf(ALL_MEMBER_IDS);

    Map<String, AppliedPlan> expected = new LinkedHashMap<>();
    expected.put("manualPro", AppliedPlan.pro(SubscriptionSource.MANUAL, null));
    expected.put("storePro", AppliedPlan.pro(SubscriptionSource.APPLE_IAP, STORE_ENDS_AT));
    expected.put("giftOnly", AppliedPlan.pro(SubscriptionSource.PRO_GIFT, GIFT_ENDS_AT));
    expected.put("trialOnly", AppliedPlan.pro(SubscriptionSource.PROMO, TRIAL_SIGNUP_AT.plusDays(TRIAL_GRANT_DAYS)));
    expected.put("trialWithDefaultRow", AppliedPlan.pro(SubscriptionSource.PROMO, TRIAL_SIGNUP_AT.plusDays(TRIAL_GRANT_DAYS)));
    expected.put("endedManualWithGift", AppliedPlan.pro(SubscriptionSource.PRO_GIFT, GIFT_ENDS_AT));
    expected.put("endedStore", AppliedPlan.FREE);
    expected.put("freeNewMember", AppliedPlan.FREE);
    expected.put("unknownMember", AppliedPlan.FREE);
    assertThat(batch).isEqualTo(expected);

    // 같은 회원을 단건(앱 경로)으로 물어도 같은 결과, planOf 도 같은 요금제
    ALL_MEMBER_IDS.forEach(memberId -> {
      assertThat(entitlementService.appliedPlanOf(memberId)).as(memberId).isEqualTo(batch.get(memberId));
      assertThat(entitlementService.planOf(memberId)).as(memberId).isEqualTo(batch.get(memberId).plan());
    });
  }

  @Test
  @DisplayName("일괄 판정은 회원 수와 상관없이 구독 행 1회, 가입 시각 1회만 읽는다 — 목록 한 페이지가 N+1 이 되지 않는다")
  @SuppressWarnings("unchecked")
  void batchReadsSubscriptionsAndSignupTimesOnce() {
    entitlementService.appliedPlansOf(ALL_MEMBER_IDS);

    verify(subscriptionService, times(1)).findAllByMemberIds(anyCollection());
    verify(subscriptionRepository, never()).findByMemberId(any());
    verify(memberSignupTimeService, never()).findSignupAt(any());
    // 가입 시각은 지금 Pro 인 구독(manualPro, storePro)을 뺀 회원만 읽는다
    ArgumentCaptor<Collection<String>> signupIds = ArgumentCaptor.forClass(Collection.class);
    verify(memberSignupTimeService, times(1)).findSignupAts(signupIds.capture());
    assertThat(signupIds.getValue()).containsExactlyInAnyOrder("giftOnly", "trialOnly", "trialWithDefaultRow",
      "endedManualWithGift", "endedStore", "freeNewMember", "unknownMember");
  }
}
