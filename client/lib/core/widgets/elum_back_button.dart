import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../l10n/l10n_context.dart';
import 'app_pressable.dart';

/// 뒤로가기 단추 하나: 40×40 누름 상자 + 가운데 24 화살표(fi-br-angle-left), 아이콘 눌림 반응
///
/// 자리(위치·겹침)는 부르는 쪽이 정한다. 진동은 부르는 쪽 [onTap] 이 맡는다 (이룸이 화면은 이룸이 진동 스위치를 따름).
class ElumBackButton extends StatelessWidget {
  const ElumBackButton({super.key, required this.onTap, this.color, this.touchSize = boxSize});

  /// null 이면 꺼진 단추 (눌림 반응 없음)
  final VoidCallback? onTap;

  /// 화살표 색. null 이면 SVG 원래 색 (밤하늘 위는 흰색)
  final Color? color;

  /// 누름 상자 한 변. 기본 [boxSize], 이룸이 화면 중 시안에 상자가 없는 곳은 64 (이룸이 최소 터치 64)
  final double touchSize;

  /// 누름 상자 한 변 · 화살표 한 변 (시안 뒤로가기 컴포넌트 976:4549)
  static const boxSize = 40.0;
  static const iconSize = 24.0;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return AppPressable(
      onTap: onTap,
      scaleDown: AppPressable.scaleIcon,
      // 앱 거의 모든 화면의 뒤로가기라 이름이 비면 전부 함께 빈다
      semanticLabel: context.l10n.commonBack,
      // 정사각형이라 가로세로 모두 .w
      child: SizedBox(
        width: touchSize.w,
        height: touchSize.w,
        child: Center(
          child: SvgPicture.asset(
            AppAssets.iconBack,
            width: iconSize.w,
            height: iconSize.w,
            excludeFromSemantics: true,
            colorFilter: color == null ? null : ColorFilter.mode(color, BlendMode.srcIn),
          ),
        ),
      ),
    );
  }
}
