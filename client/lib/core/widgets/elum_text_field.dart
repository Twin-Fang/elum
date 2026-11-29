import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'keep_visible_while_typing.dart';

/// 입력 필드. Figma 기준 344×68 / radius 20 / 흰 배경 + 1px 테두리.
///
/// **한 줄 전용이다.** 높이 68이 Figma 명세로 고정돼 있어 두 번째 줄은 화면에
/// 보이지도 않는다. 여러 줄 입력이 필요하면 이 위젯을 쓰지 말고 별도로 만든다
/// (일과 입력은 `routine_input_screen`이 자체 TextField를 쓴다).
///
/// Figma 204:991 `온보딩_이름` 명세 (필드 좌상단 기준 상대좌표):
/// - 필드 344×68 / radius 20
/// - 텍스트 20sp, 상하 여백 각 24 → **수직 중앙**이므로 패딩이 아니라 정렬로 맞춘다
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

  /// 칸 높이 · 좌우 안쪽. null 이면 68 · 16 (온보딩 시안). 시안 칸이 다른 자리만 넘긴다
  final double? fieldHeight;
  final double? horizontalInset;

  /// 꺼진 버튼을 눌렀을 때 이 칸으로 커서를 보낼 때 넘긴다
  final FocusNode? focusNode;

  TextAlign get resolvedTextAlign => explicitTextAlign ?? TextAlign.start;

  @override
  Widget build(BuildContext context) =>
      // 칸 전체(테두리, 아래 안내)가 키보드, 하단 버튼 띠에 가리지 않게 (#1567)
      KeepVisibleWhileTyping(child: _buildField(context));

  Widget _buildField(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final textStyle = inputStyle ?? context.typo.input;

    return SizedBox(
      height: (fieldHeight ?? space.fieldH).h,
      child: TextField(
        enabled: isEnabled,
        autofocus: isAutofocused,
        focusNode: focusNode,
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textAlign: resolvedTextAlign,
        textAlignVertical: TextAlignVertical.center,
        // 부모(SizedBox 68)를 꽉 채운다.
        //
        // ⚠️ expands가 없으면 TextField는 **콘텐츠 높이만큼만** 차지한다.
        // filled 배경도 그만큼만 칠해져 흰 박스가 68이 아니라 46으로 나온다
        // (실측: y=280~326). vertical 패딩으로 늘리려 하면 콘텐츠+패딩이
        // 68을 넘겨 반대로 잘린다 — 높이는 부모가, 정렬은 center가 맡는 게 맞다.
        expands: true,
        maxLines: null,
        minLines: null,
        // ⚠️ 아래 3줄이 없으면 리턴키가 줄바꿈이 된다.
        //
        // expands: true는 maxLines/minLines가 반드시 null일 것을 요구하는데,
        // Flutter는 maxLines가 null이면 이 필드를 여러 줄 입력으로 추론해
        // keyboardType을 multiline, textInputAction을 newline으로 잡는다.
        // 그러면 이름에 개행이 들어가고, 68 고정 높이라 둘째 줄은 보이지도 않아
        // 글자가 사라진 것처럼 보인다. 높이 때문에 넣은 expands의 부작용이므로
        // 세 축을 모두 명시해 추론을 끊는다. 하나만 지정하면 나머지가 여전히
        // maxLines: null을 보고 multiline으로 추론한다.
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
          // 세로 패딩을 주지 않는다 — expands + textAlignVertical.center가
          // 이미 Figma의 수직 중앙(상하 여백 각 24)을 만든다.
          contentPadding: EdgeInsets.symmetric(
            horizontal: (horizontalInset ?? space.md).w,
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
