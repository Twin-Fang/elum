package com.chuseok22.elumserver.license.application.service.store;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.common.application.alert.IncidentAlert;
import com.chuseok22.elumserver.common.application.alert.IncidentAlertService;
import com.chuseok22.elumserver.common.application.alert.IncidentAlertType;
import com.chuseok22.elumserver.license.core.StoreEnvironment;
import com.chuseok22.elumserver.license.core.StorePurchaseState;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.license.infrastructure.entity.StorePurchase;
import com.chuseok22.elumserver.license.infrastructure.repository.StorePurchaseRepository;
import com.chuseok22.elumserver.license.infrastructure.store.google.GooglePlayDeveloperClient;
import java.time.LocalDateTime;
import java.util.List;
import java.util.concurrent.RejectedExecutionException;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

/**
 * 탈퇴 회원 Google 구독 해지 경계: 대상 조건, 커밋 후에만 호출, 호출 실패가 밖으로 새지 않음, 꺼짐·설정 없음
 * 실행기는 바로 실행, Google 호출은 mock (실제 해지 없음)
 */
class GoogleSubscriptionWithdrawalCancelerTest {

  private static final String MEMBER_ID = "aaaaaaaa-0000-4000-8000-000000000001";
  private static final String PACKAGE_NAME = "kr.suhsaechan.elum";
  private static final String SERVICE_ACCOUNT_JSON = "{\"type\":\"service_account\"}";

  private final StoreSubscriptionSettings settings = mock(StoreSubscriptionSettings.class);
  private final GooglePlayDeveloperClient playClient = mock(GooglePlayDeveloperClient.class);
  private final StorePurchaseRepository storePurchaseRepository = mock(StorePurchaseRepository.class);
  private final IncidentAlertService incidentAlertService = mock(IncidentAlertService.class);
  private final GoogleSubscriptionWithdrawalCanceler canceler = new GoogleSubscriptionWithdrawalCanceler(
    settings, playClient, storePurchaseRepository, incidentAlertService, Runnable::run);

  @BeforeEach
  void setUp() {
    when(settings.isGoogleEnabled()).thenReturn(true);
    when(settings.googlePackageName()).thenReturn(PACKAGE_NAME);
    when(settings.googleServiceAccountJson()).thenReturn(SERVICE_ACCOUNT_JSON);
  }

  @AfterEach
  void clearSynchronization() {
    if (TransactionSynchronizationManager.isSynchronizationActive()) {
      TransactionSynchronizationManager.clearSynchronization();
    }
  }

  @Test
  @DisplayName("갱신이 꺼졌다고 확인된 것 외의 Google 구독은 해지한다 — 갱신 여부 모름도 해지 (앱 탈퇴 안내와 같은 조건, #1191)")
  void cancelsOnlyRenewingGoogleSubscriptions() {
    StorePurchase renewingGoogle = purchase("g-renewing", SubscriptionSource.GOOGLE_IAP, StorePurchaseState.ACTIVE, true);
    StorePurchase graceGoogle = purchase("g-grace", SubscriptionSource.GOOGLE_IAP, StorePurchaseState.IN_GRACE_PERIOD, true);
    StorePurchase renewingApple = purchase("a-renewing", SubscriptionSource.APPLE_IAP, StorePurchaseState.ACTIVE, true);
    StorePurchase stoppedGoogle = purchase("g-stopped", SubscriptionSource.GOOGLE_IAP, StorePurchaseState.ACTIVE, false);
    StorePurchase unknownRenewalGoogle = purchase("g-unknown", SubscriptionSource.GOOGLE_IAP, StorePurchaseState.ACTIVE, null);
    StorePurchase expiredGoogle = purchase("g-expired", SubscriptionSource.GOOGLE_IAP, StorePurchaseState.EXPIRED, true);
    StorePurchase revokedGoogle = purchase("g-revoked", SubscriptionSource.GOOGLE_IAP, StorePurchaseState.ACTIVE, true);
    revokedGoogle.setRevokedAt(LocalDateTime.now().minusDays(1));
    when(storePurchaseRepository.findByMemberId(MEMBER_ID)).thenReturn(List.of(
      renewingGoogle, graceGoogle, renewingApple, stoppedGoogle, unknownRenewalGoogle, expiredGoogle, revokedGoogle));

    canceler.cancelRenewalsAfterCommit(MEMBER_ID);

    ArgumentCaptor<String> cancelledTokens = ArgumentCaptor.forClass(String.class);
    verify(playClient, times(3))
      .cancelSubscription(eq(PACKAGE_NAME), cancelledTokens.capture(), eq(SERVICE_ACCOUNT_JSON));
    assertThat(cancelledTokens.getAllValues()).containsExactly("token-g-renewing", "token-g-grace", "token-g-unknown");
  }

  private static StorePurchase purchase(String name, SubscriptionSource store, StorePurchaseState state, Boolean willAutoRenew) {
    StorePurchase purchase = new StorePurchase();
    purchase.setId("id-" + name);
    purchase.setStore(store);
    purchase.setPurchaseKey("token-" + name);
    purchase.setMemberId(MEMBER_ID);
    purchase.setEnvironment(StoreEnvironment.PRODUCTION);
    purchase.setState(state);
    purchase.setWillAutoRenew(willAutoRenew);
    purchase.setExpiresAt(LocalDateTime.now().plusDays(10));
    return purchase;
  }
}
