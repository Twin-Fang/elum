package com.chuseok22.elumserver.credit.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.credit.core.CreditAccountStatus;
import com.chuseok22.elumserver.credit.core.CreditAction;
import com.chuseok22.elumserver.credit.core.CreditGrantSource;
import com.chuseok22.elumserver.credit.core.CreditJobKind;
import com.chuseok22.elumserver.credit.core.CreditJobStatus;
import com.chuseok22.elumserver.credit.core.CreditLedgerType;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditAccount;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditGrant;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditJob;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditLedger;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditPolicy;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditAccountRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditGrantRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditJobRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditLedgerRepository;
import com.chuseok22.elumserver.license.application.service.EntitlementService;
import com.chuseok22.elumserver.license.core.Entitlement;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.systemconfig.application.service.UsageLimitSettings;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import jakarta.persistence.EntityManager;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.transaction.PlatformTransactionManager;

@ExtendWith(MockitoExtension.class)
class CreditReservationServiceTest {

  private static final String MEMBER_ID = "m1";
  private static final String ACCOUNT_ID = "acc1";
  /// 2026-09-23(수) 15:00 한국 시각 — 2026-W39.
  private static final Clock CLOCK = Clock.fixed(Instant.parse("2026-09-23T06:00:00Z"), ZoneId.of("Asia/Seoul"));
  private static final LocalDateTime NOW = LocalDateTime.of(2026, 9, 23, 15, 0);
  /// 무료 다시 그리기 하루 한도 (시험값 — 한도 도달을 짧게 보기 위해 작게)
  private static final int FREE_REGENERATE_DAILY_CAP = 2;

  @Mock
  private AiCreditAccountRepository accountRepository;
  @Mock
  private AiCreditGrantRepository grantRepository;
  @Mock
  private AiCreditJobRepository jobRepository;
  @Mock
  private AiCreditLedgerRepository ledgerRepository;
  @Mock
  private CreditPolicyService policyService;
  @Mock
  private EntitlementService entitlementService;

  private final CreditTestStore store = new CreditTestStore();
  private CreditAccountService accountService;
  private CreditReservationService service;
  private AiCreditPolicy policy;
  private AiCreditAccount account;

  @BeforeEach
  void setUp() {
    store.wire(accountRepository, grantRepository, jobRepository, ledgerRepository);
    accountService = new CreditAccountService(
      accountRepository, grantRepository, jobRepository, ledgerRepository, CreditTestStore.weekPeriodSettings(), mock(EntityManager.class));
    // 트랜잭션 관리자는 목 — 트랜잭션 경계는 단위 테스트가 볼 수 없고, 안의 계산만 본다.
    service = new CreditReservationService(policyService, accountService, entitlementService,
      jobRepository, ledgerRepository, UsageLimitSettings.fromValues(Map.of(ConfigKey.IMAGE_REGENERATE_FREE_DAILY_CAP, FREE_REGENERATE_DAILY_CAP)),
      mock(PlatformTransactionManager.class), CLOCK);

    policy = AiCreditPolicy.disabledDefault();
    policy.setVersion(1);
    policy.setEnabled(true);
    policy.setWeeklyGrantJson("{\"FREE\":100,\"PRO\":100}");
    policy.setActionCostsJson("{\"ROUTINE_TEXT\":1,\"CARD_IMAGE\":1,\"IMAGE_REGENERATE\":1}");
    policy.setReservationTtlMinutes(15);
    lenient().when(policyService.current()).thenReturn(policy);
    lenient().when(policyService.grantPolicyFor(any())).thenReturn(policy);
    lenient().when(entitlementService.planOf(anyString())).thenReturn(PlanType.FREE);

    account = store.account(ACCOUNT_ID, MEMBER_ID);
  }

  /// 이번 주 지급을 미리 만들어 둔다 — 남은 양을 테스트가 정한다.
  private AiCreditGrant weeklyRemaining(int remaining) {
    return store.weekly(ACCOUNT_ID, NOW, 100, remaining);
  }

  private int available() {
    return accountService.balance(account, NOW).available();
  }

  private static void assertRejectedWith(Runnable call, ErrorCode expected) {
    assertThatThrownBy(call::run)
      .isInstanceOf(CustomException.class)
      .satisfies(e -> assertThat(((CustomException) e).getErrorCode()).isEqualTo(expected));
  }

  @Test
  @DisplayName("(b) 잔액 0 이면 AI_CREDIT_INSUFFICIENT — 작업을 만들지 않는다")
  void reserve_insufficient() {
    weeklyRemaining(0);

    assertRejectedWith(() -> service.reserve(MEMBER_ID, CreditJobKind.ROUTINE_CREATE, "key-1", true),
      ErrorCode.AI_CREDIT_INSUFFICIENT);
    assertThat(store.jobs).isEmpty();
  }

  @Test
  @DisplayName("(c) 같은 키가 이미 정산됐으면 ALREADY_SETTLED 와 저장된 일과 id — 다시 차감하지 않는다")
  void reserve_sameKeySettled() {
    weeklyRemaining(10);
    CreditReservation first = service.reserve(MEMBER_ID, CreditJobKind.ROUTINE_CREATE, "key-1", true);
    service.settle(first.jobId(), 3, 3, "routine-1", null);
    int ledgerSize = store.ledger.size();

    CreditReservation again = service.reserve(MEMBER_ID, CreditJobKind.ROUTINE_CREATE, "key-1", true);

    assertThat(again.outcome()).isEqualTo(CreditReservation.Outcome.ALREADY_SETTLED);
    assertThat(again.jobId()).isEqualTo(first.jobId());
    assertThat(again.routineId()).isEqualTo("routine-1");
    assertThat(store.ledger).hasSize(ledgerSize);
  }

  @Test
  @DisplayName("이미 정산된 작업을 다시 정산하면 그대로 돌려준다(멱등) — 두 번 차감하지 않는다")
  void settle_idempotent() {
    weeklyRemaining(100);
    CreditReservation reservation = service.reserve(MEMBER_ID, CreditJobKind.ROUTINE_CREATE, "key-1", true);
    CreditSettlement first = service.settle(reservation.jobId(), 4, 4, "routine-1", null);
    int ledgerSize = store.ledger.size();

    CreditSettlement again = service.settle(reservation.jobId(), 4, 4, "routine-1", null);

    assertThat(again.charged()).isEqualTo(first.charged());
    assertThat(again.overage()).isEqualTo(first.overage());
    assertThat(again.balanceAfter()).isEqualTo(95);
    assertThat(store.ledger).hasSize(ledgerSize);
  }

  // --- 반환 · 만료 ---

  @Test
  @DisplayName("(h) 반환하면 RELEASED 이고 잔액이 되돌아온다")
  void release_restoresBalance() {
    weeklyRemaining(1);
    CreditReservation reservation = service.reserve(MEMBER_ID, CreditJobKind.ROUTINE_CREATE, "key-1", true);

    service.release(reservation.jobId(), "AI 생성 실패");

    AiCreditJob job = store.job(reservation.jobId()).orElseThrow();
    assertThat(job.getStatus()).isEqualTo(CreditJobStatus.RELEASED);
    assertThat(job.getFailReason()).isEqualTo("AI 생성 실패");
    assertThat(job.getFinishedAt()).isEqualTo(NOW);
    assertThat(available()).isEqualTo(1);
    assertThat(store.ledgerOf(CreditLedgerType.RELEASE)).singleElement().satisfies(line -> {
      assertThat(line.getDelta()).isEqualTo(1);
      assertThat(line.getBalanceAfter()).isEqualTo(1);
    });
  }
}
