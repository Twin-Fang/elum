import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_animated_fraction.dart';
import '../../../../core/widgets/app_reveal.dart';
import '../../../../core/widgets/elum_section_label.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../domain/weekly_report.dart';
import '../../domain/weekly_report_trend.dart';
import '../../domain/weekly_report_story.dart';
import 'weekly_report_hero_card.dart';
import 'weekly_report_highlights_card.dart';
import 'weekly_report_next_card.dart';
import 'weekly_report_insight_cards.dart';
import 'weekly_report_stat_row.dart';
import 'weekly_report_trend_card.dart';
import 'weekly_report_trend_section.dart';

/// 주간 리포트 본문: 첫 카드 > 지난주 비교·잘 된 요일 > 다음 주에 해볼 것 > `한 주 기록`: 숫자 > 주별 추이 > 일과별 기록
///
/// 사실(횟수)만 보여 준다 — 평가 문구·색으로 잘하고 못함을 가르지 않는다.
/// 끝낸 일과가 0개인 주는 돌아보기 · 숫자 대신 [noCompletionCard] (있을 때, #1302)
class WeeklyReportSections extends StatelessWidget {
  const WeeklyReportSections({super.key, required this.report, this.sampleTrendPoints, this.noCompletionCard});

  final WeeklyReport report;

  /// 끝낸 일과 0개인 주에 숫자 칸 자리를 대신할 빈 카드. null 이면 숫자 칸 그대로
  final Widget? noCompletionCard;

  /// 견본 화면용 주별 추이 점. null 이면 지난 리포트 목록으로 그린다
  final List<WeeklyReportTrendPoint>? sampleTrendPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cardGap = context.space.cardGap.h;
    final sectionGap = context.space.sectionGap.h;
    final insights = report.insights;
    final stuck = insights?.stuck;
    final story = WeeklyReportStory(report);
    final sampleTrendPoints = this.sampleTrendPoints;
    final noCompletionCard = report.completedRoutineCount == 0 ? this.noCompletionCard : null;
    // 묶음이 위에서부터 차례로 떠오름 (빈 간격은 순번에서 빠짐)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: revealInOrder([
        WeeklyReportHeroCard(report: report),
        if (noCompletionCard != null) ...[
          SizedBox(height: cardGap),
          noCompletionCard,
        ] else if (WeeklyReportHighlightsCard.hasContent(context, story)) ...[
          SizedBox(height: cardGap),
          WeeklyReportHighlightsCard(story: story),
        ],
        if (stuck != null) ...[
          SizedBox(height: cardGap),
          WeeklyReportNextCard(story: story, stuck: stuck),
        ],
        if (noCompletionCard == null) ...[
          if (insights != null && WeeklyReportInsightCards.hasContent(insights)) ...[
            SizedBox(height: cardGap),
            WeeklyReportInsightCards(insights: insights),
          ],
          SizedBox(height: sectionGap),
          ElumSectionLabel(text: l10n.weeklyReportRecordSection),
          WeeklyReportStatRow(report: report),
        ],
        // 지난주보다 줄었으면 추이 그래프를 두지 않음 (감소를 숫자로 내밀지 않음)
        if (!story.isDecreased)
          if (sampleTrendPoints != null) ...[
            SizedBox(height: cardGap),
            WeeklyReportTrendCard(points: sampleTrendPoints, highlightedWeekStart: report.weekStart),
          ] else
            WeeklyReportTrendSection(report: report),
        if (report.routines.isNotEmpty) ...[
          SizedBox(height: sectionGap),
          SettingsGroup(
            header: l10n.weeklyReportRoutinesSection,
            children: [for (final routine in report.routines) _RoutineRecordRow(routine: routine)],
          ),
        ],
        // 남은 카드는 `다음 주에 해볼 것` 이 있으면 거기 합침
        if (stuck == null && report.remainingSteps.isNotEmpty) ...[
          SizedBox(height: sectionGap),
          SettingsGroup(
            header: l10n.weeklyReportRemainingSection,
            children: [for (final step in report.remainingSteps) _RemainingCardRow(step: step)],
          ),
        ],
      ]),
    );
  }
}

/// 일과 한 줄: 이름 · `5번 중 4번` + 아래 진행 막대 (전부 끝냄 민트 · 일부 연한 민트 · 0 회색 받침만)
class _RoutineRecordRow extends StatelessWidget {
  const _RoutineRecordRow({required this.routine});

  final WeeklyReportRoutine routine;

  static const _barHeight = 8.0;
  static const _barRadius = 4.0;
  static const _titleToBar = 8.0;
  static const _padLeft = AppSpacing.standardCardInset;
  static const _padRight = 16.0;
  static const _padVertical = 12.0;
  static const _titleToValue = 12.0;

  /// 일부 끝낸 막대 민트 투명도
  static const _partialAlpha = 0.55;

  Color _barColorOf(AppColors colors, double ratio) =>
      ratio >= 1 ? colors.routineRingProgress : colors.routineRingProgress.withValues(alpha: _partialAlpha);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ratio = routine.sentCount == 0 ? 0.0 : (routine.completedCount / routine.sentCount).clamp(0.0, 1.0);
    return Padding(
      padding: EdgeInsets.fromLTRB(_padLeft.w, _padVertical.h, _padRight.w, _padVertical.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  routine.title,
                  style: context.typo.settingsTileLabel.copyWith(color: colors.settingsCardLabel),
                ),
              ),
              SizedBox(width: _titleToValue.w),
              Text(
                context.l10n.weeklyReportRoutineRatio(routine.sentCount, routine.completedCount),
                style: context.typo.creditBody.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
          SizedBox(height: _titleToBar.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(_barRadius.r),
            child: SizedBox(
              height: _barHeight.h,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: colors.routineTileBg)),
                  // 왼쪽에서 차오름
                  AppAnimatedFraction(
                    value: ratio,
                    builder: (context, fraction) => FractionallySizedBox(
                      widthFactor: fraction,
                      heightFactor: 1,
                      child: ColoredBox(color: _barColorOf(colors, ratio)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 남은 카드 한 줄: 카드 이름 · `3번`
class _RemainingCardRow extends StatelessWidget {
  const _RemainingCardRow({required this.step});

  final WeeklyReportRemainingStep step;

  static const _padLeft = AppSpacing.standardCardInset;
  static const _padRight = 16.0;
  static const _padVertical = 12.0;
  static const _titleToValue = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(_padLeft.w, _padVertical.h, _padRight.w, _padVertical.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              step.stepTitle,
              style: context.typo.settingsTileLabel.copyWith(color: colors.settingsCardLabel),
            ),
          ),
          SizedBox(width: _titleToValue.w),
          Text(
            context.l10n.weeklyReportTimes(step.remainingCount),
            style: context.typo.creditBody.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
