import 'package:flutter/material.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/content_locale.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../shared/models/routine.dart';
import 'routine_setting_row.dart';

/// 일과 상세 보상 줄 (반복 줄과 같은 [RoutineSettingRow]): 없으면 `보상 정하기`, 있으면 `보상` + 보상 글
///
/// [onTap] 이 있으면 `>` 와 함께 눌려 보상 고치기로 감. 고칠 수 없는 일과(지난 · 끝낸 · 남이 만든)는 보기만
class RoutineDetailRewardRow extends StatelessWidget {
  const RoutineDetailRewardRow({super.key, required this.routine, this.onTap});

  final Routine routine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasReward = routine.hasReward;
    return RoutineSettingRow(
      iconAsset: AppAssets.featureIconReward,
      label: hasReward ? l10n.routineDetailRewardLabel : l10n.routineDetailRewardAdd,
      // 보상 글은 일과 언어
      valueLabel: hasReward ? routine.rewardText.trim() : null,
      valueLanguageWrapper: (valueText) => ContentLocale(language: routine.language, child: valueText),
      semanticLabel: hasReward ? l10n.routineDetailRewardEditLabel : l10n.routineDetailRewardAdd,
      onTap: onTap,
    );
  }
}
