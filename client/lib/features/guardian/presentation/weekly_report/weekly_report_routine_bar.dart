import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_animated_fraction.dart';

/// 일과 진행 막대: 전부 끝냄 민트 · 일부 연한 민트 · 0 회색 받침만 (화면·저장 한 장 공통)
class WeeklyReportRoutineBar extends StatelessWidget {
  const WeeklyReportRoutineBar({super.key, required this.ratio, required this.height, this.isAnimated = true});

  final double ratio;
  final double height;

  /// 종이에 구울 때는 움직임 없이 바로 채움
  final bool isAnimated;

  /// 일부 끝낸 막대 민트 투명도
  static const _partialAlpha = 0.55;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = ratio >= 1 ? colors.routineRingProgress : colors.routineRingProgress.withValues(alpha: _partialAlpha);
    Widget barAt(double fraction) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: fraction,
      heightFactor: 1,
      child: ColoredBox(color: fill),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: colors.routineTileBg)),
            // 왼쪽에서 차오름
            isAnimated
                ? AppAnimatedFraction(value: ratio, builder: (context, fraction) => barAt(fraction))
                : Positioned.fill(child: barAt(ratio)),
          ],
        ),
      ),
    );
  }
}
