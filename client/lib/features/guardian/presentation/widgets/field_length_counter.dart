import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';

/// 입력칸 글자 수 `지금 / 한도` (한도에 가까울 때만 보임, 말없이 잘리지 않게)
/// 한 줄 유리 입력칸(보상, 직접 입력 칩)이 칸 끝에 붙여 씀. 한도는 칸의 입력 제한과 같은 값
class FieldLengthCounter extends StatelessWidget {
  const FieldLengthCounter({super.key, required this.controller, required this.maxLength});

  final TextEditingController controller;

  /// 칸이 막는 최대 글자 수
  final int maxLength;

  // 한도의 80% 부터 보임 (CardSheetTextField 와 같은 기준)
  static const _shownRatio = 0.8;

  // 글자 수와 칸 글자 사이 8
  static const _leadingGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final length = value.text.characters.length;
        if (length < maxLength * _shownRatio) return const SizedBox.shrink();
        final isAtLimit = length >= maxLength;
        return Padding(
          padding: EdgeInsets.only(left: _leadingGap.w),
          child: Text(
            context.l10n.cardSheetFieldCounter(length, maxLength),
            // 한도에 닿으면 진하게 (더 적히지 않는다는 신호)
            style: context.typo.bodySmall.copyWith(
              color: isAtLimit ? colors.textPrimary : colors.textSecondary,
              fontWeight: isAtLimit ? FontWeight.w600 : null,
            ),
          ),
        );
      },
    );
  }
}
