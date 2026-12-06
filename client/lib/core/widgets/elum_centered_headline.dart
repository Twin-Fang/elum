import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'kept_text.dart';

/// 화면 가운데 제목(+부제): 어절 단위 줄바꿈 + 화면 좌우 여백 안 + 가운데 정렬
/// 시안의 `\n` 줄바꿈은 그대로 두고 그 줄 안에서만 어절 단위로 꺾음 > 큰 글자에서 끝 한 글자가 떨어지거나 가장자리에 붙지 않음
class ElumCenteredHeadline extends StatelessWidget {
  const ElumCenteredHeadline({
    super.key,
    required this.title,
    required this.titleStyle,
    this.body,
    this.bodyStyle,
    this.titleToBodyGap,
  }) : assert(body == null || bodyStyle != null, '부제를 그리려면 bodyStyle 이 필요하다');

  final String title;
  final TextStyle titleStyle;

  /// 제목 아래 부제 (null 이면 제목만)
  final String? body;
  final TextStyle? bodyStyle;

  /// 제목 > 부제 간격 (null 이면 토큰 sm)
  final double? titleToBodyGap;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final bodyText = body;
    final bodyTextStyle = bodyStyle;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: space.screenH),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          KeptText(title, textAlign: TextAlign.center, style: titleStyle),
          if (bodyText != null && bodyTextStyle != null) ...[
            SizedBox(height: titleToBodyGap ?? space.sm.h),
            KeptText(bodyText, textAlign: TextAlign.center, style: bodyTextStyle),
          ],
        ],
      ),
    );
  }
}
