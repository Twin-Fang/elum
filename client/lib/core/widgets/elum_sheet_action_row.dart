import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import '../layout/app_text_scale.dart';
import '../theme/theme_context_ext.dart';
import 'elum_button.dart';
import 'elum_button_row.dart';

/// 시트 버튼 둘 (시안 1869:8838 · 1860:8714): `취소` 100 보조 버튼 색(웜그레이 판 + 남색 글자) + 사이 4 + 확인 남색 나머지
/// 취소는 흰 글자 회색 판이면 꺼진 버튼처럼 보여 보조 버튼(`ElumSecondaryButton`)과 같은 색을 씀 (#1549)
/// 취소 글이 100 칸보다 길면 칸을 넓히고, 확인 글이 남은 칸에 안 들어가면 위아래로 (`ElumButtonRow`)
/// 버튼 하나면 `ElumButton` 을 그대로 쓴다. 큰 글자: 위 확인 · 아래 취소 전체 폭
class ElumSheetActionRow extends StatelessWidget {
  const ElumSheetActionRow({
    super.key,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel,
    this.onCancel,
    this.isLoading = false,
    this.cancelWidth = _defaultCancelWidth,
  });

  final String confirmLabel;

  /// null 이면 확인 버튼이 꺼진다
  final VoidCallback? onConfirm;

  /// 기본 `취소`
  final String? cancelLabel;

  /// 기본은 시트를 닫는다
  final VoidCallback? onCancel;

  /// 확인 버튼 자리에 로딩을 그리고 둘 다 막는다
  final bool isLoading;

  /// 취소 버튼 최소 폭
  final double cancelWidth;

  static const _defaultCancelWidth = 100.0;
  static const _buttonGap = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = context.typo.sheetActionLabel;
    final cancelText = cancelLabel ?? context.l10n.commonCancel;
    final cancelButton = ElumButton(
      label: cancelText,
      labelStyle: labelStyle,
      backgroundColor: colors.buttonNeutral,
      labelColor: colors.buttonNeutralText,
      onPressed: isLoading
          ? null
          : (onCancel ?? () => Navigator.of(context).pop()),
    );
    final confirmButton = ElumButton(
      label: confirmLabel,
      labelStyle: labelStyle,
      loading: isLoading,
      onPressed: onConfirm,
    );
    if (AppTextScale.isLargeTextOf(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [confirmButton, SizedBox(height: _buttonGap.h), cancelButton],
      );
    }
    final padding = context.space.md.w;
    return ElumButtonRow(
      gap: _buttonGap.w,
      slots: [
        ElumButtonSlot(
          label: cancelText,
          style: labelStyle,
          padding: padding,
          minWidth: cancelWidth.w,
          child: cancelButton,
        ),
        ElumButtonSlot(label: confirmLabel, style: labelStyle, padding: padding, isPrimary: true, child: confirmButton),
      ],
    );
  }
}
