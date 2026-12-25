package com.chuseok22.elumserver.credit.application.service;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.credit.application.dto.response.CreditSummaryResponse;
import com.chuseok22.elumserver.credit.core.CreditAction;
import com.chuseok22.elumserver.credit.core.CreditJobStatus;
import com.chuseok22.elumserver.credit.core.CreditLedgerType;
import com.chuseok22.elumserver.credit.core.CreditPeriod;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditAccount;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditJob;
import com.chuseok22.elumserver.credit.infrastructure.entity.AiCreditPolicy;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditJobRepository;
import com.chuseok22.elumserver.credit.infrastructure.repository.AiCreditLedgerRepository;
import com.chuseok22.elumserver.license.application.service.EntitlementService;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;
import java.util.Objects;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * 보호자에게 보여 줄 크레딧 요약과 "지금 시작할 수 있는가" 판정.
 *
 * <p>조회도 쓰기가 있다 — 이번 주기 지급을 만들고 멈춘 예약을 푼다. 그래서 계정을 잠근 트랜잭션 안에서 한다.
 * 장부를 못 읽으면 막는다(fail-closed, AI_CREDIT_UNAVAILABLE) — 0 을 돌려주면 보호자는 다 썼다고 믿는다.
 */
@Slf4j
@Service
public class CreditQueryService {

  /// 일과 하나의 최대 카드 수. RoutineAiPipeline.MAX_STEPS · RoutineService.STEP_MAX_COUNT 와 같은 값이다.
  public static final int MAX_CARDS_PER_ROUTINE = 10;

  /// 잔액을 줄이는 확정 줄 2개: 사용, 초과 (RESERVE 는 해제로 잔액이 되살아날 수 있어 제외, GRANT·EXPIRE 도 제외)
  private static final List<CreditLedgerType> DEPLETING_LEDGER_TYPES =
    List.of(CreditLedgerType.CONSUME, CreditLedgerType.OVERAGE);

  private final CreditPolicyService policyService;
  private final CreditAccountService accountService;
  private final CreditReservationService reservationService;
  private final CreditBreakdownService breakdownService;
  private final EntitlementService entitlementService;
  private final AiCreditJobRepository jobRepository;
  private final AiCreditLedgerRepository ledgerRepository;
  private final TransactionTemplate transaction;
  private final Clock clock;

  // 생성자가 둘이라 스프링이 쓸 것을 명시한다. 빠뜨리면 서버가 뜨지 않는다.
  @Autowired
  public CreditQueryService(
    CreditPolicyService policyService, CreditAccountService accountService,
    CreditReservationService reservationService, CreditBreakdownService breakdownService,
    EntitlementService entitlementService, AiCreditJobRepository jobRepository, AiCreditLedgerRepository ledgerRepository,
    PlatformTransactionManager transactionManager
  ) {
    this(policyService, accountService, reservationService, breakdownService, entitlementService, jobRepository,
      ledgerRepository, transactionManager, Clock.systemDefaultZone());
  }

  CreditQueryService(
    CreditPolicyService policyService, CreditAccountService accountService,
    CreditReservationService reservationService, CreditBreakdownService breakdownService,
    EntitlementService entitlementService, AiCreditJobRepository jobRepository, AiCreditLedgerRepository ledgerRepository,
    PlatformTransactionManager transactionManager, Clock clock
  ) {
    this.policyService = policyService;
    this.accountService = accountService;
    this.reservationService = reservationService;
    this.breakdownService = breakdownService;
    this.entitlementService = entitlementService;
    this.jobRepository = jobRepository;
    this.ledgerRepository = ledgerRepository;
    this.transaction = new TransactionTemplate(transactionManager);
    this.clock = clock;
  }

  /**
   * 내 크레딧 요약. 꺼져 있으면 enabled=false · 0 · can*=true.
   *
   * @throws CustomException AI_CREDIT_UNAVAILABLE — 장부를 읽지 못했다
   */
  public CreditSummaryResponse getMine(String memberId) {
    AiCreditPolicy policy = currentPolicy();
    if (!policy.isEnabled()) {
      return CreditSummaryResponse.disabled(MAX_CARDS_PER_ROUTINE, accountService.periodUnit());
    }
    Snapshot snapshot = snapshot(memberId, policy);
    CreditBalance balance = snapshot.balance();
    int routineText = policy.costOf(CreditAction.ROUTINE_TEXT);
    int cardImage = policy.costOf(CreditAction.CARD_IMAGE);
    int imageRegenerate = policy.costOf(CreditAction.IMAGE_REGENERATE);
    List<CreditSummaryResponse.InProgress> inProgress = snapshot.reservedJobs().stream()
      .sorted(Comparator.comparing(AiCreditJob::getStartedAt, Comparator.nullsLast(Comparator.naturalOrder())))
      .map(job -> new CreditSummaryResponse.InProgress(job.getId(), job.getKind().name(), job.getStartedAt()))
      .toList();
    return new CreditSummaryResponse(
      true,
      balance.available(),
      balance.weeklyGrant(),
      balance.bonus(),
      balance.used(),
      balance.reserved(),
      balance.period().start(),
      balance.period().end(),
      // 주기를 잰 시계와 같은 시간대로 오프셋을 붙인다 (운영 TZ=Asia/Seoul → +09:00).
      balance.period().end().atZone(clock.getZone()).toOffsetDateTime(),
      new CreditSummaryResponse.Costs(routineText, cardImage, imageRegenerate),
      MAX_CARDS_PER_ROUTINE,
      inProgress,
      // 일과 시작 기준은 예약과 같은 값 (글 무료 권한이면 그림 한 장 단가)
      !snapshot.isFrozen() && balance.available() >= snapshot.routineCreateStartCost(),
      !snapshot.isFrozen() && balance.available() >= cardImage,
      snapshot.freeImageRegeneratesLeftToday(),
      balance.period().unit(),
      snapshot.breakdown(),
      reservationService.freeRegenerateDailyCap()
    );
  }

  /**
   * AI 일과를 시작할 수 있는지 본다. 추가 질문처럼 차감은 없지만 곧 일과 생성으로 이어지는 호출이 앞에서 부른다
   * — 잔액 0 에서 질문을 만들어 주고 카드 만들기에서 막으면 보호자가 입력만 두 번 한다.
   *
   * @throws CustomException AI_CREDIT_ACCOUNT_FROZEN · AI_CREDIT_INSUFFICIENT · AI_CREDIT_UNAVAILABLE
   */
  public void requireCanStartRoutine(String memberId) {
    AiCreditPolicy policy = currentPolicy();
    if (!policy.isEnabled()) {
      return;
    }
    Snapshot snapshot = snapshot(memberId, policy);
    if (snapshot.isFrozen()) {
      throw new CustomException(ErrorCode.AI_CREDIT_ACCOUNT_FROZEN);
    }
    if (snapshot.balance().available() < snapshot.routineCreateStartCost()) {
      log.info("[credit query] insufficient credit, follow-up question blocked : memberId={}, available={}", memberId, snapshot.balance().available());
      throw new CustomException(ErrorCode.AI_CREDIT_INSUFFICIENT);
    }
  }

  /// 설정한 주기 단위로 now 가 든 주기 (다시 채움 알림이 지난 주기를 구할 때)
  public CreditPeriod currentPeriod(LocalDateTime now) {
    return accountService.currentPeriod(now);
  }

  /// 주기 안에 사용·초과로 잔액이 0 이하가 된 계정의 회원 id (지급·만료 줄 제외, memberId 가 없는(완전 삭제된) 계정 제외)
  public List<String> memberIdsDepletedIn(CreditPeriod period) {
    return ledgerRepository.findMemberIdsWithBalanceDepletedIn(DEPLETING_LEDGER_TYPES, period.start(), period.end())
      .stream().filter(Objects::nonNull).toList();
  }

  private AiCreditPolicy currentPolicy() {
    try {
      return policyService.current();
    } catch (RuntimeException e) {
      log.error("[credit query] policy lookup failed, blocking", e);
      throw new CustomException(ErrorCode.AI_CREDIT_UNAVAILABLE);
    }
  }

  /// 계정을 잠그고 멈춘 예약 정리 → 이번 주기 지급 보장 → 잔액을 한 트랜잭션에서 읽는다.
  /// 지급량은 주기 시작 때 정책으로 정한다(grantPolicyFor) — 주기 중간 NEXT_PERIOD 발행이 이번 주기로 새지 않게.
  private Snapshot snapshot(String memberId, AiCreditPolicy policy) {
    Snapshot snapshot;
    try {
      snapshot = transaction.execute(status -> {
        LocalDateTime now = LocalDateTime.now(clock);
        // expireStale 이 먼저 계정을 잠근다(같은 트랜잭션이라 아래 lockAccount 는 같은 행을 다시 받는다).
        reservationService.expireStale(memberId);
        AiCreditAccount account = accountService.lockAccount(memberId);
        accountService.ensureWeeklyGrant(account, policyService::grantPolicyFor, entitlementService.planOf(memberId), now);
        CreditBalance balance = accountService.balance(account, now);
        List<AiCreditJob> reserved = jobRepository.findByAccountIdAndStatus(account.getId(), CreditJobStatus.RESERVED);
        int freeRegeneratesLeft = reservationService.freeRegeneratesLeftToday(account, now);
        int routineCreateStartCost = reservationService.routineCreateStartCost(account, policy);
        List<CreditSummaryResponse.BreakdownLine> breakdown = breakdownService.linesOf(
          account.getId(), now, balance.period().start(), clock.getZone());
        return new Snapshot(balance, reserved, account.isFrozen(), freeRegeneratesLeft, routineCreateStartCost, breakdown);
      });
    } catch (CustomException e) {
      throw e;
    } catch (RuntimeException e) {
      log.error("[credit query] lookup failed (ledger error), blocking : memberId={}", memberId, e);
      throw new CustomException(ErrorCode.AI_CREDIT_UNAVAILABLE);
    }
    if (snapshot == null) {
      log.error("[credit query] lookup returned empty : memberId={}", memberId);
      throw new CustomException(ErrorCode.AI_CREDIT_UNAVAILABLE);
    }
    return snapshot;
  }

  private record Snapshot(
    CreditBalance balance, List<AiCreditJob> reservedJobs, boolean isFrozen, int freeImageRegeneratesLeftToday,
    int routineCreateStartCost, List<CreditSummaryResponse.BreakdownLine> breakdown
  ) {

  }
}
