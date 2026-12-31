import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/child_touch_target.dart';
import '../../../core/l10n/content_locale.dart';
import '../../../core/text/keep_words.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_back_button.dart';
import '../../../core/widgets/elum_centered_title_row.dart';
import '../../../core/haptics/child_haptics.dart';

/// 뒤로가기 + 일과 제목 (Figma 1197:6775 상단).
///
/// 뒤로가기는 다른 화면과 같은 40×40 상자(x16 · y67)고, 제목 18/800 은 그 상자와
/// 세로 가운데(y78~96)에 놓인다. 캐릭터 배지는 없다.
class ChildRoutineDetailTopBar extends StatelessWidget {
  const ChildRoutineDetailTopBar({
    super.key,
    required this.onBack,
    required this.title,
    this.language = 'ko',
  });

  final VoidCallback onBack;

  /// 일과 제목 (`Routine.displayTitle`). 비어도 대체어가 온다.
  final String title;

  /// 제목(일과 글)의 언어. 뒤로가기 이름은 화면 문구라 따르지 않는다.
  final String language;

  /// 뒤로가기 누를 자리 한 변 (원형 버튼과 같은 48)
  static double get _box =>
      ChildTouchTarget.designValue(ChildTouchTarget.tool);
  static const _left = 16.0;

  /// 두 줄일 때 윗줄과 아랫줄이 붙지 않는 줄 높이 배수
  static const _titleLineHeight = 1.25;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // 좌우 같은 폭을 비워 제목이 정확히 가운데 온다
      padding: EdgeInsets.symmetric(horizontal: _left.w),
      child: ElumCenteredTitleRow(
        sideSlotWidth: _box.w,
        leading: ElumBackButton(
          touchSize: _box,
          onTap: () {
            playChildHaptic(context, ChildHapticKind.tap);
            onBack();
          },
        ),
        title: ContentLocale(
          language: language,
          // 긴 제목·큰 글자: 어절 단위로 두 줄까지 (한 줄 말줄임이면 무슨 일과인지 안 보임)
          child: Text(
            shapeForWrap(title, Locale(language)),
            semanticsLabel: title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.typo.childDetailTitle.copyWith(
              color: context.colors.textPrimary,
              height: _titleLineHeight,
            ),
          ),
        ),
      ),
    );
  }
}
