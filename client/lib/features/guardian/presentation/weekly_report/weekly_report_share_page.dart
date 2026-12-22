import 'package:flutter/material.dart';

import '../../../../core/l10n/batchim.dart';
import '../../../../core/l10n/date_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/balanced_text.dart';
import '../../domain/weekly_report.dart';
import '../../domain/weekly_report_story.dart';
import '../card_export/print_page.dart';
import 'weekly_report_day_ring.dart';
import 'weekly_report_share_blocks.dart';
import 'weekly_report_story_texts.dart';

/// 선생님·치료사에게 보내는 한 장 (A4 595×842 포인트): 첫 문장(주인공) · 루미 · 끝낸 수 > 비교·잘 된 요일 >
/// 요일 고리 > 일과별 막대 > 다음 주에 해볼 것 > 별·보상·연속 > 출처. 문장·판단은 화면과 같은 원본([WeeklyReportStory])
///
/// 화면 미리 보기 = 굽는 파일 그대로. Pro 는 아래 띠 없음 · 원문·보상 문구 없음.
class WeeklyReportSharePage extends StatelessWidget {
  const WeeklyReportSharePage({
    super.key,
    required this.report,
    required this.elumiName,
    required this.hasWatermark,
    this.canSplitCards = false,
  });

  final WeeklyReport report;
  final String elumiName;

  /// Free: 아래 띠에 이룸 로고 + 소개 글 (인쇄물과 같은 띠)
  final bool hasWatermark;

  /// 화면과 같은 제안 문장을 쓰기 위한 값 (나누기 가능 여부)
  final bool canSplitCards;

  /// 한 장에 넣는 일과 줄 수 (넘치면 마친 횟수 많은 순 앞부분만)
  static const maxRoutineRows = 5;

  // A4 포인트 단위 배치 (기기 크기와 무관)
  static const _pageMargin = 40.0;
  static const _blockGap = 16.0;
  static const _lineGap = 8.0;
  static const _columnGap = 16.0;
  static const _heroColumnWidth = 140.0;
  static const _illustrationSize = 104.0;
  static const _statGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final typo = context.typo;
    final primary = colors.textPrimary;
    final muted = colors.textSecondary;
    final routines = report.routines.take(maxRoutineRows).toList();
    final story = WeeklyReportStory(report);
    final illustration = story.illustrationAsset;
    final comparison = story.comparisonLine(context);
    final bestDays = story.bestDaysLine(context);
    final stuck = report.insights?.stuck;
    final detail = story.detail;
    return PrintPage(
      size: PrintPageSize.a4,
      hasWatermark: hasWatermark,
      margin: _pageMargin,
      // 내용이 한 장보다 길면(긴 번역·많은 일과) 통째로 줄이고, 짧으면 묶음 사이를 벌림
      child: LayoutBuilder(
        builder: (context, page) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: page.maxWidth, maxWidth: page.maxWidth, minHeight: page.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.weeklyReportShareTitle(elumiName, batchimOf(elumiName)),
                            style: typo.printCardTitle.copyWith(color: primary),
                          ),
                          // 종이는 나중에 다시 보므로 연도까지
                          Text(
                            '${l10n.yearMonthDay(report.weekStart)} ~ ${l10n.yearMonthDay(report.weekEnd)}',
                            style: typo.printFooter.copyWith(color: muted),
                          ),
                          const SizedBox(height: _blockGap),
                          BalancedText(
                            story.headlineOf(context, elumiName),
                            maxLines: 5,
                            style: typo.printPageTitle.copyWith(color: primary),
                          ),
                          if (detail.isNotEmpty) ...[
                            const SizedBox(height: _lineGap),
                            BalancedText(detail, maxLines: 4, style: typo.printCardDescription.copyWith(color: muted)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: _columnGap),
                    SizedBox(
                      width: _heroColumnWidth,
                      child: Column(
                        children: [
                          if (illustration != null)
                            Image.asset(illustration, width: _illustrationSize, height: _illustrationSize, excludeFromSemantics: true),
                          Text(
                            '${report.completedRoutineCount} / ${report.sentRoutineCount}',
                            style: typo.printPageTitle.copyWith(color: primary),
                          ),
                          Text(
                            '${l10n.weeklyReportStatCompleted} ${l10n.weeklyReportPercent(report.completionPercent)}',
                            textAlign: TextAlign.center,
                            style: typo.printFooter.copyWith(color: muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (comparison != null || bestDays != null)
                  _group([
                    WeeklyReportSharePanel(
                      children: [
                        if (comparison != null)
                          WeeklyReportShareLabeledLine(title: l10n.weeklyReportCompareTitle, line: comparison),
                        if (comparison != null && bestDays != null) const SizedBox(height: _lineGap),
                        if (bestDays != null)
                          WeeklyReportShareLabeledLine(title: l10n.weeklyReportBestDaysTitle, line: bestDays),
                      ],
                    ),
                  ]),
                // 월 ~ 일: 화면과 같은 고리
                _group([
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, day) in report.days.indexed)
                        Expanded(
                          child: WeeklyReportDayRing(day: day, index: index, isToday: false, isPrint: true),
                        ),
                    ],
                  ),
                ]),
                if (routines.isNotEmpty)
                  _group([
                    WeeklyReportShareSectionLabel(text: l10n.weeklyReportRoutinesSection),
                    for (final routine in routines) WeeklyReportShareRoutineRow(routine: routine),
                  ]),
                if (stuck != null)
                  _group([
                    WeeklyReportSharePanel(
                      children: [
                        Text(l10n.weeklyReportNextTitle, style: typo.printFooter.copyWith(color: muted)),
                        BalancedText(
                          story.nextSuggestionOf(context, stuck, canSplitCards: canSplitCards),
                          style: typo.printCardTitle.copyWith(color: primary),
                        ),
                        const SizedBox(height: _lineGap),
                        for (final line in [
                          l10n.weeklyReportNextReason(stuck.routineTitle, stuck.sentCount, stuck.remainedCount),
                          for (final step in story.otherRemainingSteps)
                            l10n.weeklyReportNextAlsoRemaining(step.stepTitle, step.remainingCount),
                        ])
                          Text(shapeForWrap(line, context.appLocale), style: typo.printFooter.copyWith(color: muted)),
                      ],
                    ),
                  ])
                else if (report.remainingSteps.isNotEmpty)
                  _group([
                    WeeklyReportShareSectionLabel(text: l10n.weeklyReportRemainingSection),
                    for (final step in report.remainingSteps)
                      Text(
                        '${l10n.weeklyReportRemainingLabel(step.routineTitle, step.stepTitle)} · ${l10n.weeklyReportTimes(step.remainingCount)}',
                        style: typo.printCardDescription.copyWith(color: primary),
                      ),
                  ]),
                // 별 · 보상까지 간 일과 · 연속으로 마친 날 (완료율은 맨 위에 있음)
                _group([
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        WeeklyReportShareStat(
                          label: l10n.weeklyReportStars,
                          valueText: l10n.weeklyReportStarsValue(report.starsEarned),
                        ),
                        const SizedBox(width: _statGap),
                        WeeklyReportShareStat(
                          label: l10n.weeklyReportRewards,
                          valueText: l10n.weeklyReportCount(report.rewardReachedCount),
                        ),
                        const SizedBox(width: _statGap),
                        WeeklyReportShareStat(
                          label: l10n.weeklyReportStreak,
                          valueText: l10n.weeklyReportDays(report.longestCompletedDayStreak),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.standardCardInset),
                  Text(l10n.weeklyReportShareNote, style: typo.printFooter.copyWith(color: muted)),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 한 묶음: 위에 최소 간격
  Widget _group(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: _blockGap),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}
