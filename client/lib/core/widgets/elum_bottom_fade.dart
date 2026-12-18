import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';

/// 아래 버튼 띠 위 흐림 (화면 · 시트 공통): 본문이 바탕색으로 사라지며 버튼 뒤로 지나감
/// Stack 맨 아래에 붙이며 누름은 본문으로 통과. 버튼 띠 자체 바탕은 [gradientOf] 를 씀
class ElumBottomFade extends StatelessWidget {
  const ElumBottomFade({super.key, this.height = defaultHeight});

  /// 흐림 높이 (시안 16, `.h` 적용 전 값)
  static const defaultHeight = 16.0;

  final double height;

  /// 위 투명 > 아래 바탕색
  static LinearGradient gradientOf(BuildContext context) {
    final background = context.colors.background;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [background.withValues(alpha: 0), background],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: height.h,
      child: IgnorePointer(
        child: DecoratedBox(decoration: BoxDecoration(gradient: gradientOf(context))),
      ),
    );
  }
}
