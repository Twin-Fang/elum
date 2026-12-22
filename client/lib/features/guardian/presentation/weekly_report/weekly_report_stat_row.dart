import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_count_up.dart';
import '../../domain/weekly_report.dart';

/// 한 주 숫자 4개 (2×2 흰 판): 값 크게 + 이름. 끝낸 일과는 위 첫 카드에 있어 뺌
class WeeklyReportStatRow extends StatelessWidget {
  const WeeklyReportStatRow({super.key, required this.report});

  final WeeklyReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remainingCardCount = report.remainingSteps.fold<int>(0, (sum, step) => sum + step.remainingCount);
    final stats = [
      (iconAsset: AppAssets.starBadge, count: report.starsEarned, label: l10n.weeklyReportStars),
      (iconAsset: AppAssets.iconCalendar, count: report.longestCompletedDayStreak, label: l10n.weeklyReportStreak),
      (iconAsset: AppAssets.iconFlag, count: report.rewardReachedCount, label: l10n.weeklyReportRewards),
      (iconAsset: AppAssets.iconPlayingCards, count: remainingCardCount, label: l10n.weeklyReportStatRemaining),
    ];
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) SizedBox(height: context.space.cardGap.h),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < 2; column++) ...[
                  if (column > 0) SizedBox(width: context.space.cardGap.w),
                  Expanded(
                    child: _StatBox(
                      iconAsset: stats[row * 2 + column].iconAsset,
                      count: stats[row * 2 + column].count,
                      label: stats[row * 2 + column].label,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.iconAsset, required this.count, required this.label});

  final String iconAsset;
  final int count;
  final String label;

  static const _padding = 16.0;
  static const _iconSize = 18.0;
  static const _iconToCount = 6.0;
  static const _countToLabel = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.settingsGroupBg,
        borderRadius: BorderRadius.circular(context.space.cardRadius.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(_padding.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  iconAsset,
                  width: _iconSize.w,
                  height: _iconSize.w,
                  excludeFromSemantics: true,
                  colorFilter: ColorFilter.mode(colors.textSecondary, BlendMode.srcIn),
                ),
                SizedBox(width: _iconToCount.w),
                // 0 부터 세며 올라감
                AppCountUp(
                  from: 0,
                  to: count,
                  format: (value) => '$value',
                  style: context.typo.subtitle.copyWith(color: colors.textPrimary),
                ),
              ],
            ),
            SizedBox(height: _countToLabel.h),
            Text(label, style: context.typo.creditCaption.copyWith(color: colors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
