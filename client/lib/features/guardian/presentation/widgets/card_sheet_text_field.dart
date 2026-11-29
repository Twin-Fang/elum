import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/keep_visible_while_typing.dart';

/// 카드 시트 입력칸 (고치기 · 추가 · 다시 그리기 공통, 시안 `card-edit-options` #1549)
/// 진한 라벨 > 흰 칸 r20 · 누르는 동안 민트 테두리 · 한도 가까우면 오른쪽에 글자 수
class CardSheetTextField extends StatefulWidget {
  const CardSheetTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hintText,
    required this.maxLength,
    this.maxLines = 1,
    this.shouldBlockLineBreaks = false,
    this.isCounterAlwaysShown = false,
    this.focusNode,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;

  /// 서버 한도와 같은 글자 수 (넘게 칠 수 없음)
  final int maxLength;
  final int maxLines;

  /// 줄바꿈 막기 (붙여넣은 개행 포함) · 키보드는 완료 키. 소리로 읽히는 한 문장 칸용
  final bool shouldBlockLineBreaks;

  /// 글자 수를 늘 보임 (짧은 한도). 아니면 한도의 [_counterShownRatio] 부터
  final bool isCounterAlwaysShown;
  final ValueChanged<String>? onChanged;

  /// 바깥에서 커서를 보낼 때 (꺼진 완료 버튼 > 빈 칸). null 이면 칸이 스스로 만듦
  final FocusNode? focusNode;

  /// 라벨 > 칸 · 라벨 안쪽 들임 · 글 안쪽 (시안 실측, 시트 입력칸과 같음)
  static const _labelToField = 8.0;
  static const _labelInset = 8.0;
  static const _textInsetH = 22.0;
  static const _textInsetV = 12.0;
  static const _focusBorderWidth = 1.5;

  /// 한도의 80% 부터 글자 수를 보임
  static const _counterShownRatio = 0.8;

  @override
  State<CardSheetTextField> createState() => _CardSheetTextFieldState();
}

class _CardSheetTextFieldState extends State<CardSheetTextField> {
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(CardSheetTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    // 바깥에서 받은 것은 바깥이 정리
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  void _onTextChanged() => setState(() {});

  bool get _isCounterShown =>
      widget.isCounterAlwaysShown ||
      widget.controller.text.characters.length >=
          widget.maxLength * CardSheetTextField._counterShownRatio;

  @override
  Widget build(BuildContext context) =>
      // 칸 전체(테두리, 아래 안내)가 키보드, 하단 버튼 띠에 가리지 않게 (#1567)
      KeepVisibleWhileTyping(child: _buildField(context));

  Widget _buildField(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;
    final space = context.space;
    final isFocused = _focusNode.hasFocus;
    final length = widget.controller.text.characters.length;
    final textStyle = typo.sheetFieldText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 라벨 줄: 이름(진하게) + 글자 수
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: CardSheetTextField._labelInset.w,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  style: typo.sheetFieldLabel.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_isCounterShown)
                Text(
                  context.l10n.cardSheetFieldCounter(length, widget.maxLength),
                  style: typo.bodySmall.copyWith(color: colors.textSecondary),
                ),
            ],
          ),
        ),
        SizedBox(height: CardSheetTextField._labelToField.h),
        AnimatedContainer(
          duration: AppMotion.instant,
          curve: AppMotion.standard,
          constraints: BoxConstraints(minHeight: space.fieldH.h),
          padding: EdgeInsets.symmetric(
            horizontal: CardSheetTextField._textInsetH.w,
            vertical: CardSheetTextField._textInsetV.h,
          ),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(space.fieldRadius.r),
            border: Border.all(
              color: isFocused ? colors.sheetFieldFocusBorder : colors.border,
              width: isFocused ? CardSheetTextField._focusBorderWidth : 1,
            ),
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            onChanged: widget.onChanged,
            minLines: 1,
            maxLines: widget.maxLines,
            textInputAction:
                widget.maxLines == 1 || widget.shouldBlockLineBreaks
                ? TextInputAction.done
                : TextInputAction.newline,
            inputFormatters: [
              if (widget.shouldBlockLineBreaks)
                FilteringTextInputFormatter.deny(RegExp(r'\n')),
              LengthLimitingTextInputFormatter(widget.maxLength),
            ],
            style: textStyle.copyWith(color: colors.textPrimary),
            decoration: InputDecoration.collapsed(
              hintText: widget.hintText,
              hintStyle: textStyle.copyWith(color: colors.textPlaceholder),
            ),
          ),
        ),
      ],
    );
  }
}
