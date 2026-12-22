import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/balanced_text.dart';
import '../../domain/weekly_report.dart';
import 'weekly_report_routine_bar.dart';

/// 저장 한 장의 채운 판: 화면 카드와 같은 모서리, 인쇄에도 보이는 바탕색
class WeeklyReportSharePanel extends StatelessWidget {
  const WeeklyReportSharePanel({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.routineTileBg,
        borderRadius: BorderRadius.circular(AppSpacing.standardCardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.standardCardInset),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    );
  }
}

/// 이름(작은 회색) 아래에 문장 (긴 번역에도 옆 칸이 좁아지지 않음)
class WeeklyReportShareLabeledLine extends StatelessWidget {
  const WeeklyReportShareLabeledLine({super.key, required this.title, required this.line});

  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.typo.printFooter.copyWith(color: colors.textSecondary)),
        BalancedText(line, style: context.typo.printCardDescription.copyWith(color: colors.textPrimary)),
      ],
    );
  }
}

class WeeklyReportShareSectionLabel extends StatelessWidget {
  const WeeklyReportShareSectionLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: context.typo.printCardTitle.copyWith(color: context.colors.textPrimary));
}

/// 일과 한 줄: 이름 · `5번 중 4번` + 화면과 같은 막대 (이름이 길면 한 줄에서 자름)
class WeeklyReportShareRoutineRow extends StatelessWidget {
  const WeeklyReportShareRoutineRow({super.key, required this.routine});

  final WeeklyReportRoutine routine;

  static const _rowGap = 8.0;
  static const _titleToBar = 4.0;
  static const _barHeight = 8.0;
  static const _titleToValue = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ratio = routine.sentCount == 0 ? 0.0 : (routine.completedCount / routine.sentCount).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(top: _rowGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  routine.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typo.printCardDescription.copyWith(color: colors.textPrimary),
                ),
              ),
              const SizedBox(width: _titleToValue),
              Text(
                context.l10n.weeklyReportRoutineRatio(routine.sentCount, routine.completedCount),
                style: context.typo.printFooter.copyWith(color: colors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: _titleToBar),
          WeeklyReportRoutineBar(ratio: ratio, height: _barHeight, isAnimated: false),
        ],
      ),
    );
  }
}

/// 숫자 한 칸: 값 위 · 이름 아래, 채운 판
class WeeklyReportShareStat extends StatelessWidget {
  const WeeklyReportShareStat({super.key, required this.label, required this.valueText});

  final String label;
  final String valueText;

  static const _padding = 12.0;
  static const _valueToLabel = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.routineTileBg,
          borderRadius: BorderRadius.circular(AppSpacing.standardCardRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(valueText, style: context.typo.printCardTitle.copyWith(color: colors.textPrimary)),
              const SizedBox(height: _valueToLabel),
              Text(shapeForWrap(label, context.appLocale), style: context.typo.printFooter.copyWith(color: colors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
