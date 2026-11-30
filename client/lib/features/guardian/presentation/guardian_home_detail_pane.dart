import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/widgets/elum_bottom_sheet.dart';
import '../../../core/widgets/elum_empty_state.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/elum_state_body.dart';
import '../../../shared/models/routine.dart';
import '../../child/application/child_routine_notifier.dart';
import '../application/home_routines.dart';
import '../application/routine_notifier.dart';
import '../application/routine_providers.dart';
import 'card_export/open_card_export.dart';
import 'widgets/routine_detail_sheet.dart';
import 'routine_reward_edit_entry.dart';

/// 가로 태블릿 홈 오른쪽 칸: 고른 오늘 일과의 상세(시트와 같은 내용, 화면 칸 안) > 카드 고치기 · 받기 (#1455)
/// 오늘 일과가 없으면 받는 중 · 실패 · 0건을 나눠 보여 줌
class GuardianHomeDetailPane extends ConsumerWidget {
  const GuardianHomeDetailPane({super.key, required this.routine});

  /// 상세를 보일 일과. null 이면 안내
  final Routine? routine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 상태가 바뀌면 (로딩 > 상세, 일과 바꿈) 툭 바뀌지 않게 짧게 겹쳐 바뀜. 동작 줄이기면 바로
    return AnimatedSwitcher(
      duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.fast,
      switchInCurve: AppMotion.standard,
      switchOutCurve: AppMotion.standard,
      child: _buildContent(context, ref),
    );
  }

  /// 칸 내용 4가지: 상세 / 오늘 일과 받는 중 / 받기 실패(코드, 다시 시도) / 0건(일과 관리로 가기)
  Widget _buildContent(BuildContext context, WidgetRef ref) {
    final routine = this.routine;
    if (routine == null) {
      final l10n = context.l10n;
      final todayRoutines = ref.watch(todayRoutinesProvider);
      if (todayRoutines.hasError) {
        return ElumStateBody(
          key: const ValueKey('detail-pane-error'),
          child: ElumErrorView.failure(
            todayRoutines.error,
            fallback: l10n.todayRoutineLoadFailedFallback,
            fallbackCode: 'E-HOME-DETAIL',
            onRetry: ref.refreshRoutines,
            compact: true,
          ),
        );
      }
      if (todayRoutines.isLoading) return const ElumStateBody.loading(key: ValueKey('detail-pane-loading'));
      return Center(
        key: const ValueKey('detail-pane-empty'),
        child: ElumEmptyState(
          size: ElumEmptyStateSize.inline,
          illustrationAsset: AppAssets.emptyStateNoRoutines,
          title: l10n.guardianHomeDetailEmptyTitle,
          actionLabel: l10n.weeklyReportGoToManage,
          onAction: () => context.go(Routes.guardianManage),
        ),
      );
    }
    // 같은 기기에서 방금 끝낸 것도 끝낸 일과로 (오늘 목록과 같은 기준)
    final isFinished =
        routine.isFinished || routineProgress(routine, ref.watch(childRoutineProvider)) >= 1;
    return ElumSheetPresentation(
      // 일과가 바뀌면 시트 상태(순서·이름)를 새로 + 바뀜 전환
      key: ValueKey(routine.id),
      isSidePanel: false,
      isInlinePane: true,
      child: RoutineDetailSheet(
        routine: routine,
        isFinished: isFinished,
        onAction: (action) => _onAction(context, ref, routine, action),
      ),
    );
  }

  /// 오늘 일과 상세의 버튼: 카드 고치기 > 검토 화면, 보상 줄 > 보상 고치기 화면, 받기 > 받기 화면 (그 밖은 오늘 일과에 없음)
  void _onAction(BuildContext context, WidgetRef ref, Routine routine, RoutineSheetAction action) {
    switch (action) {
      case RoutineSheetAction.edit:
        ref.read(routineFlowProvider.notifier).loadExisting(routine);
        context.push(Routes.routineReview);
      case RoutineSheetAction.editReward:
        openRoutineRewardEditor(context, ref, routine);
      case RoutineSheetAction.export:
        openCardExport(context, routine);
      case RoutineSheetAction.rerun || RoutineSheetAction.send || RoutineSheetAction.more:
        break;
    }
  }
}
