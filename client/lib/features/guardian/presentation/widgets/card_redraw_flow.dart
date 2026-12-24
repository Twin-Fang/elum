import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/elum_state_icon.dart';
import '../../../../core/widgets/elum_toast.dart';
import '../../../../core/widgets/show_failure.dart';
import '../../../../shared/models/action_card.dart';
import '../../../credit/application/credit_top_up_entry.dart';
import '../../../subscription/application/plan_paywall_entry.dart';
import '../../application/card_photo_controller.dart';
import '../../application/card_redraw_jobs.dart';
import '../../application/routine_notifier.dart';
import '../../domain/image_redraw_hint.dart';
import 'card_image_candidate_sheet.dart';
import 'card_regenerate_sheet.dart';

/// 그리기 실패 팝업의 에러 코드 (서버 코드가 없을 때)
const cardRedrawErrorCode = 'E-CARD-REGENERATE';

/// 새 그림 받기·바꾸기 실패 팝업의 에러 코드 (서버 코드가 없을 때)
const cardCandidateErrorCode = 'E-CARD-CANDIDATE';

/// 응답을 놓친 뒤 서버에서도 새 그림을 끝내 찾지 못함 (#1553)
const cardRedrawResultLostErrorCode = 'E-CARD-REGENERATE-LOST';

/// 카드 그림 새로 그리기 흐름: 요청 시트 > 그리기(카드별 보관소, 화면이 사라져도 계속) > 고르기 > 바꾸기 · 버리기
///
/// 결과는 그 카드를 보여 주는 그림 칸이 [handleFinishedCardRedraw] 로 처리. 칸이 없으면 실패만 맨 위 화면에 알리고,
/// 다 그린 그림은 보관했다가 그 카드를 다시 열 때 고르기 (#1553). 어느 단계에서 실패해도 카드 그림은 그대로
Future<void> runCardRedrawFlow({
  required BuildContext context,
  required WidgetRef ref,
  required String routineId,
  required ActionCard step,
}) async {
  final isFirstPicture = !step.isAiPicture;
  final request = await CardRegenerateSheet.show(context, ref, isFirstPicture: isFirstPicture);
  if (request == null || !context.mounted) return;
  await _startRedraw(context: context, ref: ref, routineId: routineId, step: step, request: request);
}

/// 같은 요청으로 그리기 시작 > 끝까지 기다림 > 그림 칸이 없으면 실패만 맨 위 화면에 알림
Future<void> _startRedraw({
  required BuildContext context,
  required WidgetRef ref,
  required String routineId,
  required ActionCard step,
  required CardRedrawRequest request,
}) async {
  // await 뒤 시트가 사라져도 쓸 수 있게 미리 잡아 둠
  final redrawJobs = ref.read(cardRedrawJobsProvider.notifier);
  final rootContext = Overlay.of(context, rootOverlay: true).context;
  final messenger = ScaffoldMessenger.maybeOf(rootContext);
  await redrawJobs.draw(
    routineId: routineId,
    stepId: step.id,
    request: request,
    isFirstPicture: !step.isAiPicture,
  );

  // 그 카드를 보여 주는 칸이 있으면 그 칸이 결과를 처리 (고르기·Pro·크레딧 안내 포함)
  if (redrawJobs.hasViewer(routineId, step.id)) return;
  // 칸이 없음: 고르기는 그 카드를 다시 열 때 (다 그렸다고 토스트로만 알림). 실패는 지금 팝업
  final finishedJob = redrawJobs.jobFor(routineId, step.id);
  if (finishedJob is CardRedrawReady) {
    if (rootContext.mounted) {
      showElumToastOn(
        messenger,
        rootContext.l10n.cardRedrawReadyAwayToast,
        state: ElumStateKind.success,
      );
    }
    return;
  }
  if (finishedJob is! CardRedrawFailed) return;
  final failedJob = redrawJobs.takeFinished(routineId, step.id);
  if (failedJob is! CardRedrawFailed || !rootContext.mounted) return;
  await _showRedrawFailure(rootContext, failedJob);
}

/// 끝난 다시 그리기 결과 처리 (그림 칸이 부름): 고르기 기다림 > 고르기 시트, 실패 > Pro·크레딧 안내 또는 실패 팝업
Future<void> handleFinishedCardRedraw({
  required BuildContext context,
  required WidgetRef ref,
  required String routineId,
  required ActionCard step,
  required CardRedrawJob job,
}) async {
  switch (job) {
    case CardRedrawReady():
      await _pickAndApply(context: context, ref: ref, routineId: routineId, step: step, readyJob: job);
    case CardRedrawFailed():
      await _handleRedrawFailure(context: context, ref: ref, routineId: routineId, step: step, failedJob: job);
    case CardRedrawDrawing():
      // 아직 그리는 중: 끝나면 다시 불림
      return;
  }
}

/// 실패 처리: 서버 Pro 거절 > Pro 안내, 크레딧 부족 > 크레딧 더 받기 (받으면 `이어서 그리기`), 그 밖 > 실패 팝업
Future<void> _handleRedrawFailure({
  required BuildContext context,
  required WidgetRef ref,
  required String routineId,
  required ActionCard step,
  required CardRedrawFailed failedJob,
}) async {
  final failure = failedJob.failure;
  if (failedJob.kind == CardRedrawFailureKind.draw) {
    if (await handleProOnlyRejection(context, ref, failure)) return;
    if (!context.mounted) return;
    if (isCreditInsufficientFailure(failure)) {
      await openCreditTopUpAfterShortage(
        context,
        ref,
        retry: (
          label: context.l10n.creditTopUpRedrawContinue,
          run: () async {
            if (!context.mounted) return;
            await _startRedraw(
              context: context,
              ref: ref,
              routineId: routineId,
              step: step,
              request: failedJob.request,
            );
          },
        ),
      );
      return;
    }
  }
  if (!context.mounted) return;
  await _showRedrawFailure(context, failedJob);
}

/// 실패 팝업 3가지 (모두 에러 코드 + 크레딧 여부)
/// 그리기 실패: 서버가 예약 반환 / 결과 놓침: 후보가 없어 정산 안 됨 / 그린 뒤 받기 실패: 이미 그려 크레딧 씀
Future<void> _showRedrawFailure(BuildContext context, CardRedrawFailed failedJob) {
  final l10n = context.l10n;
  switch (failedJob.kind) {
    case CardRedrawFailureKind.draw:
      return showFailure(
        context,
        failedJob.failure,
        title: failedJob.isFirstPicture ? l10n.cardFirstDrawFailedTitle : l10n.cardRegenerateFailedTitle,
        fallback: l10n.cardRedrawFailedFallback,
        fallbackCode: cardRedrawErrorCode,
      );
    case CardRedrawFailureKind.resultLost:
      return showFailure(
        context,
        null,
        title: l10n.cardRedrawResultLostTitle,
        fallback: l10n.cardRedrawResultLostFallback,
        fallbackCode: cardRedrawResultLostErrorCode,
      );
    case CardRedrawFailureKind.candidateLoad:
      return showFailure(
        context,
        failedJob.failure,
        title: l10n.cardCandidateLoadFailedTitle,
        // 그리기는 끝나 크레딧을 이미 씀 (그리기 실패와 문구가 다름)
        fallback: l10n.cardCandidateFailedFallback,
        fallbackCode: cardCandidateErrorCode,
      );
  }
}

/// 고르기 > 바꾸기 · 버리기 (원래 그림이면 후보만 버림, 크레딧은 그릴 때 이미 씀)
Future<void> _pickAndApply({
  required BuildContext context,
  required WidgetRef ref,
  required String routineId,
  required ActionCard step,
  required CardRedrawReady readyJob,
}) async {
  // await 뒤 시트가 사라져도 끝까지 반영할 수 있게 미리 잡아 둠
  final notifier = ref.read(routineFlowProvider.notifier);
  final controller = ref.read(cardPhotoControllerProvider);
  final rootContext = Overlay.of(context, rootOverlay: true).context;
  final messenger = ScaffoldMessenger.maybeOf(context);
  BuildContext targetContext() => context.mounted ? context : rootContext;

  final isApplied = await CardImageCandidateSheet.show(
    context,
    routineId: routineId,
    step: step,
    candidateImageBytes: readyJob.candidateImageBytes,
  );
  if (!isApplied) {
    await controller.discardCandidate(routineId: routineId, stepId: step.id);
    return;
  }

  final applyResult = await controller.applyCandidate(
    routineId: routineId,
    stepId: step.id,
    candidateImagePath: readyJob.candidateImagePath,
  );
  final appliedCard = applyResult.card;
  if (appliedCard != null) {
    // 새 imagePath 가 오면 이미지 캐시 열쇠가 달라져 그림이 바뀐다
    notifier.applyStepImage(step.id, appliedCard.imagePath!, isAiPicture: true);
    if (rootContext.mounted) {
      showElumToastOn(
        messenger,
        rootContext.l10n.cardCandidateAppliedToast,
        state: ElumStateKind.success,
      );
    }
    return;
  }
  final failureContext = targetContext();
  if (!failureContext.mounted) return;
  await showFailure(
    failureContext,
    applyResult.failure,
    title: failureContext.l10n.cardCandidateApplyFailedTitle,
    fallback: failureContext.l10n.cardCandidateFailedFallback,
    fallbackCode: cardCandidateErrorCode,
  );
}
