import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/elum_state_icon.dart';
import '../../../../core/widgets/elum_toast.dart';
import '../../../../core/widgets/show_failure.dart';
import '../../../member/application/plan_access.dart';
import '../../application/card_review_focus.dart';
import '../../application/routine_notifier.dart';
import '../../application/routine_providers.dart';
import '../widgets/card_split_sheet.dart';

/// 화면 에러 코드 (일과를 못 열었을 때)
const weeklyReportCardEditErrorCode = 'E-WEEKLY-REPORT-EDIT';

/// 리포트의 남은 카드 버튼: 원본 일과 찾기 > 나누기 시트, 또는 검토 화면에서 그 카드 수정 시트
///
/// 나누기를 못 쓰는 요금제·카드를 못 찾은 경우는 검토 화면으로
Future<void> openWeeklyReportStuckCard(
  BuildContext context,
  WidgetRef ref, {
  required String libraryRoutineId,
  required String stepTitle,
  required bool shouldSplit,
}) async {
  final l10n = context.l10n; // await 뒤에서 context 를 읽지 않으려고 미리 잡는다
  try {
    final library = await ref.read(routineLibraryProvider.future);
    if (!context.mounted) return;
    final routine = library.where((candidate) => candidate.id == libraryRoutineId).firstOrNull;
    if (routine == null) {
      await showFailureMessage(
        context,
        sentence: l10n.weeklyReportInsightStuckFixFailed,
        code: weeklyReportCardEditErrorCode,
      );
      return;
    }
    // 서버가 센 카드 이름(제목, 없으면 설명)과 같은 규칙
    final stepId = routine.steps
        .where((step) => (step.title.trim().isEmpty ? step.description : step.title) == stepTitle)
        .firstOrNull
        ?.id;
    ref.read(routineFlowProvider.notifier).loadExisting(routine);
    if (shouldSplit && stepId != null && ref.read(planAccessProvider).canSplitCards) {
      final addedCount = await CardSplitSheet.show(context, routineId: routine.id, stepId: stepId, originalTitle: stepTitle);
      if (addedCount != null && context.mounted) {
        showElumToast(
          context,
          l10n.cardSplitDoneToast(addedCount),
          state: ElumStateKind.success,
        );
      }
      return;
    }
    ref.read(cardReviewFocusStepIdProvider.notifier).request(stepId);
    await context.push(Routes.routineReview);
  } on Object catch (error) {
    if (!context.mounted) return;
    await showFailure(
      context,
      error,
      fallback: l10n.weeklyReportInsightStuckFixFailed,
      fallbackCode: weeklyReportCardEditErrorCode,
    );
  }
}
