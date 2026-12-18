import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_spacing.dart';
import '../theme/theme_context_ext.dart';

/// 카드 위 구역 제목: 글선 = 카드 안 글선([AppSpacing.cardInset]), 아래 카드까지 [AppSpacing.sectionLabelGap]
///
/// 위 간격(구역 사이 [AppSpacing.sectionGap])은 쓰는 화면이 둠
class ElumSectionLabel extends StatelessWidget {
  const ElumSectionLabel({super.key, required this.text, this.trailing});

  final String text;

  /// 제목 줄 오른쪽 곁말 (예: 적용 조건 안내)
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    // 묶음 제목은 안쪽 줄 이름보다 위계가 높아야 함 > 회색이 아니라 본문 진하기 (#1463)
    final label = Text(
      text,
      style: context.typo.settingsGroupLabel.copyWith(color: context.colors.textPrimary, height: 1.4),
    );
    final trailing = this.trailing;
    return Padding(
      padding: EdgeInsets.fromLTRB(space.cardInset.w, 0, space.cardInset.w, space.sectionLabelGap.h),
      child: trailing == null ? label : Row(children: [Expanded(child: label), trailing]),
    );
  }
}
