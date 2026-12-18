import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'elum_bottom_sheet.dart';
import 'elum_sheet_frame.dart';
import 'pro_badge.dart';
import 'settings_tile.dart';

/// 빠른 메뉴 한 줄 자료: 돌려줄 값, `fi-br` 아이콘, 글자, 되돌리기 어려운 동작 여부
@immutable
class ElumQuickMenuItem<T> {
  const ElumQuickMenuItem({
    required this.returnValue,
    required this.icon,
    required this.label,
    this.isDanger = false,
    this.description,
    this.shouldShowProBadge = false,
  });

  /// 글자 아래 회색 한 줄 (낯선 동작에만, 없으면 자리도 없음)
  final String? description;

  /// 글자 뒤 Pro 배지 (Free 라 누르면 Pro 안내로 가는 줄)
  final bool shouldShowProBadge;

  /// 이 줄을 고르면 시트가 돌려주는 값
  final T returnValue;

  /// `fi-br` 아이콘 SVG 경로
  final String icon;
  final String label;

  /// 되돌리기 어려운 동작은 붉게
  final bool isDanger;
}

/// 빠른 메뉴 시트: (제목) > 흰 묶음 판 안 줄 56. 고른 줄의 값을 돌려주고 닫으면 null
/// 이야기 ⋯ 메뉴 · 일과관리 메뉴 시트가 함께 씀
Future<T?> showElumQuickMenuSheet<T>(
  BuildContext context, {
  required List<ElumQuickMenuItem<T>> items,
  String? title,
}) => showElumSheet<T>(
  context: context,
  builder: (_) => ElumSheetFrame(
    title: title,
    child: ElumQuickMenuGroup<T>(items: items),
  ),
);

/// 흰 묶음 판(r20, 줄 사이 선 없음) 안 메뉴 줄들. 누르면 그 줄의 값으로 시트를 닫는다
class ElumQuickMenuGroup<T> extends StatelessWidget {
  const ElumQuickMenuGroup({super.key, required this.items});

  final List<ElumQuickMenuItem<T>> items;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.space.cardRadius.r),
      child: ColoredBox(
        color: context.colors.settingsGroupBg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final menuItem in items)
              _QuickMenuRow(
                icon: menuItem.icon,
                label: menuItem.label,
                isDanger: menuItem.isDanger,
                description: menuItem.description,
                shouldShowProBadge: menuItem.shouldShowProBadge,
                onTap: () => Navigator.of(context).pop(menuItem.returnValue),
              ),
          ],
        ),
      ),
    );
  }
}

/// 메뉴 한 줄 (설정 묶음 줄 결: 높이 56 · 왼쪽 20): 아이콘 20 + 글자(+ Pro 배지) (+ 회색 설명 한 줄)
class _QuickMenuRow extends StatelessWidget {
  const _QuickMenuRow({
    required this.icon,
    required this.label,
    required this.isDanger,
    required this.description,
    required this.shouldShowProBadge,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool isDanger;
  final String? description;
  final bool shouldShowProBadge;
  final VoidCallback onTap;

  /// 아이콘 한 변 · 아이콘 > 글자
  static const _iconSize = 20.0;
  static const _iconToLabel = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelColor = isDanger ? colors.settingsDestructive : colors.settingsCardLabel;
    final iconColor = isDanger ? colors.settingsDestructive : colors.settingsGroupLabel;
    return Semantics(
      button: true,
      child: AppPressable(
        onTap: onTap,
        scaleDown: AppPressable.scaleCard,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: SettingsTile.cardHeight.h),
          child: Padding(
            padding: EdgeInsets.only(
              left: SettingsTile.cardPadLeft.w,
              right: SettingsTile.cardPadRight.w,
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  icon,
                  width: _iconSize.w,
                  height: _iconSize.w,
                  excludeFromSemantics: true,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                ),
                SizedBox(width: _iconToLabel.w),
                Expanded(
                  child: Padding(
                    // 설명 줄이 있으면 두 줄이라 위아래 여백 (한 줄이면 줄 높이가 맡음)
                    padding: EdgeInsets.symmetric(vertical: description == null ? 0 : context.space.sm.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LabelWithProBadge(
                          label: Text(
                            label,
                            style: context.typo.settingsTileLabel.copyWith(color: labelColor),
                          ),
                          shouldShowProBadge: shouldShowProBadge,
                        ),
                        if (description case final description?)
                          Text(description, style: context.typo.creditCaption.copyWith(color: colors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
