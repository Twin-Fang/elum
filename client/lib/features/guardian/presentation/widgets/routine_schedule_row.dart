import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../shared/models/routine.dart';
import '../../../member/application/plan_access.dart';
import '../../../subscription/domain/plan_benefit.dart';
import '../../application/routine_schedule_controller.dart';
import 'routine_schedule_labels.dart';
import 'routine_schedule_sheet.dart';
import 'routine_setting_row.dart';

/// 일과관리 원본 상세 시트의 반복 줄 (#782): `반복 정하기` / `반복` + `월, 수, 금 오전 8:00` / 쉬는 중 (+ Free 면 Pro 배지) · 누르면 반복 시트
///
/// 보상 줄과 같은 [RoutineSettingRow]. 보이는 조건은 부르는 쪽 ([canShowRoutineScheduleProvider])
class RoutineScheduleRow extends ConsumerWidget {
  const RoutineScheduleRow({super.key, required this.routine});

  final Routine routine;

  static const rowKey = ValueKey('routine.schedule.row');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(routineScheduleOfProvider(routine.id));
    // Free 판매 중이면 눌러서 반복 시트의 Pro 안내로 감 (멈춘 예약도 Pro 가 있어야 다시 돎)
    final shouldShowProBadge = ref
        .watch(planAccessProvider)
        .shouldShowTeaserFor(PlanBenefit.routineSchedule);
    // 반복 없음 > `반복 정하기`, 있으면 `반복` + 요약 (쉬는 중이면 그 사실)
    final scheduleSummary = switch (schedule) {
      null => null,
      final paused when paused.isPaused => context.l10n.routineSchedulePaused,
      final active => routineScheduleSummaryLabel(context, active),
    };
    return RoutineSettingRow(
      key: rowKey,
      iconAsset: AppAssets.featureIconSchedule,
      label: scheduleSummary == null ? context.l10n.routineScheduleRowOff : context.l10n.routineDetailRepeatLabel,
      valueLabel: scheduleSummary,
      semanticLabel: context.l10n.routineScheduleRowLabel,
      shouldShowProBadge: shouldShowProBadge,
      onTap: () => RoutineScheduleSheet.show(context, routine),
    );
  }
}
