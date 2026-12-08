import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'elum_spinner.dart';

/// 버튼 높이 2가지: 하단 주 버튼 66 · 카드 안 52 (보조 버튼과 같은 높이). 모서리는 알약
enum ElumButtonSize { regular, small }

/// 하단 CTA 버튼. Figma 컴포넌트셋 `일반 버튼`(187:299)에 대응한다.
///
/// 360×66 / 알약 / 텍스트 22·w800.
/// `onPressed`가 null이면 disable variant로 렌더링된다.
class ElumButton extends StatelessWidget {
  const ElumButton({
    super.key,
    required this.label,
    this.onPressed,
    this.onPressedWhileDisabled,
    this.backgroundColor,
    this.labelColor,
    this.labelStyle,
    this.loading = false,
    this.size = ElumButtonSize.regular,
    this.caption,
    this.hasTapHaptic = true,
  });

  final String label;

  /// 이름 아래 작은 둘째 줄 (한 줄, 넘치면 줄임표). 버튼 높이는 그대로 (카드 확인 저장 버튼의 예약 요약 #1457)
  final String? caption;

  /// null이면 비활성 상태
  final VoidCallback? onPressed;

  /// 꺼진 모양일 때 눌렀을 때 (빠진 칸으로 커서, 안내 흔들기). 모양은 꺼진 그대로
  /// 꺼진 버튼을 바깥 GestureDetector 로 감싸면 안쪽 AppPressable 이 탭을 먼저 가져가 닿지 않는다
  final VoidCallback? onPressedWhileDisabled;

  /// 배경색 재정의. 보상 화면처럼 어두운 배경 위에서는 기본색이 묻힌다.
  /// null이면 활성/비활성 토큰을 그대로 쓴다.
  final Color? backgroundColor;

  /// 문구색 재정의. [backgroundColor]와 짝으로 쓴다.
  final Color? labelColor;

  /// 문구 글자 재정의 (시트 안 버튼은 시안이 Pretendard 로 씀). null 이면 `button`.
  final TextStyle? labelStyle;

  /// 서버 응답을 기다리는 중. 누를 수 없고 문구 오른쪽에 스피너가 돈다 (문구와 함께 가운데).
  ///
  /// 그대로 두면 보호자는 반응이 없는 줄 알고 다시 눌러 같은 요청이 두 번 간다.
  final bool loading;

  /// 누를 때 가벼운 선택 진동. 이룸이 화면은 끄고 이룸이 진동(`playChildHaptic`)을 따로 울린다
  final bool hasTapHaptic;

  /// 높이: regular 66 (화면 하단) · small 52 (안내 카드 안, 글자 linkLater)
  final ElumButtonSize size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final isEnabled = onPressed != null && !loading;

    // 눌림 반응은 AppPressable이 담당한다 (docs/motion.md).
    // ripple 대신 scale로 통일해 앱 전체 터치 피드백을 맞춘다.
    // 시안 높이는 최소값. 큰 글자로 문구가 줄바꿈되면 버튼이 늘어난다 (기본 크기에서는 66 그대로)
    // 낭독기: 버튼 역할 · 누를 수 있는지 (container 로 아래 탭 동작을 이 노드에 모은다)
    return Semantics(
      container: true,
      button: true,
      enabled: isEnabled,
      child: AppPressable(
        onTap: loading ? null : (onPressed ?? onPressedWhileDisabled),
        // 꺼진 채 눌렀을 땐 진동을 부르는 쪽이 정한다 (흔들기가 제 진동을 낸다)
        hasTapHaptic: hasTapHaptic && isEnabled,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: _minHeight(context).h),
          padding: EdgeInsets.symmetric(horizontal: space.md.w, vertical: space.xs.h),
          decoration: BoxDecoration(
            // 보내는 중은 주 버튼 모양 그대로 (꺼짐 판으로 바뀌면 실패한 줄 앎), 꺼짐만 밝은 판
            color:
                backgroundColor ??
                (isEnabled || loading ? colors.buttonEnabled : colors.buttonDisabled),
            borderRadius: BorderRadius.circular(space.buttonRadius.r),
            // 꺼짐: 테두리로 채운 보조 버튼과 구분
            border: !isEnabled && !loading && backgroundColor == null
                ? Border.all(color: colors.buttonDisabledBorder, width: context.space.borderWidth)
                : null,
          ),
          alignment: Alignment.center,
          child: loading ? _labelWithSpinner(context, isEnabled) : _labelWithCaption(context, isEnabled),
        ),
      ),
    );
  }

  /// 문구는 그대로 두고 오른쪽에 스피너를 붙인다 — 무엇을 하는 중인지 문구가 말해 준다.
  /// 좁은 버튼에서 스피너가 글자 끝을 덮지 않게 둘을 한 줄로 가운데 둔다
  Widget _labelWithSpinner(BuildContext context, bool isEnabled) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: _labelWithCaption(context, isEnabled)),
        SizedBox(width: _labelToSpinner.w),
        ElumSpinner(
          size: _spinnerSize.w,
          color: labelColor ?? context.colors.buttonEnabledText,
        ),
      ],
    );
  }

  /// 문구 > 스피너 사이 · 스피너 크기
  static const _labelToSpinner = 10.0;
  static const _spinnerSize = 22.0;

  /// 이름 (+ 둘째 줄 작은 글: 이름 색을 옅게)
  Widget _labelWithCaption(BuildContext context, bool isEnabled) {
    final colors = context.colors;
    final textColor = labelColor ?? (isEnabled || loading ? colors.buttonEnabledText : colors.buttonDisabledText);
    final labelText = Text(
      label,
      textAlign: TextAlign.center,
      style: (labelStyle ?? (size == ElumButtonSize.small ? context.typo.linkLater : context.typo.button)).copyWith(
        color: textColor,
      ),
    );
    final caption = this.caption;
    if (caption == null) return labelText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        labelText,
        SizedBox(height: _labelToCaption.h),
        Text(
          caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.typo.editChipLabel.copyWith(color: textColor.withValues(alpha: _captionOpacity)),
        ),
      ],
    );
  }

  /// 이름 > 둘째 줄 · 둘째 줄 옅기
  static const _labelToCaption = 2.0;
  static const _captionOpacity = 0.7;

  /// regular 66 · small 52 (ElumSecondaryButton 과 같음)
  double _minHeight(BuildContext context) {
    final space = context.space;
    return size == ElumButtonSize.small ? space.mediumButtonH : space.buttonH;
  }
}
