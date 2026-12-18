import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/theme_context_ext.dart';

/// 별 배지 (Figma 364:8531 — 50×48 SVG 위에 숫자를 겹친다).
class ChildStarBadge extends StatelessWidget {
  const ChildStarBadge({super.key, required this.count});

  final int count;

  /// 숫자가 줄어들기 시작하는 좌우 여백 (별 폭 50 기준)
  static const _numberInset = 8.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 50.w,
      height: 48.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SvgPicture.asset(AppAssets.starBadge, width: 50.w, height: 48.w),
          Padding(
            // 별 무게중심이 약간 위라 숫자를 살짝 내린다 (Figma y=91-74=17). 좌우는 별 뾰족한 끝 안쪽까지만
            padding: EdgeInsets.fromLTRB(
              _numberInset.w,
              4.h,
              _numberInset.w,
              0,
            ),
            // 세 자리 이상·큰 글씨에서도 별 안에 들게 한 덩어리로 줄인다
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$count',
                maxLines: 1,
                style: context.typo.subtitle.copyWith(
                  color: context.colors.starCount,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
