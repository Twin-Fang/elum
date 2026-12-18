import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'settings_tile.dart';
import '../theme/app_motion.dart';

/// 설정 목록의 켜고 끄는 한 줄.
///
/// 줄 높이·안쪽 여백·글자는 [SettingsTile] 과 같고 토글은 시안 알림 설정(1732:8563) 모양이다.
/// 줄 어디를 눌러도 바뀐다 (스위치만 눌러야 하면 작다).
class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.isInCard = true,
    this.leadingIllustrationAsset,
    this.hasTapHaptic = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// 흰 묶음 카드 안의 줄이다 (Figma `1532:7501`). 줄 높이·여백·글자는 [SettingsTile] 의 같은 모양을 따르고 토글은 시안 모양을 쓴다.
  final bool isInCard;

  /// 이름 왼쪽 작은 3D 그림 ([SettingsTile.leadingIllustrationAsset] 과 같은 자리). null 이면 없음
  final String? leadingIllustrationAsset;

  /// 누를 때 가벼운 선택 진동. 이룸이 화면은 끔 (이룸이 진동 스위치를 따르는 화면)
  final bool hasTapHaptic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      toggled: value,
      label: label,
      onTap: () => onChanged(!value),
      child: ExcludeSemantics(
        child: AppPressable(
          onTap: () => onChanged(!value),
          scaleDown: AppPressable.scaleCard,
          hasTapHaptic: hasTapHaptic,
          // 시안 높이는 최소값이다 — 글자가 커지면 줄이 늘어난다.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (isInCard ? SettingsTile.cardHeight : SettingsTile.height).h,
            ),
            child: Padding(
              padding: isInCard
                  ? EdgeInsets.only(
                      left: SettingsTile.cardPadLeft.w,
                      right: SettingsTile.cardPadRight.w,
                    )
                  : EdgeInsets.symmetric(horizontal: SettingsTile.padH.w),
              child: Row(
                children: [
                  if (leadingIllustrationAsset != null) ...[
                    SettingsLeadingIllustration(asset: leadingIllustrationAsset),
                    SizedBox(width: SettingsTile.leadingIllustrationGap.w),
                  ],
                  Expanded(
                    // 줄이 늘어날 때 위아래가 붙지 않게 글에만 여백을 둔다.
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Text(
                        label,
                        style: context.typo.settingsTileLabel.copyWith(
                          color: isInCard ? colors.settingsCardLabel : colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  // 눌림은 줄 전체가 받는다 — 스위치는 상태만 그린다
                  IgnorePointer(child: SettingsToggle(isOn: value)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 설정 묶음 카드의 켜고 끄는 토글 (Figma `1532:7619`: 56×28 알약, 안쪽 여백 4, 흰 동그라미 20)
///
/// 누름은 줄 전체가 받으므로 이 위젯은 상태만 그린다.
class SettingsToggle extends StatelessWidget {
  const SettingsToggle({super.key, required this.isOn});

  final bool isOn;

  static const width = 56.0;
  static const height = 28.0;
  static const _inset = 4.0;
  static const _thumb = 20.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: AppMotion.instant,
      width: width.w,
      height: height.h,
      padding: EdgeInsets.all(_inset.w),
      decoration: BoxDecoration(
        color: isOn ? colors.settingsToggleOn : colors.settingsToggleOff,
        borderRadius: BorderRadius.circular((height / 2).r),
      ),
      child: AnimatedAlign(
        duration: AppMotion.instant,
        alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: _thumb.w,
          height: _thumb.w,
          decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
