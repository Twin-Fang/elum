package com.chuseok22.elumserver.credit.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

import com.chuseok22.elumserver.credit.core.CreditAccountStatus;
import com.chuseok22.elumserver.credit.core.CreditGrantSource;
import com.chuseok22.elumserver.credit.core.CreditJobKind;
import com.chuseok22.elumserver.credit.core.CreditLedgerType;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditAccount;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditGrant;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditLedger;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditPolicy;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditAccountRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditGrantRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditJobRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditLedgerRepository;
import com.chuseok22.elumserver.license.core.PlanType;
import jakarta.persistence.EntityManager;
import java.time.LocalDateTime;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class CreditAccountServiceTest {

  private static final String MEMBER_ID = "m1";
  private static final String ACCOUNT_ID = "acc1";
  /// 2026-09-23(수) 15:00 — 2026-W39 (09-21 ~ 09-28).
  private static final LocalDateTime NOW = LocalDateTime.of(2026, 9, 23, 15, 0);
  private static final LocalDateTime LAST_WEEK = NOW.minusWeeks(1);

  @Mock
  private AiCreditAccountRepository accountRepository;
  @Mock
  private AiCreditGrantRepository grantRepository;
  @Mock
  private AiCreditJobRepository jobRepository;
  @Mock
  private AiCreditLedgerRepository ledgerRepository;

  @Mock
  private EntityManager entityManager;

  private final CreditTestStore store = new CreditTestStore();
  private CreditAccountService service;
  private AiCreditPolicy policy;

  @BeforeEach
  void setUp() {
    store.wire(accountRepository, grantRepository, jobRepository, ledgerRepository);
    service = new CreditAccountService(accountRepository, grantRepository, jobRepository, ledgerRepository, CreditTestStore.weekPeriodSettings(), entityManager);
    policy = AiCreditPolicy.disabledDefault();
    policy.setVersion(1);
    policy.setEnabled(true);
    policy.setWeeklyGrantJson("{\"FREE\":100,\"PRO\":300}");
  }

  @Test
  @DisplayName("(b) 이번 주 지급이 이미 있으면 새로 만들지 않는다 — 다 써서 0 이어도")
  void ensureWeeklyGrant_idempotent() {
    AiCreditAccount account = store.account(ACCOUNT_ID, MEMBER_ID);
    store.weekly(ACCOUNT_ID, NOW, 100, 0);

    service.ensureWeeklyGrant(account, policy, PlanType.FREE, NOW);

    assertThat(store.grants).hasSize(1);
    assertThat(store.ledger).isEmpty();
  }

  @Test
  @DisplayName("예약이 남은 양보다 많아도 사용 가능은 0 아래로 내려가지 않는다")
  void balance_neverNegative() {
    AiCreditAccount account = store.account(ACCOUNT_ID, MEMBER_ID);
    store.weekly(ACCOUNT_ID, NOW, 100, 1);
    store.reservedJob(ACCOUNT_ID, "k1", CreditJobKind.ROUTINE_CREATE, 3, NOW);

    assertThat(service.balance(account, NOW).available()).isZero();
  }

  @Test
  @DisplayName("다른 회원이 쓰고 있는 신원 계정은 빼앗지 않는다")
  void linkIdentity_doesNotStealLiveAccount() {
    AiCreditAccount other = store.account(ACCOUNT_ID, "other");
    other.setIdentityKey("hash");

    service.linkIdentity("m2", "hash");

    assertThat(other.getMemberId()).isEqualTo("other");
  }
}
