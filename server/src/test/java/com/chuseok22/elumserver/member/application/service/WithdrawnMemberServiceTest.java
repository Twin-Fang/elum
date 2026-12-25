package com.chuseok22.elumserver.member.application.service;

import com.chuseok22.elumserver.routine.application.service.GuardianVoiceFiles;
import com.chuseok22.elumserver.adreward.infrastructure.repository.AdRewardSessionRepository;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.within;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.verifyNoMoreInteractions;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.ai.infrastructure.repository.AiCallLogRepository;
import com.chuseok22.elumserver.auth.infrastructure.repository.AuthIdentityRepository;
import com.chuseok22.elumserver.member.infrastructure.repository.MemberDailyVisitRepository;
import com.chuseok22.elumserver.auth.infrastructure.repository.RefreshTokenRepository;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.credit.application.service.CreditAccountService;
import com.chuseok22.elumserver.license.application.service.SubscriptionService;
import com.chuseok22.elumserver.license.infrastructure.repository.SubscriptionRepository;
import com.chuseok22.elumserver.link.infrastructure.repository.DeviceLinkRepository;
import com.chuseok22.elumserver.member.infrastructure.entity.Member;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import com.chuseok22.elumserver.member.infrastructure.repository.MemberRepository;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.transaction.PlatformTransactionManager;
import org.junit.jupiter.api.Nested;
import java.util.Map;
import com.chuseok22.elumserver.member.infrastructure.repository.ProfileGuardianRepository;
import com.chuseok22.elumserver.member.infrastructure.entity.ProfileGuardian;
import com.chuseok22.elumserver.member.infrastructure.entity.Profile;
import com.chuseok22.elumserver.member.core.FamilyTime;
import com.chuseok22.elumserver.link.infrastructure.entity.DeviceLink;
import com.chuseok22.elumserver.link.application.service.DeviceLinkService;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InOrder;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class WithdrawnMemberServiceTest {

  @Mock
  private MemberRepository memberRepository;

  @Mock
  private GuardianshipService guardianshipService;

  @Mock
  private AuthIdentityRepository authIdentityRepository;

  @Mock
  private RefreshTokenRepository refreshTokenRepository;

  @Mock
  private AdRewardSessionRepository adRewardSessionRepository;

  @Mock
  private com.chuseok22.elumserver.feedback.application.service.FeedbackService feedbackService;

  @Mock
  private com.chuseok22.elumserver.notification.application.service.NotificationCleanupService notificationCleanupService;
  @Mock
  private com.chuseok22.elumserver.talk.application.service.TalkCleanupService talkCleanupService;
  @Mock
  private com.chuseok22.elumserver.routine.application.service.RoutineGroupService routineGroupService;

  @Mock
  private AiCallLogRepository aiCallLogRepository;

  @Mock
  private DeviceLinkRepository deviceLinkRepository;

  @Mock
  private SubscriptionRepository subscriptionRepository;

  @Mock
  private SubscriptionService subscriptionService;

  @Mock
  private SystemConfigService systemConfigService;

  @Mock
  private CreditAccountService creditAccountService;
  @Mock
  private MemberDailyVisitRepository memberDailyVisitRepository;

  @Mock private GuardianVoiceFiles guardianVoiceFiles;
  @Mock
  private com.chuseok22.elumserver.credit.application.service.purchase.CreditPurchaseCleanupService creditPurchaseCleanupService;
  @InjectMocks
  private WithdrawnMemberService withdrawnMemberService;

  private Member withdrawn(String id, LocalDateTime withdrawnAt) {
    Member member = new Member();
    member.setId(id);
    member.setUsername("kakao_" + id);
    member.setStatus(MemberStatus.WITHDRAWN);
    member.setWithdrawnAt(withdrawnAt);
    member.setTokenInvalidBefore(withdrawnAt);
    member.setTermsAgreed(true);
    member.setPrivacyAgreed(true);
    member.setOverseasTransferAgreed(true);
    member.setGuardianConfirmed(true);
    member.setMarketingAgreed(true);
    member.setConsentedAt(withdrawnAt.minusDays(30));
    member.setConsentVersion("2026-09-21");
    return member;
  }

  @Test
  @DisplayName("S2·S7·S9 완전 삭제는 남겨 둔 계정·소셜 신원을 지우고 AI 기록에서 회원을 뗀다")
  void purge_removesRetainedRowsAndDetachesAiLogs() {
    Member member = withdrawn("m1", LocalDateTime.now().minusDays(400));
    when(memberRepository.findById("m1")).thenReturn(Optional.of(member));

    withdrawnMemberService.purge("m1");

    verify(authIdentityRepository).deleteAllByMemberId("m1");
    // AI 기록 행은 운영 지표라 남기고, 누가 썼는지만 뗀다 (#191).
    verify(aiCallLogRepository).detachMember("m1");
    verify(routineGroupService).detachCreatorOf("m1");
    verify(aiCallLogRepository, never()).deleteAll();
    // 크레딧 계정도 행은 남기고 회원만 뗀다 — 재가입하면 신원으로 다시 붙어 주간 사용량이 이어진다 (#407).
    verify(creditAccountService).detachMember("m1");
    verify(creditPurchaseCleanupService).detachMemberOf("m1");
    // 탈퇴 때 지웠어야 할 것도 한 번 더 지운다 — 남아 있으면 계정 행이 외래키에 걸린다.
    // 이룸이는 나가기 규칙으로 — 함께 돌보는 이룸이는 남은 보호자에게 남긴다 (다중 보호자 4-3).
    InOrder leaveFirst = inOrder(guardianshipService, memberRepository);
    leaveFirst.verify(guardianshipService).leaveAll("m1");
    leaveFirst.verify(memberRepository).delete(member);
    verify(subscriptionRepository).deleteByMemberId("m1");
    // 요금제 변경 이력도 완전 삭제 때 함께 지운다
    verify(subscriptionService).deleteHistoryOf("m1");
    verify(adRewardSessionRepository).deleteAllByMemberId("m1");
    verify(feedbackService).deleteAllOf("m1");
    verify(refreshTokenRepository).deleteAllByMemberId("m1");
    verify(deviceLinkRepository).deleteAllByMemberId("m1");

    // 지우기를 바로 DB 에 보낸다. 같은 트랜잭션에서 같은 아이디로 새 계정을 만들 때(S2)
    // Hibernate 가 넣기를 먼저 보내 고유 제약에 걸리지 않게 한다.
    InOrder order = inOrder(memberRepository);
    order.verify(memberRepository).delete(member);
    order.verify(memberRepository).flush();
  }

  @Test
  @DisplayName("탈퇴 상태가 아닌 계정은 완전 삭제하지 않는다 — 사이에 되살아났을 수 있다")
  void purge_notWithdrawn_refuses() {
    Member member = withdrawn("m1", LocalDateTime.now().minusDays(400));
    member.setStatus(MemberStatus.ACTIVE);
    when(memberRepository.findById("m1")).thenReturn(Optional.of(member));

    assertThatThrownBy(() -> withdrawnMemberService.purge("m1"))
      .isInstanceOf(CustomException.class)
      .satisfies(e -> assertThat(((CustomException) e).getErrorCode())
        .isEqualTo(ErrorCode.MEMBER_NOT_WITHDRAWN));
    verify(memberRepository, never()).delete(any(Member.class));
    verifyNoInteractions(aiCallLogRepository, authIdentityRepository);
  }

  /** 가족 시간대 판정에서 안 쓰는 휴대폰 제외 (#1787): 해외 가족은 켜지고, 옛 휴대폰이 돌아오면 서울 */
  @Nested
  class FamilyTimeZoneInactivePhone {

    private static final String LOS_ANGELES = "America/Los_Angeles";

    private final ProfileAccessGuard profileAccessGuard = mock(ProfileAccessGuard.class);
    private final ProfileGuardianRepository guardians = mock(ProfileGuardianRepository.class);
    private final DeviceLinkRepository links = mock(DeviceLinkRepository.class);
    private final DeviceLinkService deviceLinkService = mock(DeviceLinkService.class);
    private final FamilyTimeZoneService familyTimeZoneService = new FamilyTimeZoneService(
      profileAccessGuard, guardians, links, deviceLinkService, mock(PlatformTransactionManager.class));

    @Test
    @DisplayName("60일 넘게 안 쓴 옛 앱 보호자·이룸이 폰은 빼고 적용, 그 폰이 다시 조회하면 서울")
    void inactiveOldPhones_excludedUntilTheyReturn() {
      Profile profile = family(guardian("new", true, 0), guardian("old", false, 61));
      oldElumiPhone(LocalDateTime.now().minusDays(61));

      familyTimeZoneService.report(Caller.guardian("new"), LOS_ANGELES);
      assertThat(profile.getTimeZone()).isEqualTo(LOS_ANGELES);

      familyTimeZoneService.observe(Caller.guardian("old"), null);
      assertThat(profile.getTimeZone()).isEqualTo(FamilyTime.DEFAULT_ZONE_ID);
    }

    @Test
    @DisplayName("쓰고 있는 옛 앱 휴대폰이 있으면 서울 (보호자, 이룸이 각각)")
    void activeOldPhone_keepsSeoul() {
      Profile withOldGuardian = family(guardian("new", true, 0), guardian("old", false, 59));
      familyTimeZoneService.report(Caller.guardian("new"), LOS_ANGELES);
      assertThat(withOldGuardian.getTimeZone()).isEqualTo(FamilyTime.DEFAULT_ZONE_ID);

      Profile withOldElumi = family(guardian("new", true, 0));
      oldElumiPhone(LocalDateTime.now().minusDays(1));
      familyTimeZoneService.report(Caller.guardian("new"), LOS_ANGELES);
      assertThat(withOldElumi.getTimeZone()).isEqualTo(FamilyTime.DEFAULT_ZONE_ID);
    }

    private Profile family(ProfileGuardian... members) {
      Profile profile = new Profile();
      profile.setId("p1");
      when(profileAccessGuard.profileFor(any(), any())).thenReturn(profile);
      when(guardians.findAllByProfileIdOrderByJoinedAtAsc("p1")).thenReturn(List.of(members));
      for (ProfileGuardian member : members) {
        lenient().when(guardians.findByProfileIdAndMemberId("p1", member.getMember().getId()))
          .thenReturn(Optional.of(member));
      }
      return profile;
    }

    private ProfileGuardian guardian(String memberId, boolean isAware, int idleDays) {
      Member member = new Member();
      member.setId(memberId);
      member.setLastGuardianActivityAt(LocalDateTime.now().minusDays(idleDays));
      ProfileGuardian guardian = new ProfileGuardian();
      guardian.setMember(member);
      guardian.setJoinedAt(LocalDateTime.now().minusDays(100));
      guardian.setTimeZoneAware(isAware);
      return guardian;
    }

    private void oldElumiPhone(LocalDateTime lastSessionAt) {
      DeviceLink link = new DeviceLink();
      link.setId("l1");
      link.setRedeemedAt(LocalDateTime.now().minusDays(100));
      when(links.findAllByProfileId("p1")).thenReturn(List.of(link));
      lenient().when(deviceLinkService.lastSessionAtByLinkId(any())).thenReturn(Map.of("l1", lastSessionAt));
    }
  }
}

