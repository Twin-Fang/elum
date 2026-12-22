import 'package:flutter/material.dart';
import '../../../../core/widgets/balanced_text.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/theme_context_ext.dart';

/// 돌아보기 카드 한 장의 판: 강조색 원 아이콘 + 제목 줄 > 문장 > (작은 글) > (아래 내용)
class WeeklyReportInsightPlate extends StatelessWidget {
  const WeeklyReportInsightPlate({
    super.key,
    required this.fill,
    required this.accent,
    required this.iconAsset,
    required this.title,
    required this.line,
    this.hint,
    this.child,
  });

  final Color fill;
  final Color accent;
  final String iconAsset;
  final String title;
  final String line;

  /// 문장 아래 작은 글
  final String? hint;

  /// 작은 글 아래 내용 (버튼 · 막대)
  final Widget? child;

  static const _padding = 20.0;
  static const _iconCircleSize = 28.0;
  static const _iconSize = 16.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final hint = this.hint;
    final child = this.child;
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(space.cardRadius.r)),
      child: Padding(
        padding: EdgeInsets.all(_padding.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                  child: SizedBox(
                    width: _iconCircleSize.w,
                    height: _iconCircleSize.w,
                    child: Center(
                      child: SvgPicture.asset(
                        iconAsset,
                        width: _iconSize.w,
                        height: _iconSize.w,
                        excludeFromSemantics: true,
                        colorFilter: ColorFilter.mode(colors.surface, BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: space.xs.w),
                Expanded(
                  child: Text(title, style: context.typo.settingsGroupLabel.copyWith(color: accent)),
                ),
              ],
            ),
            SizedBox(height: space.sm.h),
            BalancedText(line, style: context.typo.creditHistoryRowTitle.copyWith(color: colors.textPrimary, height: 1.4)),
            if (hint != null) ...[
              SizedBox(height: space.xs.h),
              BalancedText(hint, style: context.typo.creditBody.copyWith(color: colors.textSecondary)),
            ],
            if (child != null) ...[SizedBox(height: space.sm.h), child],
          ],
        ),
      ),
    );
  }
}
