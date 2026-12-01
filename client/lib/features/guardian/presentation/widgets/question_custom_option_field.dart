import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import 'field_length_counter.dart';

/// 직접 입력 필드 (Figma 262:4089 — 362×52, r20, 반투명 유리 + blur 10).
///
/// `ElumTextField`(68h, 불투명 흰 배경)와는 다른 물건이다. 이 화면의 칩과
/// 같은 유리 재질이라 배경 위에 떠 보여야 한다.
class QuestionCustomOptionField extends StatelessWidget {
  const QuestionCustomOptionField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.maxLength,
    required this.onSubmitted,
    required this.onCancel,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int maxLength;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return ClipRRect(
      borderRadius: BorderRadius.circular(space.cardRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 52.h,
          decoration: BoxDecoration(
            color: colors.glassSurface,
            borderRadius: BorderRadius.circular(space.cardRadius),
            boxShadow: [
              BoxShadow(
                color: colors.glassShadow,
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  maxLength: maxLength,
                  textInputAction: TextInputAction.done,
                  onSubmitted: onSubmitted,
                  style: context.typo.chipLabel
                      .copyWith(color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: context.l10n.questionCustomHint,
                    hintStyle: context.typo.chipLabel
                        .copyWith(color: colors.textPlaceholder),
                    // 글자수 카운터가 52 높이를 밀어낸다
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: space.md),
                  ),
                ),
              ),
              // 한도(20)에 가까우면 글자 수 (말없이 잘리지 않게)
              FieldLengthCounter(controller: controller, maxLength: maxLength),
              // 키보드를 닫지 않고도 빠져나갈 길을 준다
              AppPressable(
                onTap: onCancel,
                scaleDown: AppPressable.scaleIcon,
                semanticLabel: context.l10n.questionCustomClose,
                child: Padding(
                  padding: EdgeInsets.only(right: space.md),
                  child: SvgPicture.asset(
                    AppAssets.iconClose,
                    width: 20.w,
                    height: 20.w,
                    excludeFromSemantics: true,
                    colorFilter:
                        ColorFilter.mode(colors.chipLabel, BlendMode.srcIn),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
