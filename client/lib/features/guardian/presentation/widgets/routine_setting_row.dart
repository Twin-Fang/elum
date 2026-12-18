import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/pro_badge.dart';
import '../../../../core/widgets/settings_tile.dart';

/// 일과 상세 설정 줄 한 벌 (보상 · 반복 공통): 연한 그림 칸 40 + 판(최소 68) 안 이름 · 값 + `>`
///
/// 값이 없으면 이름 한 줄(`보상 정하기`), 있으면 작은 이름 위 굵은 값. [onTap] 이 없으면 `>` 없이 보기만
class RoutineSettingRow extends StatelessWidget {
  const RoutineSettingRow({
    super.key,
    required this.iconAsset,
    required this.label,
    required this.semanticLabel,
    this.valueLabel,
    this.valueLanguageWrapper,
    this.onTap,
    this.shouldShowProBadge = false,
  });

  /// 3D 그림 (AppAssets.featureIcon*)
  final String iconAsset;

  /// 값이 없을 때는 할 일(`보상 정하기`), 있을 때는 이름(`보상`)
  final String label;
  final String semanticLabel;

  /// 정해 둔 값 글 (`유튜브 10분`, `월, 수, 금 오전 8:00`). null 이면 이름 한 줄
  final String? valueLabel;

  /// 값 글이 일과 언어면 그 언어로 감쌀 때 (보상 글)
  final Widget Function(Widget valueText)? valueLanguageWrapper;
  final VoidCallback? onTap;

  /// 이름 뒤 Pro 배지 (Free 라 누르면 Pro 안내)
  final bool shouldShowProBadge;

  /// 줄 최소 높이 (단계 줄과 같은 68, 큰 글자면 늘어남) · 그림 칸 폭 · 그림 한 변 · 칸 > 판
  static const minRowHeight = 68.0;
  static const _iconBoxWidth = 40.0;
  static const _iconSize = 28.0;
  static const _iconToCard = 4.0;
  static const _cardPaddingH = 18.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;
    final space = context.space;
    final valueLabel = this.valueLabel;
    final onTap = this.onTap;
    final isTappable = onTap != null;
    final labelText = Text(
      label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: valueLabel == null
          ? typo.sheetStepTitle.copyWith(color: colors.textPrimary)
          : typo.sheetStepBody.copyWith(color: colors.textSecondary),
    );
    final valueText = valueLabel == null
        ? null
        : Text(
            valueLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: typo.sheetStepTitle.copyWith(color: colors.textPrimary),
          );
    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 그림 칸: 두 줄 모두 같은 연한 칸 + 3D 그림
          Container(
            width: _iconBoxWidth.w,
            constraints: BoxConstraints(minHeight: minRowHeight.h),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.editChipBg,
              borderRadius: BorderRadius.circular(space.cardRadius.r),
            ),
            child: Image.asset(iconAsset, width: _iconSize.w, height: _iconSize.w, excludeFromSemantics: true),
          ),
          SizedBox(width: _iconToCard.w),
          // 판: 이름 (+ 값) + `>`
          Expanded(
            child: Container(
              constraints: BoxConstraints(minHeight: minRowHeight.h),
              padding: EdgeInsets.symmetric(horizontal: _cardPaddingH.w, vertical: space.xs.h),
              decoration: BoxDecoration(
                color: colors.editChipBg,
                borderRadius: BorderRadius.circular(space.cardRadius.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelWithProBadge(label: labelText, shouldShowProBadge: shouldShowProBadge),
                        if (valueText != null) valueLanguageWrapper?.call(valueText) ?? valueText,
                      ],
                    ),
                  ),
                  if (isTappable) const SettingsCardChevron(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    // 보기만 하는 줄은 글자 그대로 읽힘 (누르면 한다는 이름을 붙이지 않음)
    if (onTap == null) return row;
    return AppPressable(onTap: onTap, semanticLabel: semanticLabel, child: row);
  }
}
