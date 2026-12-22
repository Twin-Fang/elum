import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/batchim.dart';
import '../../../../core/l10n/date_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_animated_fraction.dart';
import '../../../../core/widgets/app_count_up.dart';
import '../../application/guardian_child_identity.dart';
import '../../domain/weekly_report.dart';
import 'weekly_report_chart_card.dart';
import 'weekly_report_donut_painter.dart';
import 'weekly_report_insight_cards.dart';

/// 첫 화면 한 장: 누구의 한 주 > 이번 주 이야기 > 끝낸 수(크게) · 완료율 > 월~일 고리
///
/// 이야기 = 루미 정리 글 > 잘한 것 순으로 있는 것. 평가 색 없이 사실만
class WeeklyReportHeroCard extends ConsumerWidget {
  const WeeklyReportHeroCard({super.key, required this.report, this.today});

  final WeeklyReport report;

  /// 굵게 보일 오늘 (null 이면 기기 날짜)
  final DateTime? today;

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
    final summaryLines = report.summary?.lines ?? const <String>[];
    final highlight = report.insights?.highlight;
    // 문장 감이 없으면 생략 (아래 큰 숫자가 같은 말)
    final headline = summaryLines.isNotEmpty
        ? summaryLines.first
        : highlight != null
        ? weeklyReportHighlightLine(context, highlight)
        : null;
    final detail = summaryLines.skip(1).join(' ');
    final caption = typo.creditCaption.copyWith(color: colors.textSecondary);
    final todayDate = DateUtils.dateOnly(today ?? DateTime.now());

    return WeeklyReportChartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.weeklyReportShareTitle(elumiName, batchimOf(elumiName)), style: caption),
          if (headline != null) ...[
            SizedBox(height: _overlineGap.h),
            Text(
              keepWords(headline, locale: context.appLocale),
              semanticsLabel: headline,
              style: typo.cardTitle.copyWith(color: colors.textPrimary, height: 1.4),
            ),
          ],
          if (detail.isNotEmpty) ...[
            SizedBox(height: _bodyGap.h),
            Text(
              keepWords(detail, locale: context.appLocale),
              semanticsLabel: detail,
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
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 큰 글자·긴 번역에도 한 줄 유지
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.bottomLeft,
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
                  child: _DayRing(day: day, index: index, isToday: DateUtils.isSameDay(day.date, todayDate)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 하루 고리: 끝낸 비율만큼 참 (다 끝낸 날은 체크) > 요일 > `끝낸/보낸`
class _DayRing extends StatelessWidget {
  const _DayRing({required this.day, required this.index, required this.isToday});

  final WeeklyReportDay day;

  /// 요일 순번 (왼쪽부터 차례로 참)
  final int index;
  final bool isToday;

  static const _size = 34.0;
  static const _stroke = 4.0;
  static const _checkSize = 14.0;
  static const _ringToLabel = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final weekday = l10n.weekdayShortOf(day.date);
    final hasSent = day.sentCount > 0;
    final isAllDone = hasSent && day.completedCount >= day.sentCount;
    return Semantics(
      container: true,
      label: hasSent
          ? l10n.weeklyReportDayBarSemantics(weekday, day.sentCount, day.completedCount)
          : l10n.weeklyReportDayBarEmptySemantics(weekday),
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              width: _size.w,
              height: _size.w,
              child: AppAnimatedFraction(
                value: day.completionRatio.clamp(0.0, 1.0),
                delay: AppMotion.staggerDelayOf(index),
                builder: (context, fraction) => CustomPaint(
                  painter: WeeklyReportDonutPainter(
                    progress: fraction,
                    trackColor: colors.routineTileBg,
                    fillColor: colors.routineRingProgress,
                    strokeWidth: _stroke.w,
                  ),
                  child: isAllDone
                      ? Center(
                          child: SvgPicture.asset(
                            AppAssets.iconCheckMark,
                            width: _checkSize.w,
                            height: _checkSize.w,
                            colorFilter: ColorFilter.mode(colors.routineRingProgress, BlendMode.srcIn),
                          ),
                        )
                      : null,
                ),
              ),
            ),
            SizedBox(height: _ringToLabel.h),
            Text(
              weekday,
              maxLines: 1,
              // 굵기만 달리함 (글자 높이가 달라지면 오늘 칸만 어긋남)
              style: context.typo.creditCaption.copyWith(
                color: isToday ? colors.textPrimary : colors.textSecondary,
                fontWeight: isToday ? FontWeight.w800 : null,
              ),
            ),
            // 글자 배율이 커져도 칸 폭 안에 한 줄
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                hasSent ? l10n.weeklyReportDayCount(day.completedCount, day.sentCount) : l10n.weeklyReportDayNone,
                maxLines: 1,
                style: context.typo.creditCaption.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
