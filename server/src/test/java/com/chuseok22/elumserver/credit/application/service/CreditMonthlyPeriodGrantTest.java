package com.chuseok22.elumserver.credit.application.service;

import static org.assertj.core.api.Assertions.assertThat;

import com.chuseok22.elumserver.credit.core.CreditGrantSource;
import com.chuseok22.elumserver.credit.core.CreditLedgerType;
import com.chuseok22.elumserver.credit.core.CreditPeriodUnit;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditAccount;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditGrant;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditPolicy;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditAccountRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditGrantRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditJobRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditLedgerRepository;
import com.chuseok22.elumserver.license.core.PlanType;
import jakarta.persistence.EntityManager;
import java.time.LocalDateTime;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

/// 달 주기 지급: 설정이 MONTH 일 때 지급·만료·전환이 한 달 단위로 맞는가
@ExtendWith(MockitoExtension.class)
class CreditMonthlyPeriodGrantTest {

  private static final String ACCOUNT_ID = "acc1";
  /// 2026-11-10(화) 15:00 — 2026-M11 (11-01 ~ 12-01), 주로는 2026-W46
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
  private EntityManager entityManager;

  private final CreditTestStore store = new CreditTestStore();
  private AiCreditPolicy policy;

  @BeforeEach
  void setUp() {
    store.wire(accountRepository, grantRepository, jobRepository, ledgerRepository);
    policy = AiCreditPolicy.disabledDefault();
    policy.setVersion(1);
    policy.setEnabled(true);
    policy.setWeeklyGrantJson("{\"FREE\":10,\"PRO\":100}");
  }

  private CreditAccountService serviceWith(CreditPeriodUnit unit) {
    return new CreditAccountService(accountRepository, grantRepository, jobRepository, ledgerRepository,
      CreditTestStore.periodSettingsOf(unit), entityManager);
  }

  @Test
  @DisplayName("같은 달에 몇 번을 조회해도 지급은 한 번이다 — 두 번 지급되면 크레딧이 공짜로 늘어난다")
  void monthlyGrant_notDuplicatedInSameMonth() {
    AiCreditAccount account = store.account(ACCOUNT_ID, "m1");
    CreditAccountService service = serviceWith(CreditPeriodUnit.MONTH);

    service.ensureWeeklyGrant(account, policy, PlanType.FREE, NOW);
    service.ensureWeeklyGrant(account, policy, PlanType.FREE, NOW.plusWeeks(2));
    service.ensureWeeklyGrant(account, policy, PlanType.FREE, LocalDateTime.of(2026, 11, 30, 23, 59));

    assertThat(store.grants).hasSize(1);
    assertThat(store.ledgerOf(CreditLedgerType.GRANT)).hasSize(1);
  }
}
