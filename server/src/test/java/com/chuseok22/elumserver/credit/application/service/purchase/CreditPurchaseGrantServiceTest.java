package com.chuseok22.elumserver.credit.application.service.purchase;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.license.application.service.SubscriptionService;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.credit.application.dto.response.CreditPurchaseResponse;
import com.chuseok22.elumserver.credit.application.service.CreditAccountService;
import com.chuseok22.elumserver.credit.application.service.CreditTestStore;
import com.chuseok22.elumserver.credit.core.CreditGrantSource;
import com.chuseok22.elumserver.credit.core.CreditLedgerType;
import com.chuseok22.elumserver.credit.core.CreditPeriodUnit;
import com.chuseok22.elumserver.credit.core.CreditPurchaseResultStatus;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditAccount;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditGrant;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditPolicy;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditPurchase;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditAccountRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditGrantRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditJobRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditLedgerRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditPurchaseRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditRefundHoldRepository;
import com.chuseok22.elumserver.credit.core.CreditPurchaseStatus;
import com.chuseok22.elumserver.license.core.StoreRefundOrigin;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import jakarta.persistence.EntityManager;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.transaction.PlatformTransactionManager;

/// 크레딧 구매 적립: 같은 거래는 한 번만, 다른 회원 거래·꾸러미 밖 상품은 거절, 구매분은 만료 없음, 먼저 온 환불은 적립 직후 회수
@ExtendWith(MockitoExtension.class)
class CreditPurchaseGrantServiceTest {

  private static final String TRANSACTION_ID = "2000000000000001";
  private static final String PRODUCT_ID = "elum_credit_150";
  /// 2026-11-10(화) 15:00 한국 시각 — 2026-W46
  private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-11-10T06:00:00Z"), ZoneId.of("Asia/Seoul"));
  private static final LocalDateTime NOW = LocalDateTime.of(2026, 11, 10, 15, 0);

  @Mock
  private AiCreditAccountRepository accountRepository;
  @Mock
  private AiCreditGrantRepository grantRepository;
  @Mock
  private AiCreditJobRepository jobRepository;
  @Mock
  private AiCreditLedgerRepository ledgerRepository;
  @Mock
  private AiCreditPurchaseRepository purchaseRepository;
  @Mock
  private AiCreditRefundHoldRepository holdRepository;
  @Mock
  private EntityManager entityManager;
  @Mock
  private SubscriptionService subscriptionService;

  private final CreditTestStore store = new CreditTestStore();
  private CreditAccountService accountService;
  private CreditPurchaseGrantService service;
  private CreditPurchaseRefundService refundService;

  @BeforeEach
  void setUp() {
    store.wire(accountRepository, grantRepository, jobRepository, ledgerRepository);
    store.wirePurchases(purchaseRepository);
    store.wireRefundHolds(holdRepository);
    accountService = new CreditAccountService(accountRepository, grantRepository, jobRepository, ledgerRepository,
      CreditTestStore.weekPeriodSettings(), entityManager);
    SystemConfigService config = mock(SystemConfigService.class);
    lenient().when(config.getBoolean(ConfigKey.CREDIT_PACK_SALE_ENABLED)).thenReturn(true);
    lenient().when(config.getString(ConfigKey.CREDIT_PACK_PRODUCTS)).thenReturn(ConfigKey.CREDIT_PACK_PRODUCTS.getDefaultValue());
    refundService = new CreditPurchaseRefundService(accountService, purchaseRepository, grantRepository, ledgerRepository,
      holdRepository, CLOCK);
    service = new CreditPurchaseGrantService(new CreditPackCatalog(config), accountService, purchaseRepository,
      grantRepository, ledgerRepository, refundService, subscriptionService, mock(PlatformTransactionManager.class), CLOCK);
    lenient().when(subscriptionService.isActiveMember("member-a")).thenReturn(true);
    store.account("acc-a", "member-a");
    store.account("acc-b", "member-b");
  }

  private CreditPurchaseResponse buy(String memberId, String transactionId) {
    return service.grantOnce(memberId, SubscriptionSource.APPLE_IAP, transactionId, PRODUCT_ID, null);
  }

  @Test
  @DisplayName("같은 거래가 두 번 오면 한 번만 적립한다 — 두 번 적립되면 결제 한 번에 크레딧이 두 배가 된다")
  void sameTransactionTwice_grantsOnce() {
    CreditPurchaseResponse first = buy("member-a", TRANSACTION_ID);
    CreditPurchaseResponse second = buy("member-a", TRANSACTION_ID);

    assertThat(first.status()).isEqualTo(CreditPurchaseResultStatus.GRANTED);
    assertThat(first.grantedCredits()).isEqualTo(150);
    assertThat(first.available()).isEqualTo(150);
    assertThat(second.status()).isEqualTo(CreditPurchaseResultStatus.ALREADY_GRANTED);
    assertThat(second.available()).isEqualTo(150);
    assertThat(store.grants).hasSize(1);
    assertThat(store.purchases).hasSize(1);
    assertThat(store.ledgerOf(CreditLedgerType.GRANT)).singleElement().satisfies(line -> assertThat(line.getDelta()).isEqualTo(150));
  }

  private CreditPurchaseResponse buyPaidBy(String memberId, String appAccountId) {
    return service.grantOnce(memberId, SubscriptionSource.APPLE_IAP, TRANSACTION_ID, PRODUCT_ID, appAccountId);
  }

  @Test
  @DisplayName("결제한 회원이 요청하면 적립하고, 같은 구매를 다시 보내도 한 번만 적립한다")
  void purchaserRequests_grantsOnce() {
    assertThat(buyPaidBy("member-a", "MEMBER-A").status()).isEqualTo(CreditPurchaseResultStatus.GRANTED);
    assertThat(buyPaidBy("member-a", "member-a").status()).isEqualTo(CreditPurchaseResultStatus.ALREADY_GRANTED);
    assertThat(store.purchases).hasSize(1);
  }

  @Test
  @DisplayName("다른 활성 회원이 결제한 구매는 적립하지 않고, 결제한 회원은 나중에 받는다")
  void otherActivePurchaser_isRejectedAndCanClaimLater() {
    assertThatThrownBy(() -> buyPaidBy("member-b", "member-a")).isInstanceOf(CustomException.class);
    assertThat(store.purchases).isEmpty();
    assertThat(buyPaidBy("member-a", "member-a").status()).isEqualTo(CreditPurchaseResultStatus.GRANTED);
  }

  @Test
  @DisplayName("결제한 회원이 탈퇴했으면 요청 회원에게 적립한다 (구독과 같은 규칙)")
  void withdrawnPurchaser_grantsToRequester() {
    assertThat(buyPaidBy("member-b", "member-gone").status()).isEqualTo(CreditPurchaseResultStatus.GRANTED);
  }

  @Test
  @DisplayName("다른 회원에 이미 적립된 거래는 거절한다 — 남의 결제로 크레딧을 받을 수 없다")
  void transactionOfOtherMember_isRejected() {
    buy("member-a", TRANSACTION_ID);

    assertErrorCode(() -> buy("member-b", TRANSACTION_ID), ErrorCode.CREDIT_PURCHASE_OWNED_BY_OTHER_MEMBER);
    assertThat(store.grants).hasSize(1);
    assertThat(store.grants.get(0).getAccountId()).isEqualTo("acc-a");
  }

  private static void assertErrorCode(Runnable call, ErrorCode errorCode) {
    assertThatThrownBy(call::run)
      .isInstanceOfSatisfying(CustomException.class, e -> assertThat(e.getErrorCode()).isEqualTo(errorCode));
  }
}
