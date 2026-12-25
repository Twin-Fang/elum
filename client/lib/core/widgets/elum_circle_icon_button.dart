import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'pro_badge.dart';

/// 상단 아이콘 버튼 한 벌: 지름 48 원 + 옅은 1px 테두리 (뒤로 · 설정 · 닫기 · 알림 · 더보기 · 머리 줄 바로 가기)
class ElumCircleIconButton extends StatelessWidget {
  const ElumCircleIconButton({
    super.key,
    required this.iconAsset,
    required this.semanticLabel,
    required this.onTap,
    this.iconSize = defaultIconSize,
    this.iconColor,
    this.backgroundColor,
    this.borderColor,
    this.touchSize = diameter,
    this.overlay,
    this.shouldShowProBadge = false,
  });

  final String iconAsset;

  /// 낭독 이름 (글자가 없는 버튼이라 필수)
  final String semanticLabel;

  /// null 이면 꺼진 버튼 (눌림 반응 없음)
  final VoidCallback? onTap;

  /// 그림 한 변 (여백이 그려진 그림은 크게)
  final double iconSize;

  /// 기본: 본문색 · 흰 원 · 옅은 테두리. 어두운 바탕 위 화면만 바꿈
  final Color? iconColor;
  final Color? backgroundColor;
  final Color? borderColor;

  /// 누름 상자 한 변. 이룸이 화면은 64 (이룸이 최소 터치)
  final double touchSize;

  /// 원 위에 겹치는 표시 (안 읽음 점). 원 기준 좌표
  final Widget? overlay;

  /// Free 라 들어가면 Pro 미리 보기인 입구 (`PlanAccess.shouldShowTeaserFor`)
  final bool shouldShowProBadge;

  static const diameter = 48.0;
  static const defaultIconSize = 22.0;

  /// 꺼진 버튼의 진하기
  static const _disabledOpacity = 0.4;

  /// PRO 배지 튀어나옴 (원 아래 가장자리에 걸침)
  static const _badgeHang = 9.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final overlay = this.overlay;
    final circle = Container(
      width: diameter.w,
      height: diameter.w,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor ?? colors.circleButtonBorder),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(
            iconAsset,
            width: iconSize.w,
            height: iconSize.w,
            excludeFromSemantics: true,
            colorFilter: ColorFilter.mode(iconColor ?? colors.textPrimary, BlendMode.srcIn),
          ),
          ?overlay,
        ],
      ),
    );
    return AppPressable(
      onTap: onTap,
      scaleDown: AppPressable.scaleIcon,
      semanticLabel: semanticLabel,
      // 정사각형이라 가로세로 모두 .w
      child: SizedBox.square(
        dimension: touchSize.w,
        child: Center(
          child: Opacity(
            opacity: onTap == null ? _disabledOpacity : 1,
            child: ProBadgeHang(isShown: shouldShowProBadge, hang: _badgeHang, child: circle),
          ),
        ),
      ),
    );
  }
}
