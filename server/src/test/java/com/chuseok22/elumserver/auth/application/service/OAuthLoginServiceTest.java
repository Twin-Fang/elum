package com.chuseok22.elumserver.auth.application.service;

import com.chuseok22.elumserver.adreward.infrastructure.repository.AdRewardSessionRepository;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.ai.infrastructure.repository.AiCallLogRepository;
import com.chuseok22.elumserver.auth.application.dto.response.TokenResponse;
import com.chuseok22.elumserver.auth.infrastructure.entity.AuthIdentity;
import com.chuseok22.elumserver.auth.infrastructure.oauth.OAuthProvider;
import com.chuseok22.elumserver.auth.infrastructure.oauth.OAuthUser;
import com.chuseok22.elumserver.auth.infrastructure.oauth.OAuthVerifier;
import com.chuseok22.elumserver.auth.infrastructure.repository.AuthIdentityRepository;
import com.chuseok22.elumserver.auth.infrastructure.repository.RefreshTokenRepository;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.infrastructure.jwt.JwtProvider;
import com.chuseok22.elumserver.common.infrastructure.properties.JwtProperties;
import com.chuseok22.elumserver.credit.application.service.CreditAccountService;
import com.chuseok22.elumserver.license.application.service.SubscriptionService;
import com.chuseok22.elumserver.license.infrastructure.repository.SubscriptionRepository;
import com.chuseok22.elumserver.link.infrastructure.repository.DeviceLinkRepository;
import com.chuseok22.elumserver.member.application.service.GuardianshipService;
import com.chuseok22.elumserver.member.application.service.MemberNicknameService;
import com.chuseok22.elumserver.member.application.service.WithdrawnMemberService;
import com.chuseok22.elumserver.member.infrastructure.entity.CharacterType;
import com.chuseok22.elumserver.member.infrastructure.entity.Member;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import com.chuseok22.elumserver.member.infrastructure.entity.Profile;
import com.chuseok22.elumserver.member.infrastructure.repository.MemberDailyVisitRepository;
import com.chuseok22.elumserver.member.infrastructure.repository.MemberRepository;
import com.chuseok22.elumserver.member.infrastructure.repository.ProfileGuardianRepository;
import com.chuseok22.elumserver.member.infrastructure.repository.ProfileInviteRepository;
import com.chuseok22.elumserver.member.infrastructure.repository.ProfileRepository;
import com.chuseok22.elumserver.routine.infrastructure.repository.RoutineRepository;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;

@ExtendWith(MockitoExtension.class)
class OAuthLoginServiceTest {

  @Mock
  private AuthIdentityRepository authIdentityRepository;

  @Mock
  private MemberRepository memberRepository;

  @Mock
  private ProfileRepository profileRepository;

  @Mock
  private ProfileGuardianRepository profileGuardianRepository;

  @Mock
  private ProfileInviteRepository profileInviteRepository;

  @Mock
  private SubscriptionService subscriptionService;

  @Mock
  private PasswordEncoder passwordEncoder;

  @Mock
  private JwtProvider jwtProvider;

  @Mock
  private JwtProperties jwtProperties;

  @Mock
  private RefreshTokenService refreshTokenService;

  // 탈퇴 계정 되살리기·완전 삭제는 목이 아니라 실제 서비스로 돈다 — 로그인에서 되살아나기까지를 한 번에 본다.
  @Mock
  private RoutineRepository routineRepository;

  @Mock
  private RefreshTokenRepository refreshTokenRepository;

  @Mock
  private AdRewardSessionRepository adRewardSessionRepository;

  @Mock
  private com.chuseok22.elumserver.feedback.application.service.FeedbackService feedbackService;

  @Mock
  private com.chuseok22.elumserver.notification.application.service.NotificationCleanupService notificationCleanupService;
  @Mock
  private com.chuseok22.elumserver.routine.application.service.RoutineGroupService routineGroupService;

  @Mock
  private AiCallLogRepository aiCallLogRepository;

  @Mock
  private DeviceLinkRepository deviceLinkRepository;

  @Mock
  private SubscriptionRepository subscriptionRepository;

  @Mock
  private SystemConfigService systemConfigService;

  @Mock
  private CreditAccountService creditAccountService;

  private OAuthLoginService oAuthLoginService;

  /** 제공자 호출 없이 정해진 신원을 돌려주는 검증기. 실제 검증은 각 Verifier의 책임이다. */
  private record StubVerifier(OAuthProvider provider, OAuthUser result) implements OAuthVerifier {

    @Override
    public OAuthUser verify(String token) {
      return result;
    }
  }

  @BeforeEach
  void setUp() {
    OAuthVerifier kakao = new StubVerifier(
      OAuthProvider.KAKAO, new OAuthUser("kakao-9999", "parent@kakao.com", true));
    // S3 — 같은 사람이 같은 이메일로 다른 제공자를 쓰는 경우
    OAuthVerifier naver = new StubVerifier(
      OAuthProvider.NAVER, new OAuthUser("naver-1234", "parent@kakao.com", true));
    // 가입·되살리기가 이룸이를 관계와 함께 만드는지까지 보려고 목이 아니라 실제 서비스를 쓴다.
    GuardianshipService guardianshipService = new GuardianshipService(
      profileRepository, profileGuardianRepository, routineRepository, deviceLinkRepository, refreshTokenRepository,
      profileInviteRepository, notificationCleanupService,
      mock(com.chuseok22.elumserver.routine.application.service.RoutineMemoryService.class),
      mock(com.chuseok22.elumserver.routine.application.service.WeeklyReportSummaryService.class));
    WithdrawnMemberService withdrawnMemberService = new WithdrawnMemberService(
      memberRepository, authIdentityRepository, refreshTokenRepository, aiCallLogRepository, deviceLinkRepository, subscriptionRepository,
      subscriptionService, systemConfigService, guardianshipService, creditAccountService,
      mock(com.chuseok22.elumserver.credit.application.service.purchase.CreditPurchaseCleanupService.class),
      adRewardSessionRepository, feedbackService, notificationCleanupService,
      mock(com.chuseok22.elumserver.talk.application.service.TalkCleanupService.class),
      mock(com.chuseok22.elumserver.routine.application.service.GuardianVoiceFiles.class), routineGroupService,
      mock(MemberDailyVisitRepository.class));
    oAuthLoginService = new OAuthLoginService(
      List.of(kakao, naver), authIdentityRepository, memberRepository, guardianshipService,
      subscriptionService, passwordEncoder, jwtProvider, jwtProperties, refreshTokenService,
      withdrawnMemberService, creditAccountService, new MemberNicknameService(memberRepository));
  }

  private Member existingMember(MemberStatus status) {
    Member member = new Member();
    member.setId("m1");
    member.setUsername("kakao_kakao-9999");
    member.setStatus(status);
    member.setLoginCount(4);
    return member;
  }

  @Test
  @DisplayName("검증된 이메일이 이미 가입돼 있으면 합치지 않고 409로 알린다")
  void login_verifiedEmailAlreadyTaken_throwsConflict() {
    when(authIdentityRepository.findByProviderAndProviderUserId(OAuthProvider.KAKAO, "kakao-9999"))
      .thenReturn(Optional.empty());
    when(authIdentityRepository.findFirstByEmailAndEmailVerifiedTrue("parent@kakao.com"))
      .thenReturn(Optional.of(new AuthIdentity()));

    assertThatThrownBy(() -> oAuthLoginService.login("kakao", "provider-token", "device-1"))
      .isInstanceOf(CustomException.class)
      .satisfies(e -> assertThat(((CustomException) e).getErrorCode())
        .isEqualTo(ErrorCode.OAUTH_EMAIL_CONFLICT));

    // 이메일만 같다는 이유로 남의 계정에 올라타는 경로를 막는다.
    verify(memberRepository, never()).save(any(Member.class));
    verify(authIdentityRepository, never()).save(any(AuthIdentity.class));
  }

  @Test
  @DisplayName("정지된 계정은 소셜 로그인으로도 들어올 수 없다")
  void login_suspendedMember_throwsSuspended() {
    AuthIdentity identity = new AuthIdentity();
    identity.setMemberId("m1");

    when(authIdentityRepository.findByProviderAndProviderUserId(OAuthProvider.KAKAO, "kakao-9999"))
      .thenReturn(Optional.of(identity));
    when(memberRepository.findById("m1")).thenReturn(Optional.of(existingMember(MemberStatus.SUSPENDED)));

    assertThatThrownBy(() -> oAuthLoginService.login("kakao", "provider-token", "device-1"))
      .isInstanceOf(CustomException.class)
      .satisfies(e -> assertThat(((CustomException) e).getErrorCode())
        .isEqualTo(ErrorCode.MEMBER_SUSPENDED));

    verify(refreshTokenService, never()).issue(anyString(), anyString());
  }
}
