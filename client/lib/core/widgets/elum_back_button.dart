import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../l10n/l10n_context.dart';
import 'elum_circle_icon_button.dart';

/// 뒤로가기 단추 하나: 상단 원형 버튼([ElumCircleIconButton]) + 화살표
///
/// 자리(위치·겹침)는 부르는 쪽이 정한다. 진동은 부르는 쪽 [onTap] 이 맡는다 (이룸이 화면은 이룸이 진동 스위치를 따름).
class ElumBackButton extends StatelessWidget {
  const ElumBackButton({super.key, required this.onTap, this.color, this.touchSize = boxSize});

  /// null 이면 꺼진 단추 (눌림 반응 없음)
  final VoidCallback? onTap;

  /// 어두운 바탕 위 화살표 색 (밤하늘 위는 흰색). null 이면 기본 원형 버튼
  final Color? color;

  /// 누름 상자 한 변. 기본 [boxSize], 이룸이 화면 중 일부는 64 (이룸이 최소 터치)
  final double touchSize;

  static const boxSize = ElumCircleIconButton.diameter;

  /// 화살표 한 변
  static const iconSize = 24.0;

  /// 어두운 바탕 위 테두리 옅기
  static const _onDarkBorderOpacity = 0.35;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return ElumCircleIconButton(
      iconAsset: AppAssets.iconBack,
      // 앱 거의 모든 화면의 뒤로가기라 이름이 비면 전부 함께 빈다
      semanticLabel: context.l10n.commonBack,
      onTap: onTap,
      iconSize: iconSize,
      iconColor: color,
      backgroundColor: color == null ? null : Colors.transparent,
      borderColor: color?.withValues(alpha: _onDarkBorderOpacity),
      touchSize: touchSize,
    );
  }
}
