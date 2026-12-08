import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import '../text/keep_words.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context_ext.dart';
import 'kept_text.dart';
import '../theme/app_spacing.dart';

/// 둘 중 하나 고르기 카드: 앞 낱말만 색을 달리한 제목 > 설명 한 줄, 고르면 테두리·바탕 강조 (#1535)
/// 쓰는 곳 2개: 역할 선택(보호자, 이룸이) · 온보딩 기기 고르기. 누름·고른 상태 낭독은 SelectableGroup 이 맡음
class ElumChoiceCard extends StatelessWidget {
  const ElumChoiceCard({
    super.key,
    required this.highlightedWord,
    required this.titleSuffix,
    required this.description,
    required this.highlightColor,
    required this.isSelected,
  });

  /// 제목 앞 색 다른 낱말 (`보호자`, `이 기기`)
  final String highlightedWord;

  /// 제목 나머지 (`가 사용해요`)
  final String titleSuffix;
  final String description;
  final Color highlightColor;
  final bool isSelected;

  /// Figma 344×96 (`732:5176`) 은 최소 높이: 큰 글자에서 카드가 늘어남
  static const _minimumHeight = 96.0;
  static const _horizontalPadding = AppSpacing.standardCardInset;
  static const _titleToDescription = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    // 큰 글자에서 낱말 중간에서 꺾이지 않게 (`사용해 / 요`)
    final titleParts = keepWordsParts([
      highlightedWord,
      titleSuffix,
    ], locale: context.appLocale);
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.standard,
      constraints: BoxConstraints(minHeight: _minimumHeight.h),
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPadding.w,
        vertical: space.md.h,
      ),
      decoration: BoxDecoration(
        color: isSelected ? colors.consentSelectedFill : colors.surface,
        borderRadius: BorderRadius.circular(space.cardRadius.r),
        border: Border.all(
          color: isSelected ? colors.consentSelectedBorder : colors.border,
          width: isSelected ? space.selectedBorderWidth : space.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: titleParts.first,
                  style: TextStyle(color: highlightColor),
                ),
                TextSpan(text: titleParts.last),
              ],
            ),
            style: context.typo.subtitle.copyWith(color: colors.chipLabel),
          ),
          SizedBox(height: _titleToDescription.h),
          KeptText(
            description,
            style: context.typo.body.copyWith(color: colors.chipLabel),
          ),
        ],
      ),
    );
  }
}
