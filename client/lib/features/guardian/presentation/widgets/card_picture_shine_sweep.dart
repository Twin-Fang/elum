import 'package:flutter/material.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';

/// 그림 칸 기다림 빛줄기 (#1549): 흐린 그림 위로 빛 띠가 한 주기에 한 번 지나감, 위에 [child] (보석 + 진행 글)
/// 동작 줄이기: 빛줄기 없음
class CardPictureShineSweep extends StatefulWidget {
  const CardPictureShineSweep({super.key, required this.child});

  final Widget child;

  @override
  State<CardPictureShineSweep> createState() => _CardPictureShineSweepState();
}

class _CardPictureShineSweepState extends State<CardPictureShineSweep> with SingleTickerProviderStateMixin {
  /// 빛줄기 폭 (판 폭 비율)
  static const _shineWidthFraction = 0.35;

  late final _controller = AnimationController(vsync: this, duration: AppMotion.float);
  var _isReducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 반복 연출은 여기서 판정 (동작 줄이기면 repeat 를 걸지 않음)
    _isReducedMotion = AppMotion.isReducedMotionOf(context);
    if (_isReducedMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!_isReducedMotion)
          // 빛줄기: 왼쪽 밖 > 오른쪽 밖 (한 주기에 한 번, 이징). 띠만 다시 그림
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.surface.withValues(alpha: 0),
                      colors.surface.withValues(alpha: 0.85),
                      colors.surface.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.5, 1],
                    transform: _SlideGradient(AppMotion.standard.transform(_controller.value)),
                  ),
                ),
              ),
            ),
          ),
        widget.child,
      ],
    );
  }
}

/// 그라데이션을 판 폭 기준으로 옆으로 옮김 (0: 왼쪽 밖, 1: 오른쪽 밖)
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final shineWidth = bounds.width * _CardPictureShineSweepState._shineWidthFraction;
    // 띠를 판 폭의 35% 로 줄인 뒤 왼쪽 밖(-띠) > 오른쪽 밖(판 폭)으로 옮김
    final start = bounds.left - shineWidth;
    final end = bounds.right;
    return Matrix4.translationValues(start + (end - start) * progress - bounds.left * _CardPictureShineSweepState._shineWidthFraction, 0, 0)
      ..multiply(Matrix4.diagonal3Values(_CardPictureShineSweepState._shineWidthFraction, 1, 1));
  }
}
