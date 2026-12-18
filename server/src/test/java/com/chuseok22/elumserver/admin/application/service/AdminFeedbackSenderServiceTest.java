package com.chuseok22.elumserver.admin.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.admin.application.dto.response.AdminFeedbackSenderPanel;
import com.chuseok22.elumserver.admin.application.dto.response.AdminMemberCreditSummary;
import com.chuseok22.elumserver.ai.application.service.AiCallLogQueryService;
import com.chuseok22.elumserver.license.application.service.EntitlementService;
import com.chuseok22.elumserver.license.core.AppliedPlan;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.member.application.service.MemberAdminLookupService;
import com.chuseok22.elumserver.member.infrastructure.entity.Member;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * 의견 상세 "보낸 회원" 패널의 요금제: 깨지면 선물·체험로 Pro 인 회원이 Free 로 보인다 (#1626)
 */
class AdminFeedbackSenderServiceTest {

  private static final String MEMBER_ID = "m1";
  private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-12-01T00:00:00Z"), ZoneId.of("UTC"));

  private final MemberAdminLookupService memberAdminLookupService = mock(MemberAdminLookupService.class);
  private final EntitlementService entitlementService = mock(EntitlementService.class);
  private final AdminCreditQueryService adminCreditQueryService = mock(AdminCreditQueryService.class);
  private final AiCallLogQueryService aiCallLogQueryService = mock(AiCallLogQueryService.class);
  private AdminFeedbackSenderService senderService;

  @BeforeEach
  void setUp() {
    senderService = new AdminFeedbackSenderService(
      memberAdminLookupService, entitlementService, adminCreditQueryService, aiCallLogQueryService, CLOCK);
    when(adminCreditQueryService.memberCreditSummary(any())).thenReturn(AdminMemberCreditSummary.loadFailed());
    when(aiCallLogQueryService.findRecentCallsOfMemberUntil(any(), any())).thenReturn(List.of());
  }

  private Member member(MemberStatus status) {
    Member member = new Member();
    member.setId(MEMBER_ID);
    member.setUsername("parent1");
    member.setStatus(status);
    return member;
  }

  @Test
  @DisplayName("구독 행 없이 선물로 Pro 인 보낸 회원은 Pro + 출처로 보인다 — 구독 행만 읽어 무료로 보이던 결함")
  void giftProSender_showsProWithSource() {
    LocalDateTime giftEndsAt = LocalDateTime.of(2099, 5, 20, 0, 0);
    when(memberAdminLookupService.findMember(MEMBER_ID)).thenReturn(Optional.of(member(MemberStatus.ACTIVE)));
    when(entitlementService.appliedPlanOf(MEMBER_ID)).thenReturn(AppliedPlan.pro(SubscriptionSource.PRO_GIFT, giftEndsAt));

    AdminFeedbackSenderPanel panel = senderService.loadSenderPanel(MEMBER_ID, null);

    assertThat(panel.appliedPlan().plan()).isEqualTo(PlanType.PRO);
    assertThat(panel.appliedPlan().source()).isEqualTo(SubscriptionSource.PRO_GIFT);
    assertThat(panel.appliedPlanSourceTone()).isEqualTo("warning");
  }

  @Test
  @DisplayName("탈퇴한 보낸 회원은 요금제를 묻지 않고 무료로 둔다 — 구독을 지운 계정을 선물 판정이 Pro 로 내지 않게")
  void withdrawnSender_isFreeWithoutAskingEntitlement() {
    when(memberAdminLookupService.findMember(MEMBER_ID)).thenReturn(Optional.of(member(MemberStatus.WITHDRAWN)));

    AdminFeedbackSenderPanel panel = senderService.loadSenderPanel(MEMBER_ID, null);

    assertThat(panel.appliedPlan()).isEqualTo(AppliedPlan.FREE);
    assertThat(panel.appliedPlanSourceTone()).isNull();
    verify(entitlementService, never()).appliedPlanOf(any());
  }

  @Test
  @DisplayName("회원을 찾을 수 없으면 요금제 없이 '회원 없음' 패널이다")
  void missingSender_isMemberNotFoundPanel() {
    when(memberAdminLookupService.findMember(MEMBER_ID)).thenReturn(Optional.empty());

    AdminFeedbackSenderPanel panel = senderService.loadSenderPanel(MEMBER_ID, null);

    assertThat(panel.isMemberFound()).isFalse();
    assertThat(panel.appliedPlan()).isNull();
    verify(entitlementService, never()).appliedPlanOf(any());
  }
}
