package com.chuseok22.elumserver.auth.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.auth.infrastructure.entity.RefreshToken;
import com.chuseok22.elumserver.auth.infrastructure.entity.RevokeReason;
import com.chuseok22.elumserver.auth.infrastructure.repository.RefreshTokenRepository;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.infrastructure.jwt.LinkAccessValidator;
import com.chuseok22.elumserver.common.infrastructure.properties.JwtProperties;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicInteger;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class RefreshTokenServiceTest {

  @Mock
  private RefreshTokenRepository refreshTokenRepository;

  @Mock
  private RefreshTokenRevoker refreshTokenRevoker;

  @Mock
  private JwtProperties jwtProperties;

  @Mock
  private LinkAccessValidator linkAccessValidator;

  @InjectMocks
  private RefreshTokenService refreshTokenService;

  private final AtomicInteger savedCount = new AtomicInteger();

  @BeforeEach
  void setUp() {
    savedCount.set(0);
  }

  /** 저장된 엔티티에 DB가 채워 줄 id를 흉내 내어 넣어 준다. */
  private void stubSave() {
    when(refreshTokenRepository.save(any(RefreshToken.class))).thenAnswer(invocation -> {
      RefreshToken token = invocation.getArgument(0);
      token.setId("rt-" + savedCount.incrementAndGet());
      return token;
    });
  }

  private RefreshToken livingToken() {
    RefreshToken token = new RefreshToken();
    token.setId("rt-old");
    token.setMemberId("m1");
    token.setTokenHash("hash-old");
    token.setDeviceId("device-1");
    token.setExpiresAt(LocalDateTime.now().plusDays(30));
    return token;
  }

  @Test
  @DisplayName("발급한 원문은 저장하지 않는다 — DB에는 해시만 남는다")
  void issue_storesHashOnly() {
    when(jwtProperties.refreshExpMillis()).thenReturn(15552000000L);
    stubSave();

    String rawToken = refreshTokenService.issue("m1", "device-1");

    assertThat(rawToken).isNotBlank();
    verify(refreshTokenRepository).save(org.mockito.ArgumentMatchers.argThat(saved ->
      !rawToken.equals(saved.getTokenHash())
        && saved.getTokenHash().length() == 64
        && "m1".equals(saved.getMemberId())
        && "device-1".equals(saved.getDeviceId())
    ));
  }

  @Test
  @DisplayName("E34 보호자 토큰이 재사용되면 그 보호자의 보호자 휴대폰 세션을 끊는다 — 그가 붙인 이룸이 휴대폰은 남긴다")
  void e34_rotate_reusedGuardianToken_revokesGuardianSessionsOnly() {
    RefreshToken used = livingToken();
    used.setRevokedAt(LocalDateTime.now().minusMinutes(5));
    used.setRevokeReason(RevokeReason.ROTATED);
    when(refreshTokenRepository.findByTokenHash(anyString())).thenReturn(Optional.of(used));

    assertThatThrownBy(() -> refreshTokenService.rotate("raw-used", "device-1"))
      .isInstanceOf(CustomException.class)
      .satisfies(e -> assertThat(((CustomException) e).getErrorCode())
        .isEqualTo(ErrorCode.REFRESH_TOKEN_REUSED));

    // 폐기는 별도 트랜잭션으로 나가야 한다. 같은 트랜잭션이면 아래 예외에 롤백돼
    // 감지만 하고 세션이 살아남는다.
    verify(refreshTokenRevoker).revokeGuardianSessionsInNewTransaction(eq("m1"), any(LocalDateTime.class));
    verify(refreshTokenRevoker, never()).revokeDeviceInNewTransaction(anyString(), anyString(), any(), any());
    verify(refreshTokenRepository, never()).save(any(RefreshToken.class));
  }

  @Test
  @DisplayName("#1693 갱신 응답을 유예 안에 두 번 잃어도 같은 옛 토큰으로 다시 받는다 — 탈취로 끊지 않는다")
  void rotate_responseLostTwiceWithinGrace_issuesAgain() {
    when(jwtProperties.refreshExpMillis()).thenReturn(15552000000L);
    java.util.Map<String, RefreshToken> rows = new java.util.HashMap<>();
    RefreshToken original = livingToken();
    rows.put(original.getId(), original);
    when(refreshTokenRepository.findByTokenHash(anyString())).thenReturn(Optional.of(original));
    when(refreshTokenRepository.findById(anyString()))
      .thenAnswer(invocation -> Optional.ofNullable(rows.get(invocation.<String>getArgument(0))));
    when(refreshTokenRepository.save(any(RefreshToken.class))).thenAnswer(invocation -> {
      RefreshToken token = invocation.getArgument(0);
      token.setId("rt-" + savedCount.incrementAndGet());
      rows.put(token.getId(), token);
      return token;
    });

    refreshTokenService.rotate("raw-old", "device-1");
    refreshTokenService.rotate("raw-old", "device-1");
    refreshTokenService.rotate("raw-old", "device-1");

    assertThat(rows.values()).filteredOn(token -> token.getRevokedAt() == null)
      .extracting(RefreshToken::getId).containsExactly("rt-3");
    verify(refreshTokenRevoker, never()).revokeGuardianSessionsInNewTransaction(anyString(), any());

    // 유예는 첫 회전부터 30초 — 재발급으로 늘어나지 않는다
    original.setRevokedAt(LocalDateTime.now().minusSeconds(31));
    assertThatThrownBy(() -> refreshTokenService.rotate("raw-old", "device-1"))
      .isInstanceOf(CustomException.class)
      .satisfies(e -> assertThat(((CustomException) e).getErrorCode())
        .isEqualTo(ErrorCode.REFRESH_TOKEN_REUSED));
  }
}
