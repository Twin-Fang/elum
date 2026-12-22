import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/text/keep_words.dart';
import '../../domain/weekly_report_story.dart';
import 'weekly_report_chart_card.dart';
import 'weekly_report_story_texts.dart';

/// 지난주와 비교 · 잘 된 요일 (있는 줄만, 둘 다 없으면 자리 없음)
class WeeklyReportHighlightsCard extends StatelessWidget {
  const WeeklyReportHighlightsCard({super.key, required this.story});

  final WeeklyReportStory story;

  /// 둘 다 없으면 판을 두지 않음
  static bool hasContent(BuildContext context, WeeklyReportStory story) =>
      story.comparisonLine(context) != null || story.bestDaysLine(context) != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final comparison = story.comparisonLine(context);
    final bestDays = story.bestDaysLine(context);
    return WeeklyReportChartCard(
      child: Column(
        children: [
          if (comparison != null) _Row(asset: AppAssets.featureIconStar, title: l10n.weeklyReportCompareTitle, line: comparison),
          if (comparison != null && bestDays != null) SizedBox(height: context.space.md.h),
          if (bestDays != null) _Row(asset: AppAssets.featureIconCalendar, title: l10n.weeklyReportBestDaysTitle, line: bestDays),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.asset, required this.title, required this.line});

  final String asset;
  final String title;
  final String line;

  static const _iconSize = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Row(
        children: [
          Image.asset(asset, width: _iconSize.w, height: _iconSize.w, excludeFromSemantics: true),
          SizedBox(width: context.space.sm.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: context.typo.creditCaption.copyWith(color: colors.textSecondary)),
                SizedBox(height: context.space.xs.h / 2),
                // 왼쪽 정렬 줄은 폭을 좁히지 않음 (큰 글씨에서 낱말이 갈라짐)
                Text(
                  shapeForWrap(line, context.appLocale),
                  semanticsLabel: line,
                  style: context.typo.creditHistoryRowTitle.copyWith(color: colors.textPrimary, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
