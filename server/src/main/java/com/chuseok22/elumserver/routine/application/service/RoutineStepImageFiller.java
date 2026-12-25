package com.chuseok22.elumserver.routine.application.service;

import com.chuseok22.elumserver.ai.core.AiCallContext;
import com.chuseok22.elumserver.ai.core.GeneratedImage;
import com.chuseok22.elumserver.ai.application.service.CardImageGenerator;
import com.chuseok22.elumserver.ai.infrastructure.client.ImageClientRouter;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.locale.AppLocale;
import com.chuseok22.elumserver.credit.application.service.CreditReservationService;
import com.chuseok22.elumserver.member.infrastructure.entity.CharacterType;
import com.chuseok22.elumserver.member.infrastructure.entity.ImageStyle;
import com.chuseok22.elumserver.routine.infrastructure.guard.RoutineStepImageThrottle;
import com.chuseok22.elumserver.routine.infrastructure.repository.RoutineStepRepository;
import com.chuseok22.elumserver.routine.infrastructure.storage.RoutineImageStorage;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

/**
 * 보호자가 직접 추가한 카드의 그림을 <b>나중에</b> 채운다. 그림이 없으면 글을 못 읽는 사용자에게는 빈 카드다 (서비스 원칙 3).
 *
 * <p>{@code RoutineService} 안에 두면 자기 호출이라 {@code @Transactional}이 프록시를 타지 않고, 커밋 뒤 다른 스레드에서
 * 도는 코드라 트랜잭션이 열리지 않는다. 그래서 별도 빈이며, 경로 저장도 리포지토리의 한 줄 UPDATE 가 자기 트랜잭션으로 한다.
 *
 * <ul>
 *   <li><b>응답을 붙잡지 않는다</b> — 별도 스레드에서 돈다. 클라는 {@code imagePath}가 빌 동안 "그림 만드는 중"을 띄운다.</li>
 *   <li><b>커밋 뒤에 시작한다</b> — 롤백되면 카드 없이 그림 파일만 남는다.</li>
 *   <li><b>실패해도 삼킨다</b> — {@code imagePath}를 {@code null}로 두면 클라가 기본 그림으로 채운다(서비스 원칙 6).</li>
 *   <li><b>비용 장치에 걸리면 그림만 건너뛴다</b> — 하루 비용 상한·회원별 그림 횟수. 카드 추가는 거절하지 않는다.</li>
 * </ul>
 *
 * <p>카드당 한 번만 부른다. 카드가 이미 화면에 있고 실패는 기본 그림으로 덮이므로 재시도는 비용만 배로 든다.
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class RoutineStepImageFiller {

  private final CardImageGenerator cardImageGenerator;
  private final RoutineImageStorage routineImageStorage;
  private final RoutineStepRepository routineStepRepository;
  private final AiDailyBudgetGuard aiDailyBudgetGuard;
  private final RoutineStepImageThrottle routineStepImageThrottle;
  private final CreditReservationService creditReservationService;

  /// 가상 스레드라 몇 초짜리 HTTP 대기에 OS 스레드를 묶어 두지 않는다.
  private final ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor();

  /**
   * 지금 트랜잭션이 커밋되면 그림 생성을 시작하도록 예약한다.
   *
   * <p>트랜잭션 밖에서 불리거나 설명이 비어 있으면 아무 일도 하지 않는다 —
   * 빈 프롬프트로 부르면 돈만 쓰고 엉뚱한 그림이 나온다.
   */
  /// @param seedKey     {@code FluxSeed.routineKey} — 일과를 만들 때와 같은 seed 로 그려 같은 캐릭터가 나온다
  /// @param imageStyle  이룸이의 그림 방식. 실사면 실사 프롬프트로 그린다. 직접 사진은 호출부가 예약 전에 걸러 여기 오지 않는다
  /// @param creditJobId 이 그림에 잡아 둔 크레딧 작업. 크레딧이 꺼져 있으면 null. 그림을 붙이면 정산,
  ///                    못 붙이면 반환한다 — 어느 쪽으로든 반드시 끝낸다
  public void scheduleAfterCommit(
    String memberId, String routineId, String stepId, String description, CharacterType characterType,
    String seedKey, String creditJobId, ImageStyle imageStyle
  ) {
    if (description == null || description.isBlank()) {
      releaseCredit(creditJobId, "설명이 비어 그림을 만들지 않음");
      return;
    }
    if (!TransactionSynchronizationManager.isSynchronizationActive()) {
      // 트랜잭션 밖이면 예약도 같은 트랜잭션에 없었다(합류할 곳이 없어 따로 커밋됐다). 그림을 못 만드니 돌려준다.
      releaseCredit(creditJobId, "트랜잭션 밖 — 그림 예약을 걸 수 없음");
      return;
    }
    // 커밋 콜백은 요청 스레드의 언어가 비워진 뒤에 돈다 - 예약 때 잡아 그림 스레드에 세운다
    AppLocale contentLocale = AiCallContext.currentContentLocale();
    TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
      @Override
      public void afterCommit() {
        try {
          executor.execute(() -> {
            AiCallContext.setContentLocale(contentLocale);
            fill(memberId, routineId, stepId, description, characterType, seedKey, creditJobId, imageStyle);
          });
        } catch (RuntimeException e) {
          // 실행기가 거절하면(종료 중) 그림은 없다. 예약만 돌려준다.
          log.warn("[routine step image] job for added card did not start : routineId={}, stepId={}", routineId, stepId, e);
          releaseCredit(creditJobId, "그림 작업 시작 실패");
        }
      }
    });
  }

  /**
   * 그림을 만들어 저장하고 경로를 채운다. 어떤 실패도 밖으로 내지 않는다.
   *
   * <p>돈을 쓰기 직전에 두 관문을 본다. 걸리면 그림만 건너뛰고 카드는 그대로 둔다 —
   * 클라가 기본 그림으로 채운다. 그림이 실패했을 때와 같은 결과다.
   * <ol>
   *   <li>서비스 전체 하루 비용 상한</li>
   *   <li>회원별 추가 그림 횟수 — 추가·삭제를 되풀이해도 끝이 있게</li>
   * </ol>
   * 상한을 먼저 본다. 상한 때문에 건너뛴 그림이 회원의 횟수를 깎으면 안 된다.
   */
  void fill(
    String memberId, String routineId, String stepId, String description, CharacterType characterType,
    String seedKey, String creditJobId, ImageStyle imageStyle
  ) {
    // 이 스레드는 요청 스레드가 아니라 회원 맥락이 없다(addStep 은 세우지 않는다). 여기서 세워야
    // 그림 호출 기록에 회원이 남아 계정별로 볼 수 있다.
    AiCallContext.setMemberId(memberId);
    AiCallContext.setCreditJobId(creditJobId);
    // 그림을 붙이고 정산했으면 null. 그 밖의 모든 출구(건너뜀·실패·예외)는 finally 에서 이 까닭으로 반환한다.
    String releaseReason = "그림 생성 중단";
    try {
      // 그새 카드(또는 일과·이룸이)가 지워졌으면 그림을 만들지 않는다 — 한 장 한 장이 돈이다 (다중 보호자 E18).
      // 비용 관문보다 먼저 본다. 없는 카드 때문에 회원의 그림 횟수가 깎이면 안 된다.
      if (!routineStepRepository.existsById(stepId)) {
        log.warn("[routine step image] no card to fill, stopping : routineId={}, stepId={}", routineId, stepId);
        releaseReason = "카드가 지워짐";
        return;
      }
      if (aiDailyBudgetGuard.isReached()) {
        log.warn("[routine step image] daily AI cost cap, keeping default image : routineId={}, stepId={}",
          routineId, stepId);
        releaseReason = "하루 비용 상한";
        return;
      }
      if (!routineStepImageThrottle.tryAcquire(memberId)) {
        log.warn("[routine step image] too frequent, skipping this image : memberId={}, routineId={}, stepId={}",
          memberId, routineId, stepId);
        releaseReason = "추가 그림 횟수 제한";
        return;
      }
      // 직접 추가한 카드엔 영어 장면이 없다 — FLUX 면 CardImageGenerator 가 번역한다.
      GeneratedImage image = cardImageGenerator.generate(
        new CardImageGenerator.CardImageRequest(description, null, characterType, seedKey, imageStyle));
      if (image == null) {
        log.warn("[routine step image] empty image returned : routineId={}, stepId={}", routineId, stepId);
        releaseReason = "그림 생성 결과 없음";
        return;
      }
      // 추가 카드는 stepId를 batchId로 써서 자기 폴더에 담는다.
      // 일과 생성 때의 batchId에 섞으면 그 배치를 되돌릴 때(deleteBatch)
      // 나중에 추가한 그림까지 함께 지워진다.
      String imagePath = routineImageStorage.save(stepId, 1, image);
      if (routineStepRepository.updateImagePath(stepId, imagePath) == 0) {
        // 0 은 둘 중 하나다 — 그림을 만드는 사이 카드가 지워졌거나(E18 — 나가기·일과 삭제·카드 삭제),
        // 보호자가 찍은 사진으로 먼저 바꿨다. 어느 쪽이든 아무도 가리키지 않는 AI 파일은 남기지 않는다.
        // deleteBatch(stepId) 를 쓰지 않는다 — 그 폴더에는 보호자가 올린 사진도 있어 함께 지워진다.
        // 정산은 하지 않고 반환한다: 카드에 붙지 않은 그림은 청구하지 않는다. (카드 삭제와 사진 교체를
        // 구분하지 않고 같은 규칙으로 다룬다 — 두 경우 모두 보호자는 AI 그림을 받지 못했다.)
        log.warn("[routine step image] card deleted or changed to photo meanwhile, discarding AI image : routineId={}, stepId={}",
          routineId, stepId);
        routineImageStorage.delete(imagePath);
        releaseReason = "그림을 만드는 사이 카드가 지워졌거나 사진으로 바뀜";
        return;
      }
      log.info("[routine step image] done : routineId={}, stepId={}", routineId, stepId);
      // 카드에 실제로 붙었으니 청구한다. 정산은 자기 트랜잭션에서 한다(이 스레드엔 트랜잭션이 없다).
      if (creditJobId != null) {
        creditReservationService.settle(creditJobId, 0, 1, routineId, stepId);
      }
      releaseReason = null;
    } catch (Exception e) {
      // 키 없음은 설정 문제라 스택 없이 원인 1줄 (#1172)
      if (ImageClientRouter.isProviderUnavailable(e)) {
        log.warn("[card image] skipped : image provider unavailable (api key not configured), {}, routineId={}, stepId={}",
          ((CustomException) e).getDetail(), routineId, stepId);
      } else {
        log.warn("[routine step image] failed, keeping default image : routineId={}, stepId={}",
          routineId, stepId, e);
      }
      // 그림을 붙인 뒤 정산만 실패했을 수도 있다 — 그래도 반환한다. 그림 1장이 무료가 될 뿐 빚은 남기지 않는다.
      releaseReason = "그림 생성·정산 실패: " + e.getClass().getSimpleName();
    } finally {
      AiCallContext.clear();
      if (releaseReason != null) {
        releaseCredit(creditJobId, releaseReason);
      }
    }
  }

  /// 예약을 돌려준다. 크레딧이 꺼져 예약이 없으면 할 일이 없다. release 는 던지지 않는다.
  private void releaseCredit(String creditJobId, String reason) {
    if (creditJobId != null) {
      creditReservationService.release(creditJobId, reason);
    }
  }
}
