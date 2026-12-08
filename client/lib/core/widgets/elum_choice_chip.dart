import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'pro_badge.dart';

/// 알약 칩 한 개 (시안 1783:6645): 고르면 남색 판 · 흰 글자, 아니면 웜그레이 판
/// 이야기 분류 줄 · 올리기 분류 고르기 · 전문가 일과 분류 줄이 함께 쓴다
class ElumChoiceChip extends StatelessWidget {
  const ElumChoiceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isExpanded = false,
    this.labelStyle,
    this.shouldShowProBadge = false,
  });

  final String label;
  final bool isSelected;

  /// null 이면 잠긴다 (보내는 중)
  final VoidCallback? onTap;

  /// true 면 받은 폭을 채우고 글자를 가운데에 (격자 · 나란히 두 칸)
  final bool isExpanded;

  /// 글자. null 이면 목록 분류 칩 500/14
  final TextStyle? labelStyle;

  /// 글자 뒤 PRO 배지 (Free 에게 잠긴 값: 카드 저장 디자인 칩 등)
  final bool shouldShowProBadge;

  static const _paddingV = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelText = Text(
      label,
      textAlign: TextAlign.center,
      style: (labelStyle ?? context.typo.chipLabel).copyWith(
        color: isSelected ? colors.surface : colors.talkTitleText,
      ),
    );
    final text = LabelWithProBadge(label: labelText, shouldShowProBadge: shouldShowProBadge);
    return Semantics(
      selected: isSelected,
      button: true,
      enabled: onTap != null,
      child: AppPressable(
        onTap: onTap,
        hasTapHaptic: true,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          width: isExpanded ? double.infinity : null,
          constraints: BoxConstraints(minHeight: context.space.chipH.h),
          padding: EdgeInsets.symmetric(
            horizontal: context.space.chipPaddingH.w,
            vertical: _paddingV.h,
          ),
          decoration: BoxDecoration(
            color: isSelected ? colors.textPrimary : colors.editChipBg,
            borderRadius: BorderRadius.circular(context.space.pillRadius),
          ),
          child: Center(widthFactor: isExpanded ? null : 1, heightFactor: 1, child: text),
        ),
      ),
    );
  }
}
