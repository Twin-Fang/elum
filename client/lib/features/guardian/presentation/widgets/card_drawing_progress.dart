import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';

/// 그림 칸 기다림 연출 (시안 A #1549): 흐린 그림 위로 빛줄기가 지나감 + (AI 가 그릴 때) 가운데 민트 반짝이 셋
///
/// 반짝이는 AI 가 하는 일 표시라 사진 올리기에는 쓰지 않음 ([hasSparkles]). 동작 줄이기: 빛줄기 없음, 반짝이 고정
/// 공용 다이아몬드 기다림 연출이 develop 에 들어오면 반짝이 자리를 그것의 작은 크기로 바꿀 후보
class CardDrawingProgress extends StatefulWidget {
  const CardDrawingProgress({super.key, required this.hasSparkles, required this.child});

  final bool hasSparkles;

  /// 반짝이 아래 글 (진행 문구)
  final Widget child;

  @override
  State<CardDrawingProgress> createState() => _CardDrawingProgressState();
}

class _CardDrawingProgressState extends State<CardDrawingProgress> with SingleTickerProviderStateMixin {
  /// 반짝이 셋 자리 (가운데 기준 비율) · 크기 · 엇갈림
  static const _sparkles = [
    (dx: -0.16, dy: -0.12, size: 22.0, phase: 0.0),
    (dx: 0.14, dy: -0.02, size: 14.0, phase: 0.33),
    (dx: -0.02, dy: 0.1, size: 16.0, phase: 0.66),
  ];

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
      _controller.value = 0.5;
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
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final progress = _controller.value;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (!_isReducedMotion)
                // 빛줄기: 왼쪽 밖 > 오른쪽 밖 (한 주기에 한 번, 이징)
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colors.surface.withValues(alpha: 0),
                        colors.surface.withValues(alpha: 0.85),
                        colors.surface.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.5, 1],
                      transform: _SlideGradient(AppMotion.standard.transform(progress)),
                    ),
                  ),
                ),
              if (widget.hasSparkles)
                LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    children: [
                      for (final sparkle in _sparkles)
                        Positioned(
                          left: constraints.maxWidth * (0.5 + sparkle.dx) - sparkle.size.w / 2,
                          top: constraints.maxHeight * (0.42 + sparkle.dy) - sparkle.size.w / 2,
                          child: Opacity(
                            opacity: _isReducedMotion ? 1 : _twinkle(progress, sparkle.phase),
                            child: SvgPicture.asset(
                              AppAssets.iconSparkles,
                              width: sparkle.size.w,
                              height: sparkle.size.w,
                              excludeFromSemantics: true,
                              colorFilter: ColorFilter.mode(colors.infoHighlightMintAccent, BlendMode.srcIn),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Align(alignment: Alignment.bottomCenter, child: widget.child),
            ],
          );
        },
      ),
    );
  }

  /// 0.25~1 사이로 숨 쉬듯 (반짝이마다 엇갈림)
  static double _twinkle(double progress, double phase) =>
      0.25 + 0.75 * (0.5 + 0.5 * math.sin((progress + phase) * math.pi * 2));
}

/// 그라데이션을 판 폭 기준으로 옆으로 옮김 (0: 왼쪽 밖, 1: 오른쪽 밖)
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final shineWidth = bounds.width * _CardDrawingProgressState._shineWidthFraction;
    // 띠를 판 폭의 35% 로 줄인 뒤 왼쪽 밖(-띠) > 오른쪽 밖(판 폭)으로 옮김
    final start = bounds.left - shineWidth;
    final end = bounds.right;
    return Matrix4.translationValues(start + (end - start) * progress - bounds.left * _CardDrawingProgressState._shineWidthFraction, 0, 0)
      ..multiply(Matrix4.diagonal3Values(_CardDrawingProgressState._shineWidthFraction, 1, 1));
  }
}
