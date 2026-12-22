import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/batchim.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../domain/weekly_report_insights.dart';
import 'weekly_report_insight_plate.dart';

/// 돌아보기 카드: 걸린 시간 > 가장 오래 머문 카드 (있는 것만)
///
/// 단정하지 않는 말만 씀. 일과·카드 제목은 일과 언어 글 그대로
class WeeklyReportInsightCards extends StatelessWidget {
  const WeeklyReportInsightCards({super.key, required this.insights});

  final WeeklyReportInsights insights;

  static bool hasContent(WeeklyReportInsights insights) => insights.duration != null || insights.slowestStep != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final duration = insights.duration;
    final slowestStep = insights.slowestStep;
    final plates = <Widget>[
      if (duration != null)
        WeeklyReportInsightPlate(
          fill: colors.routineTileBg,
          accent: colors.textSecondary,
          iconAsset: AppAssets.iconTimePast,
          title: l10n.weeklyReportInsightDurationTitle,
          line: l10n.weeklyReportInsightDurationLine(
            duration.routineTitle,
            duration.previousAverageMinutes,
            duration.currentAverageMinutes,
          ),
        ),
      if (slowestStep != null)
        WeeklyReportInsightPlate(
          fill: colors.routineTileBg,
          accent: colors.textSecondary,
          iconAsset: AppAssets.iconPlayingCards,
          title: l10n.weeklyReportInsightSlowestTitle,
          line: l10n.weeklyReportInsightSlowestLine(
            slowestStep.routineTitle,
            slowestStep.stepTitle,
            slowestStep.averageMinutes,
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, plate) in plates.indexed) ...[
          if (index > 0) SizedBox(height: context.space.sm.h),
          plate,
        ],
      ],
    );
  }
}

/// 잘한 것 종류 > 문장 (조사는 일과 이름 끝 글자로). 첫 화면 이야기와 돌아보기 카드 공용
String weeklyReportHighlightLine(BuildContext context, WeeklyReportHighlight highlight) {
  final l10n = context.l10n;
  return switch (highlight.kind) {
    WeeklyReportHighlightKind.firstTimeCompleted => l10n.weeklyReportInsightHighlightFirst(
      highlight.routineTitle,
      batchimOf(highlight.routineTitle),
    ),
    WeeklyReportHighlightKind.everyTimeCompleted => l10n.weeklyReportInsightHighlightEvery(
      highlight.routineTitle,
      batchimOf(highlight.routineTitle),
      highlight.completedCount,
    ),
    WeeklyReportHighlightKind.longestStreak => l10n.weeklyReportInsightHighlightStreak(highlight.streakDays),
  };
}
