import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/batchim.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/balanced_text.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_count_up.dart';
import '../../application/guardian_child_identity.dart';
import '../../domain/weekly_report.dart';
import 'weekly_report_chart_card.dart';
import '../../domain/weekly_report_story.dart';
import 'weekly_report_day_ring.dart';
import 'weekly_report_story_texts.dart';

/// 첫 화면 한 장: 그 주 분위기 그림 > 문장 > 끝낸 수(크게) · 완료율 > 월~일 고리
///
/// 그림·문장은 [WeeklyReportStory] 가 정함. 평가 색 없이 사실만
class WeeklyReportHeroCard extends ConsumerWidget {
  const WeeklyReportHeroCard({super.key, required this.report, this.today});

  final WeeklyReport report;

  /// 굵게 보일 오늘 (null 이면 기기 날짜)
  final DateTime? today;

  static const _illustrationSize = 132.0;
  static const _overlineGap = 8.0;
  static const _blockGap = 20.0;
  static const _bodyGap = 8.0;
  static const _numberGap = 6.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final typo = context.typo;
    final savedName = ref.watch(guardianChildIdentityProvider.select((identity) => identity.name));
    final elumiName = savedName.isEmpty ? l10n.commonElumiName : savedName;
    final story = WeeklyReportStory(report);
    final headline = story.headlineOf(context, elumiName);
    final detail = story.detail;
    final illustration = story.illustrationAsset;
    final caption = typo.creditCaption.copyWith(color: colors.textSecondary);
    final todayDate = DateUtils.dateOnly(today ?? DateTime.now());

    return WeeklyReportChartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (illustration != null) ...[
            Center(
              child: Image.asset(illustration, width: _illustrationSize.w, height: _illustrationSize.w, excludeFromSemantics: true),
            ),
          ] else
            Text(l10n.weeklyReportShareTitle(elumiName, batchimOf(elumiName)), style: caption, textAlign: TextAlign.center),
          SizedBox(height: _overlineGap.h),
          BalancedText(
            headline,
            textAlign: TextAlign.center,
            style: typo.cardTitle.copyWith(color: colors.textPrimary, height: 1.4),
          ),
          if (detail.isNotEmpty) ...[
            SizedBox(height: _bodyGap.h),
            BalancedText(
              detail,
              textAlign: TextAlign.center,
              style: typo.creditBody.copyWith(color: colors.textSecondary, height: 1.5),
            ),
          ],
          SizedBox(height: _blockGap.h),
          Semantics(
            container: true,
            label: l10n.weeklyReportDonutSemantics(
              report.completionPercent,
              report.sentRoutineCount,
              report.completedRoutineCount,
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 큰 글자·긴 번역에도 한 줄 유지
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          AppCountUp(
                            from: 0,
                            to: report.completedRoutineCount,
                            format: (value) => '$value',
                            style: typo.weeklyReportHeroNumber.copyWith(color: colors.textPrimary),
                          ),
                          SizedBox(width: _numberGap.w),
                          Text(
                            '/ ${report.sentRoutineCount}',
                            style: typo.subtitle.copyWith(color: colors.textSecondary),
                          ),
                          SizedBox(width: _numberGap.w * 2),
                          Text(l10n.weeklyReportStatCompleted, style: caption),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: context.space.sm.w),
                  Text(l10n.weeklyReportPercent(report.completionPercent), style: typo.subtitle.copyWith(color: colors.textSecondary)),
                ],
              ),
            ),
          ),
          SizedBox(height: _blockGap.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, day) in report.days.indexed)
                Expanded(
                  child: WeeklyReportDayRing(day: day, index: index, isToday: DateUtils.isSameDay(day.date, todayDate)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
