import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../haptics/tap_haptics.dart';
import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'min_tap_target.dart';

/// 닫기 x 공통 부품: 보이는 x 12 · 누르는 자리 44 · 눌림 햅틱. 홈 안내 카드 · 링크 줄이 함께 씀
/// 놓을 자리(오른쪽 위 모서리 등)는 부르는 쪽이 정함
class ElumCloseButton extends StatelessWidget {
  const ElumCloseButton({super.key, required this.onTap, required this.semanticLabel});

  final VoidCallback onTap;

  /// 낭독 글 (그림만 있는 버튼이라 필수)
  final String semanticLabel;

  /// icon_close.svg 는 40 칸 안에 x 가 20 만 그려져 있음: 칸 24 = 보이는 x 12
  static const _iconBoxSize = 24.0;

  @override
  Widget build(BuildContext context) {
    return AppPressable(
      onTap: withTapHaptic(onTap),
      scaleDown: AppPressable.scaleIcon,
      semanticLabel: semanticLabel,
      child: SizedBox.square(
        dimension: MinTapTarget.minimumSize.w,
        child: Center(
          child: SvgPicture.asset(
            AppAssets.iconClose,
            width: _iconBoxSize.w,
            height: _iconBoxSize.w,
            excludeFromSemantics: true,
            colorFilter: ColorFilter.mode(context.colors.closeIcon, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
