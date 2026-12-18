import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';

/// 줄 안 버튼: 높이 44 알약 (이름 변경 · 다시 보기 · 다시 하기 · 켜기 · 코드 다시 만들기)
/// 화면 주 동작은 ElumButton, 그 아래 보조는 ElumSecondaryButton
class ElumInlineButton extends StatelessWidget {
  const ElumInlineButton({
    super.key,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.labelColor,
    this.semanticLabel,
  });

  final String label;

  /// null 이면 꺼진 버튼 (옅게, 눌림 반응 없음)
  final VoidCallback? onTap;

  /// null 이면 흰 판 (회색 줄 위)
  final Color? backgroundColor;
  final Color? labelColor;

  /// null 이면 [label] 을 읽음
  final String? semanticLabel;

  /// 꺼진 버튼 옅기
  static const _disabledOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      child: AppPressable(
        onTap: onTap,
        hasTapHaptic: true,
        semanticLabel: semanticLabel,
        child: Opacity(
          opacity: onTap == null ? _disabledOpacity : 1,
          // 큰 글자면 높이만 늘어남
          child: Container(
            constraints: BoxConstraints(minHeight: space.inlineButtonH.h),
            padding: EdgeInsets.symmetric(horizontal: space.md.w, vertical: space.xs.h),
            decoration: BoxDecoration(
              color: backgroundColor ?? colors.surface,
              borderRadius: BorderRadius.circular(space.pillRadius),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                maxLines: 1,
                style: context.typo.peopleRenameLabel.copyWith(color: labelColor ?? colors.peopleTextPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
