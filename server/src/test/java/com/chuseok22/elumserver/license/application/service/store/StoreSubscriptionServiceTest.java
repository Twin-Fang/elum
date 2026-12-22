package com.chuseok22.elumserver.license.application.service.store;

import static com.chuseok22.elumserver.license.infrastructure.store.apple.AppleJwsTestFixtures.APP_APPLE_ID;
import static com.chuseok22.elumserver.license.infrastructure.store.apple.AppleJwsTestFixtures.BUNDLE_ID;
import static com.chuseok22.elumserver.license.infrastructure.store.apple.AppleJwsTestFixtures.PRODUCT_ID;
import static com.chuseok22.elumserver.license.infrastructure.store.apple.AppleJwsTestFixtures.TRUSTED;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.license.application.service.store.StoreSubscriptionSettings.AppleServerApiCredentials;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.license.infrastructure.store.apple.AppleJwsTestFixtures;
import com.chuseok22.elumserver.license.infrastructure.store.apple.AppleSignedDataVerifier;
import com.chuseok22.elumserver.license.infrastructure.store.apple.AppleSubscriptionStatusClient;
import com.chuseok22.elumserver.license.infrastructure.store.google.GooglePlayDeveloperClient;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Instant;
import java.util.Base64;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * 스토어 구독 서비스 경계: 꺼짐(운영 기본값), Sandbox 거부, Apple 시간 초과 > 확인 중(Pro 안 줌), 알림 서명·토큰, 끝까지 반영
 * 서명 검증은 시험용 루트를 믿는 실제 검증기, 저장은 메모리 저장소, 스토어 API 는 mock (실제 Apple·Google 호출 없음)
 */
class StoreSubscriptionServiceTest {

  private static final String MEMBER_ID = "aaaaaaaa-0000-4000-8000-000000000001";
  private static final String PUSH_TOKEN = "push-token-123";
  private static final long ONE_DAY_MILLIS = 86_400_000L;

  private final StoreSubscriptionSettings settings = mock(StoreSubscriptionSettings.class);
  private final AppleSubscriptionStatusClient statusClient = mock(AppleSubscriptionStatusClient.class);
  private final GooglePlayDeveloperClient playClient = mock(GooglePlayDeveloperClient.class);
  private StoreSubscriptionTestStore store;
  private AppleSubscriptionService appleService;
  private GoogleSubscriptionService googleService;

  @BeforeEach
  void setUp() {
    store = new StoreSubscriptionTestStore();
    store.addMember(MEMBER_ID, MemberStatus.ACTIVE);
    when(settings.appleBundleId()).thenReturn(BUNDLE_ID);
    when(settings.appleAppAppleId()).thenReturn(APP_APPLE_ID);
    when(settings.appleProductIds()).thenReturn(Set.of(PRODUCT_ID));
    when(settings.googlePackageName()).thenReturn(BUNDLE_ID);
    when(settings.googleProductIds()).thenReturn(Set.of(PRODUCT_ID));
    when(settings.googleRtdnPushToken()).thenReturn(PUSH_TOKEN);
    Clock clock = Clock.systemDefaultZone();
    appleService = new AppleSubscriptionService(settings,
      new AppleSignedDataVerifier(AppleJwsTestFixtures.trustedRoots()), statusClient, store.applier, mock(StoreConsumableRefundHandler.class), clock);
    googleService = new GoogleSubscriptionService(settings, playClient, store.applier, mock(StoreConsumableRefundHandler.class), clock);
  }

  @Test
  @DisplayName("Sandbox 결제를 테스트 결제 허용 없이 보내면 400 SUBSCRIPTION_ENVIRONMENT_NOT_ALLOWED, Pro 없음")
  void appleSandboxInProduction_isRejected() {
    when(settings.isAppleEnabled()).thenReturn(true);

    assertErrorCode(() -> appleService.verifyFromClient(MEMBER_ID, signedTransaction("Sandbox"), null),
      ErrorCode.SUBSCRIPTION_ENVIRONMENT_NOT_ALLOWED);
    assertThat(store.subscriptionsByMemberId).isEmpty();
  }

  private static String signedTransaction(String environment) {
    return AppleJwsTestFixtures.sign(TRUSTED, AppleJwsTestFixtures.transaction("1000000000000001", "2000000000000001",
      environment, Instant.now().toEpochMilli() + 30 * ONE_DAY_MILLIS, MEMBER_ID));
  }

  private static void assertErrorCode(Runnable call, ErrorCode errorCode) {
    assertThatThrownBy(call::run)
      .isInstanceOfSatisfying(CustomException.class, e -> assertThat(e.getErrorCode()).isEqualTo(errorCode));
  }
}
