import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'keep_visible_while_typing.dart';

/// 입력 필드. Figma 기준 344×68 / radius 20 / 흰 배경 + 1px 테두리.
///
/// **한 줄 입력이다.** 개행은 막는다. 높이 68은 최소 높이라서 큰 글자로 안내 문구나
/// 입력 글이 줄바꿈되면 칸이 글에 맞춰 늘어난다 (글이 칸 밖으로 잘리지 않음).
/// 여러 줄 입력이 필요하면 `ElumMultilineTextField` 를 쓴다.
///
/// Figma 204:991 `온보딩_이름` 명세 (필드 좌상단 기준 상대좌표):
/// - 필드 344×68 / radius 20
/// - 텍스트 20sp, 한 줄일 때 **수직 중앙** (최소 높이 안에서 정렬로 맞춘다)
///
/// 왼쪽 아이콘(leadingIconAssetPath)은 있었으나 Figma 개정으로 제거됐다.
/// placeholder는 Figma상 필드 좌측 정렬이다(x=48, 필드는 x=24 시작 → 좌측 패딩 24).
class ElumTextField extends StatelessWidget {
  const ElumTextField({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.explicitTextAlign,
    this.maxLength,
    this.isAutofocused = false,
    this.inputStyle,
    this.isEnabled = true,
    this.fieldHeight,
    this.horizontalInset,
    this.focusNode,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// 키보드의 완료(리턴) 키를 눌렀을 때. null이면 키보드만 닫힌다.
  final ValueChanged<String>? onSubmitted;

  /// 정렬을 강제로 지정할 때만 넘긴다. null이면 좌측 정렬(디자인 기본)이다.
  final TextAlign? explicitTextAlign;

  /// 글자 수 상한. null 이면 제한하지 않는다.
  /// 서버가 길이를 막는 입력(이룸이 호칭 · 보호자 표시 이름 20자)에 쓴다 — 넘기면 400 이라 미리 막는다.
  final int? maxLength;

  /// 화면이 열리자마자 입력칸에 커서를 둘지 (바로 고쳐 쓰는 시트 — 이름 바꾸기 등)
  final bool isAutofocused;

  /// 입력·안내 글자 모양. null 이면 input(20, 온보딩 시안). 시트 안 칸처럼 시안 글자가 다른 자리만 넘긴다
  final TextStyle? inputStyle;

  /// false 면 입력을 잠근다 (보내는 중)
  final bool isEnabled;

  /// 칸 최소 높이 · 좌우 안쪽. null 이면 68 · 16 (온보딩 시안). 시안 칸이 다른 자리만 넘긴다
  final double? fieldHeight;
  final double? horizontalInset;

  /// 꺼진 버튼을 눌렀을 때 이 칸으로 커서를 보낼 때 넘긴다
  final FocusNode? focusNode;

  /// InputDecorator 가 입력과 뒤 아이콘 사이에 두는 간격 (Material 3)
  static const _inputToSuffixGap = 4.0;

  TextAlign get resolvedTextAlign => explicitTextAlign ?? TextAlign.start;

  @override
  Widget build(BuildContext context) =>
      // 칸 전체(테두리, 아래 안내)가 키보드, 하단 버튼 띠에 가리지 않게 (#1567)
      KeepVisibleWhileTyping(child: _buildField(context));

  Widget _buildField(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final textStyle = inputStyle ?? context.typo.input;
    final horizontalInsetPixels = (horizontalInset ?? space.md).w;
    final minimumFieldHeightPixels = (fieldHeight ?? space.fieldH).h;

    return TextField(
      enabled: isEnabled,
      autofocus: isAutofocused,
      focusNode: focusNode,
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textAlign: resolvedTextAlign,
      textAlignVertical: TextAlignVertical.center,
      // 한 줄 높이는 최소 높이가 정하고, 글이 줄바꿈되면 칸이 늘어난다
      minLines: 1,
      maxLines: null,
      // maxLines 가 null 이면 Flutter 가 여러 줄 입력으로 추론해 리턴키가 줄바꿈이 된다
      // > 키보드 종류와 리턴키 동작을 직접 지정해 추론을 끊는다
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      // 소프트키보드가 아닌 경로(붙여넣기·하드웨어 키보드·일부 IME)로 들어오는
      // 개행까지 막는다. textInputAction만으로는 이 경로가 안 막힌다.
      inputFormatters: [
        FilteringTextInputFormatter.deny(RegExp(r'\n')),
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      style: textStyle.copyWith(color: colors.textPrimary),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: textStyle.copyWith(color: colors.textFieldHint),
        filled: true,
        fillColor: colors.surface,
        // 칠해지는 칸 높이 = max(뒤 아이콘 높이, 글 + 위아래 여백) > 빈 아이콘으로 최소 높이를 잡는다
        // (InputDecoration.constraints 는 칸 바깥 상자만 키워 흰 칸이 안 늘어남)
        // 아이콘 폭 = 오른쪽 안쪽 여백 - 입력과 아이콘 사이 간격이라 글자 자리는 아이콘이 없을 때와 같다
        suffixIcon: const SizedBox.shrink(),
        suffixIconConstraints: BoxConstraints(
          minWidth: math.max(0, horizontalInsetPixels - _inputToSuffixGap),
          minHeight: minimumFieldHeightPixels,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: horizontalInsetPixels,
          vertical: space.sm.h,
        ),
        border: _border(colors.border, space.fieldRadius.r),
        enabledBorder: _border(colors.border, space.fieldRadius.r),
        disabledBorder: _border(colors.border, space.fieldRadius.r),
        focusedBorder: _border(
          colors.goalSelectedBorder,
          space.fieldRadius.r,
          width: space.selectedBorderWidth,
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color, double radius, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
