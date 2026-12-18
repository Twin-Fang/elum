import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/theme_context_ext.dart';

/// 반투명 유리 입력창 (Figma 362×52, r20).
///
/// 배경이 움직이므로 `backdropFilter` 너머 색이 저절로 흐른다.
/// 유리 효과 자체를 애니메이션하지 않는다.
/// 보내기는 칸 안 원이 아니라 화면 아래 `다음` 버튼이 맡는다 (#1297).
/// 칸 안 오른쪽 아래에 작은 동작 하나([trailingAction], 예시 보기)를 둘 수 있다 (#1456)
class RoutineInputField extends StatefulWidget {
  const RoutineInputField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.focusNode,
    this.trailingAction,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// 화면이 쥐는 포커스 (꺼진 `다음`을 누르면 이 칸에 커서)
  final FocusNode focusNode;

  /// 칸 안 오른쪽 아래 작은 동작. null 이면 자리 없음
  final Widget? trailingAction;

  /// 빈 칸도 쓰는 자리처럼 보이게 3줄 높이부터 (최대 5줄 뒤 칸 안 스크롤)
  static const minLines = 3;
  static const maxLines = 5;

  @override
  State<RoutineInputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<RoutineInputField> {
  /// **누르면 안내 문구를 지운다** (시안 `238:1643` → `262:3074`).
  ///
  /// 커서가 들어온 순간부터는 쓰는 중이라 안내가 자리만 차지한다.
  /// 비우면 다시 나타나므로 무엇을 쓰는 칸인지 잊을 일은 없다.
  FocusNode get _focusNode => widget.focusNode;

  void _onFocusChanged() => setState(() {});

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: space.buttonMarginH),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(space.cardRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            constraints: BoxConstraints(minHeight: 52.h),
            // 사방 18 (시안 `238:1723`)
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
            decoration: BoxDecoration(
              color: colors.glassSurface,
              borderRadius: BorderRadius.circular(space.cardRadius),
              boxShadow: [
                BoxShadow(
                  color: colors.glassShadow,
                  blurRadius: 5.w,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _textField(context),
                if (widget.trailingAction != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: widget.trailingAction,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 글 칸 (누르면 안내 문구 지움)
  Widget _textField(BuildContext context) {
    final colors = context.colors;
    return TextField(
      controller: widget.controller,
      focusNode: _focusNode,
      onChanged: widget.onChanged,
      maxLines: RoutineInputField.maxLines,
      minLines: RoutineInputField.minLines,
      style: context.typo.promptBody.copyWith(color: colors.textPrimary),
      decoration: InputDecoration.collapsed(
        // 시안(238:1723) 문구 그대로. `적어주세요`로 바꿔 두었던 것을 되돌린다.
        hintText: _focusNode.hasFocus ? '' : context.l10n.routineInputHint,
        // 플레이스홀더는 입력 텍스트(promptBody, w500)보다 가늘다 (Figma style_7YRXS7)
        hintStyle: context.typo.promptPlaceholder.copyWith(
          color: colors.promptMuted,
        ),
      ),
    );
  }
}
