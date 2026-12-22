import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/balanced_text.dart';
import '../../../../core/widgets/elum_secondary_button.dart';
import '../../../member/application/plan_access.dart';
import '../../domain/weekly_report_insights.dart';
import '../../domain/weekly_report_story.dart';
import 'weekly_report_chart_card.dart';
import 'weekly_report_open_card_edit.dart';
import 'weekly_report_story_texts.dart';

/// `다음 주에 해볼 것` 하나: 가장 자주 남은 카드 > 바로 나누기·고치기. 그 밖의 남은 카드는 아래 한 줄씩
class WeeklyReportNextCard extends ConsumerWidget {
  const WeeklyReportNextCard({super.key, required this.story, required this.stuck});

  final WeeklyReportStory story;
  final WeeklyReportStuck stuck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final space = context.space;
    final caption = context.typo.creditCaption.copyWith(color: colors.textSecondary);
    final canSplitCards = ref.watch(planAccessProvider).canSplitCards;
    final shouldSplit = canSplitCards && stuck.suggestion == WeeklyReportStuckSuggestion.shortenOrSplit;
    final libraryRoutineId = stuck.libraryRoutineId;
    return WeeklyReportChartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.weeklyReportNextTitle, style: caption),
          SizedBox(height: space.xs.h),
          BalancedText(
            story.nextSuggestionOf(context, stuck, canSplitCards: canSplitCards),
            style: context.typo.creditHistoryRowTitle.copyWith(color: colors.textPrimary, height: 1.4),
          ),
          SizedBox(height: space.xs.h),
          Text(
            shapeForWrap(l10n.weeklyReportNextReason(stuck.routineTitle, stuck.sentCount, stuck.remainedCount), context.appLocale),
            style: caption,
          ),
          for (final step in story.otherRemainingSteps)
            Text(
              shapeForWrap(l10n.weeklyReportNextAlsoRemaining(step.stepTitle, step.remainingCount), context.appLocale),
              style: caption,
            ),
          if (libraryRoutineId != null) ...[
            SizedBox(height: space.sm.h),
            // 카드 글과 같은 왼쪽 줄
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ElumSecondaryButton(
                label: shouldSplit ? l10n.weeklyReportNextSplitButton(stuck.stepTitle) : l10n.weeklyReportInsightStuckFix(stuck.stepTitle),
                isCompact: true,
                onTap: () => openWeeklyReportStuckCard(
                  context,
                  ref,
                  libraryRoutineId: libraryRoutineId,
                  stepTitle: stuck.stepTitle,
                  shouldSplit: shouldSplit,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
