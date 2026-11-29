import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'elum_bottom_sheet.dart';
import 'elum_sheet_frame.dart';
import 'settings_tile.dart';

/// 빠른 메뉴 한 줄 자료: 돌려줄 값, `fi-br` 아이콘, 글자, 되돌리기 어려운 동작 여부
@immutable
class ElumQuickMenuItem<T> {
  const ElumQuickMenuItem({
    required this.returnValue,
    required this.icon,
    required this.label,
    this.isDanger = false,
  });

  /// 이 줄을 고르면 시트가 돌려주는 값
  final T returnValue;

  /// `fi-br` 아이콘 SVG 경로
  final String icon;
  final String label;

  /// 되돌리기 어려운 동작은 붉게
  final bool isDanger;
}

/// 빠른 메뉴 시트: (제목) > 흰 묶음 판 안 줄 56. 고른 줄의 값을 돌려주고 닫으면 null
/// 이야기 ⋯ 메뉴가 쓴다 (일과관리 `showQuickMenuSheet` 와 같은 결)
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
                onTap: () => Navigator.of(context).pop(menuItem.returnValue),
              ),
          ],
        ),
      ),
    );
  }
}

/// 메뉴 한 줄 (설정 묶음 줄 결: 높이 56 · 왼쪽 20): 아이콘 20 + 글자
class _QuickMenuRow extends StatelessWidget {
  const _QuickMenuRow({
    required this.icon,
    required this.label,
    required this.isDanger,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool isDanger;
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
                  child: Text(
                    label,
                    style: context.typo.settingsTileLabel.copyWith(color: labelColor),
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
