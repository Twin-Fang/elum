import 'package:flutter/material.dart';

/// 나란한 버튼 한 칸: 버튼과, 한 줄에 들어가는지 잴 값
class ElumButtonSlot {
  const ElumButtonSlot({
    required this.label,
    required this.style,
    required this.padding,
    required this.child,
    this.flex = 1,
    this.isPrimary = false,
  });

  final String label;
  final TextStyle style;

  /// 버튼 안 좌우 여백 (한쪽)
  final double padding;
  final Widget child;
  final int flex;

  /// 위아래로 쌓을 때 위에 두는 버튼
  final bool isPrimary;
}

/// 나란한 버튼 줄. 문구 하나라도 제 칸에 한 줄로 안 들어가면 위아래로 쌓음 (#1673)
/// 쓰는 곳 3개: 팝업 버튼 줄, 일과 묶음 시트, 기억 규칙 시트
class ElumButtonRow extends StatelessWidget {
  const ElumButtonRow({super.key, required this.slots, required this.gap});

  final List<ElumButtonSlot> slots;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_shouldStack(context, constraints.maxWidth)) {
          final ordered = [...slots.where((s) => s.isPrimary), ...slots.where((s) => !s.isPrimary)];
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, slot) in ordered.indexed) ...[if (i > 0) SizedBox(height: gap), slot.child],
            ],
          );
        }
        // 나란할 때는 두 버튼 높이를 맞춤
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, slot) in slots.indexed) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(flex: slot.flex, child: slot.child),
              ],
            ],
          ),
        );
      },
    );
  }

  /// 문구 폭(기본 글자 스타일의 자간까지) > 칸 폭
  bool _shouldStack(BuildContext context, double width) {
    if (slots.length < 2) return false;
    final totalFlex = slots.fold(0, (sum, slot) => sum + slot.flex);
    final buttonsWidth = width - gap * (slots.length - 1);
    return slots.any((slot) {
      final painter = TextPainter(
        text: TextSpan(text: slot.label, style: DefaultTextStyle.of(context).style.merge(slot.style)),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      )..layout();
      final isTooWide = painter.width > buttonsWidth * slot.flex / totalFlex - slot.padding * 2;
      painter.dispose();
      return isTooWide;
    });
  }
}
