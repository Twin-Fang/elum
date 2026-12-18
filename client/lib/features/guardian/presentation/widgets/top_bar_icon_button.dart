import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';

/// 상단바 그림 버튼 한 벌: 누름 영역 40 가운데 그림 (뒤로 · 홈 24, `?` · 임시저장 20, #1457)
/// 자리 자체가 40 이라 가장자리까지 눌림. 줄 위치는 부르는 쪽이 [touchInset] 만큼 여백을 줄여 맞춤
class TopBarIconButton extends StatelessWidget {
  const TopBarIconButton({
    super.key,
    required this.iconAsset,
    required this.semanticLabel,
    required this.onTap,
    this.glyphSize = defaultGlyphSize,
    this.isTinted = true,
  });

  final String iconAsset;
  final String semanticLabel;
  final VoidCallback? onTap;

  /// 그림 한 변 (뒤로 · 홈은 24)
  final double glyphSize;

  /// 상단바 글자색으로 칠하는가 (뒤로 · 홈은 그림 원래 색)
  final bool isTinted;

  /// 시안 그림 자리 24 · `?` · 임시저장 그림 20 · 누름 영역 40
  static const slotSize = 24.0;
  static const defaultGlyphSize = 20.0;
  static const touchSize = 40.0;

  /// 시안 자리 24 바깥으로 늘어난 누름 영역 한쪽 폭 (40 - 24) / 2
  static const touchInset = (touchSize - slotSize) / 2;

  @override
  Widget build(BuildContext context) => AppPressable(
    onTap: onTap,
    scaleDown: AppPressable.scaleIcon,
    semanticLabel: semanticLabel,
    child: SizedBox.square(
      dimension: touchSize.w,
      child: Center(
        child: SvgPicture.asset(
          iconAsset,
          width: glyphSize.w,
          height: glyphSize.w,
          excludeFromSemantics: true,
          colorFilter: isTinted ? ColorFilter.mode(context.colors.topBarActionText, BlendMode.srcIn) : null,
        ),
      ),
    ),
  );
}
