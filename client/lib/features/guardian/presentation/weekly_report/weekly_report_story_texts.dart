import 'package:flutter/widgets.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/batchim.dart';
import '../../../../core/l10n/date_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../domain/weekly_report_story.dart';
import 'weekly_report_insight_cards.dart';

/// 리포트 판단 > 문장·그림 (화면과 저장 한 장이 같은 말을 씀)
extension WeeklyReportStoryTexts on WeeklyReportStory {
  /// 첫 문장. 거의 못 한 주는 끝낸 것 하나, 그 밖에는 정리 글 > 잘한 것 > 끝낸 수
  String headlineOf(BuildContext context, String elumiName) {
    final l10n = context.l10n;
    if (mood == WeeklyReportMood.quiet) {
      final routine = mostCompletedRoutine;
      return routine == null
          ? l10n.weeklyReportStoryNone
          : l10n.weeklyReportStoryLowOne(routine.title, routine.completedCount);
    }
    final summaryLines = report.summary?.lines ?? const <String>[];
    if (summaryLines.isNotEmpty) return summaryLines.first;
    final highlight = report.insights?.highlight;
    if (highlight != null) return weeklyReportHighlightLine(context, highlight);
    return l10n.weeklyReportStoryCompleted(elumiName, batchimOf(elumiName), report.completedRoutineCount);
  }

  /// 첫 문장 아래 나머지 정리 글 (거의 못 한 주는 사실 문장 하나만)
  String get detail => mood == WeeklyReportMood.quiet ? '' : (report.summary?.lines ?? const <String>[]).skip(1).join(' ');

  /// 첫 카드 그림: 끝낸 것이 없는 주는 아래 안내 카드가 그림을 가짐
  String? get illustrationAsset {
    if (report.completedRoutineCount == 0) return null;
    return switch (mood) {
      WeeklyReportMood.great => AppAssets.celebrationElumiCompleted,
      WeeklyReportMood.steady || WeeklyReportMood.first => AppAssets.celebrationFirstRoutine,
      WeeklyReportMood.quiet => AppAssets.emptyStateReportWeek,
    };
  }

  /// `지난주와 비교` 문장 (지난주 기록이 없거나 줄었으면 null)
  String? comparisonLine(BuildContext context) {
    final l10n = context.l10n;
    final trend = comparison;
    if (trend == null) return null;
    final previous = trend.previousCompletedCount;
    final current = trend.currentCompletedCount;
    final line = current > previous ? l10n.weeklyReportCompareUp(previous, current) : l10n.weeklyReportCompareSame(current);
    final increased = report.insights?.increased;
    if (increased == null) return line;
    // 문장이 둘이라 줄을 나눔
    return '$line\n${l10n.weeklyReportCompareIncreased(increased.routineTitle, increased.currentCount - increased.previousCount)}';
  }

  /// `잘 된 요일` 문장 (끝낸 날이 없으면 null)
  String? bestDaysLine(BuildContext context) {
    final l10n = context.l10n;
    final done = allDoneDays;
    if (done.length >= weeklyReportBestDayCountFrom) return l10n.weeklyReportBestDaysCount(done.length);
    if (done.isNotEmpty) {
      return l10n.weeklyReportBestDaysList(done.map((day) => l10n.weekdayShortOf(day.date)).join(l10n.weeklyReportDaySeparator));
    }
    final best = mostCompletedDay;
    return best == null ? null : l10n.weeklyReportBestDayMost(l10n.weekdayShortOf(best.date), best.completedCount);
  }
}
