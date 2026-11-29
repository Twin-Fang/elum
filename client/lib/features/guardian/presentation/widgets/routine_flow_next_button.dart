import 'package:flutter/material.dart';

import '../../../../core/widgets/elum_button.dart';

/// 일과 만들기 흐름 단계의 주 버튼 (입력, 보상, 추가 질문 공통)
/// 못 넘어갈 때도 숨기지 않고 꺼진 모양 > 누르면 빠진 칸으로 커서 ([onPressedWhileDisabled])
class RoutineFlowNextButton extends StatelessWidget {
  const RoutineFlowNextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.onPressedWhileDisabled,
  });

  final String label;

  /// null 이면 꺼진 모양
  final VoidCallback? onPressed;

  /// 꺼진 버튼을 눌렀을 때 (빠진 입력칸에 커서 넣기). null 이면 아무 일 없음
  final VoidCallback? onPressedWhileDisabled;

  @override
  Widget build(BuildContext context) {
    final button = ElumButton(label: label, onPressed: onPressed);
    final whileDisabled = onPressedWhileDisabled;
    if (onPressed != null || whileDisabled == null) return button;
    // 꺼진 ElumButton 은 누름을 받지 않아 바깥에서 받음 (모양은 꺼진 그대로)
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: whileDisabled,
      child: button,
    );
  }
}
