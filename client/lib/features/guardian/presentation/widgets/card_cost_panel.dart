import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/theme/app_spacing.dart';

/// 카드 시트 비용 · 안내 판: 연한 민트 바탕 · 모서리 16 · 가운데 한 줄 (다시 그리기 · 카드 추가하기 공통)
/// 비용 한 줄이 버튼 위에 홀로 떠 있지 않게 판에 담음 (#1549)
class CardCostPanel extends StatelessWidget {
  const CardCostPanel({super.key, required this.child});

  final Widget child;

  static const _paddingH = 14.0;
  static const _paddingV = 12.0;
  static const _radius = AppSpacing.standardInnerRadius;

  @override
  Widget build(BuildContext context) => Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: _paddingH.w, vertical: _paddingV.h),
        decoration: BoxDecoration(
          color: context.colors.infoHighlightMintFill,
          borderRadius: BorderRadius.circular(_radius.r),
        ),
        child: child,
      );
}
