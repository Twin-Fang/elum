import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';

/// 선택지 칩 (Figma padding 10×16, r20, 반투명 유리).
///
/// 고르면 배경이 진해진다(Figma 262:4870 — `text_title` 채움).
class QuestionOptionChip extends StatelessWidget {
  const QuestionOptionChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.onRemove,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  /// null이 아니면 라벨 뒤에 X가 붙는다.
  /// **직접 추가한 칩에만 준다** — 서버 선택지는 지울 대상이 아니다.
  final VoidCallback? onRemove;

  /// X 누름 여백: 글 > X 4 · X > 칩 끝 8 (시안 자리 그대로). 위아래는 space.sm (칩 높이 거의 전체)
  static const _removeTapInsetStart = 4.0;
  static const _removeTapInsetEnd = 8.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final labelColor = isSelected ? colors.surface : colors.chipLabel;

    return AppPressable(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(space.pillRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.standard,
            // Figma 실측 padding 10×16. 위아래 · 오른쪽 여백은 글과 X 가 각자 가짐 (X 누르는 자리가 칩 높이 전체)
            constraints: BoxConstraints(minHeight: space.inlineButtonH.h),
            padding: EdgeInsets.only(left: 16.w),
            decoration: BoxDecoration(
              color: isSelected ? colors.textPrimary : colors.glassChip,
              borderRadius: BorderRadius.circular(space.pillRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 10.h, bottom: 10.h, right: (onRemove == null ? 16 : 0).w),
                  child: Text(
                    label,
                    style: context.typo.chipLabel.copyWith(color: labelColor),
                  ),
                ),
                if (onRemove != null)
                  // 칩 안의 X 는 칩과 따로 읽혀야 한다. 이름이 없으면 칩 이름만
                  // 들려 누르면 고르는지 지우는지 알 수 없다.
                  Semantics(
                    container: true,
                    button: true,
                    label: context.l10n.questionClearLabel(label),
                    child: AppPressable(
                      key: ValueKey('remove-$label'),
                      onTap: onRemove,
                      scaleDown: AppPressable.scaleIcon,
                      // 아이콘만으로는 터치 영역이 좁아 누르기 어렵다 > 칩 높이 거의 전체 + 좌우 여백까지 누름 (약 28×40)
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(_removeTapInsetStart.w, space.sm.h, _removeTapInsetEnd.w, space.sm.h),
                        child: SvgPicture.asset(
                          AppAssets.iconClose,
                          width: 16.w,
                          height: 16.w,
                          excludeFromSemantics: true,
                          colorFilter:
                              ColorFilter.mode(labelColor, BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
