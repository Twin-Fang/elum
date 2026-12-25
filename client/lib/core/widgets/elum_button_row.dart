import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 나란한 버튼 한 칸: 버튼과, 한 줄에 들어가는지 잴 값
class ElumButtonSlot {
  const ElumButtonSlot({
    required this.label,
    required this.style,
    required this.padding,
    required this.child,
    this.flex = 1,
    this.minWidth,
    this.isPrimary = false,
  });

  final String label;
  final TextStyle style;

  /// 버튼 안 좌우 여백 (한쪽)
  final double padding;
  final Widget child;
  final int flex;

  /// 정하면 비율 대신 고정 폭 칸: 이 값 이상, 문구가 길면 한 줄에 들어갈 만큼 넓힘
  final double? minWidth;

  /// 위아래로 쌓을 때 위에 두는 버튼
  final bool isPrimary;
}

/// 나란한 버튼 줄. 문구 하나라도 제 칸에 한 줄로 안 들어가면 위아래로 쌓음 (#1673)
/// 쓰는 곳: 팝업 버튼 줄, 시트 버튼 줄, 일과 묶음·일과 상세·기억 규칙 시트, 카드 저장 줄
class ElumButtonRow extends StatelessWidget {
  const ElumButtonRow({super.key, required this.slots, required this.gap});

  final List<ElumButtonSlot> slots;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fixedWidths = [for (final slot in slots) _fixedWidthOf(context, slot)];
        if (_shouldStack(context, constraints.maxWidth, fixedWidths)) {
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
                if (fixedWidths[i] case final width?)
                  SizedBox(width: width, child: slot.child)
                else
                  Expanded(flex: slot.flex, child: slot.child),
              ],
            ],
          ),
        );
      },
    );
  }

  /// 고정 폭 칸의 폭: max(최소 폭, 문구 + 좌우 여백). 비율 칸은 null
  double? _fixedWidthOf(BuildContext context, ElumButtonSlot slot) {
    final minWidth = slot.minWidth;
    if (minWidth == null) return null;
    return math.max(minWidth, (_labelWidth(context, slot) + slot.padding * 2).ceilToDouble());
  }

  /// 비율 칸의 문구 폭 > 고정 칸을 뺀 나머지에서 제 몫
  bool _shouldStack(BuildContext context, double width, List<double?> fixedWidths) {
    if (slots.length < 2) return false;
    var flexWidth = width - gap * (slots.length - 1);
    var totalFlex = 0;
    for (final (i, slot) in slots.indexed) {
      final fixedWidth = fixedWidths[i];
      if (fixedWidth == null) {
        totalFlex += slot.flex;
      } else {
        flexWidth -= fixedWidth;
      }
    }
    return slots.indexed.any(
      (entry) =>
          fixedWidths[entry.$1] == null &&
          _labelWidth(context, entry.$2) > flexWidth * entry.$2.flex / totalFlex - entry.$2.padding * 2,
    );
  }

  /// 문구 한 줄 폭 (기본 글자 스타일의 자간까지)
  double _labelWidth(BuildContext context, ElumButtonSlot slot) {
    final painter = TextPainter(
      text: TextSpan(text: slot.label, style: DefaultTextStyle.of(context).style.merge(slot.style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
