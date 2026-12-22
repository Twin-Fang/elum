package com.chuseok22.elumserver.auth.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.auth.application.dto.request.LoginRequest;
import com.chuseok22.elumserver.auth.application.dto.request.SignUpRequest;
import com.chuseok22.elumserver.auth.application.dto.response.TokenResponse;
import com.chuseok22.elumserver.auth.infrastructure.entity.RevokeReason;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.infrastructure.jwt.JwtProvider;
import com.chuseok22.elumserver.common.infrastructure.properties.JwtProperties;
import com.chuseok22.elumserver.license.application.service.SubscriptionService;
import com.chuseok22.elumserver.common.infrastructure.jwt.LinkRole;
import com.chuseok22.elumserver.member.application.service.GuardianshipService;
import com.chuseok22.elumserver.member.application.service.MemberNicknameService;
import com.chuseok22.elumserver.member.application.service.WithdrawnMemberService;
import com.chuseok22.elumserver.member.infrastructure.entity.Member;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import com.chuseok22.elumserver.member.infrastructure.repository.MemberRepository;
import io.jsonwebtoken.Claims;
import java.time.LocalDateTime;
import java.util.Optional;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.crypto.password.PasswordEncoder;

@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

  @Mock
  private MemberRepository memberRepository;

  @Mock
  private PasswordEncoder passwordEncoder;

  @Mock
  private AuthenticationManager memberAuthenticationManager;

  @Mock
  private JwtProvider jwtProvider;

  @Mock
  private JwtProperties jwtProperties;

  @Mock
  private RefreshTokenService refreshTokenService;

  @Mock
  private WithdrawnMemberService withdrawnMemberService;

  @Mock
  private GuardianshipService guardianshipService;

  @Mock
  private SubscriptionService subscriptionService;

  @Mock
  private MemberNicknameService memberNicknameService;

  @InjectMocks
  private AuthService authService;

  /** 목 JwtProvider 로는 어느 오버로드를 불렀는지만 안다. 역할·연결은 실제 토큰을 풀어 본다. */
  private final JwtProvider realJwt = new JwtProvider(new JwtProperties(
    "elum-test-secret-key-elum-test-secret-key-0123456789", 86_400_000L, 15_552_000_000L, "elum-test"));

  private Member member(MemberStatus status) {
    Member member = new Member();
    member.setId("m1");
    member.setUsername("parent1");
    member.setPassword("encoded");
    member.setStatus(status);
    member.setLoginCount(2);
    return member;
  }

  @Test
  @DisplayName("정지된 계정은 리프레시 토큰이 살아 있어도 갱신되지 않고 남은 세션까지 끊긴다")
  void refresh_suspendedMember_revokesAllSessions() {
    when(refreshTokenService.rotate("old-refresh", null))
      .thenReturn(new RefreshTokenService.RotationResult("m1", "new-refresh", null));
    when(memberRepository.findById("m1")).thenReturn(Optional.of(member(MemberStatus.SUSPENDED)));

    assertThatThrownBy(() -> authService.refresh("old-refresh", null))
      .isInstanceOf(CustomException.class)
      .satisfies(e -> assertThat(((CustomException) e).getErrorCode())
        .isEqualTo(ErrorCode.MEMBER_SUSPENDED));

    verify(refreshTokenService).revokeAll("m1", RevokeReason.SUSPENDED);
    verify(jwtProvider, never()).createAccessToken(org.mockito.ArgumentMatchers.anyString(),
      org.mockito.ArgumentMatchers.anyString());
  }
}
