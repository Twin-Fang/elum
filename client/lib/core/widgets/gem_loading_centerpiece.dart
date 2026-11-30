import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_motion.dart';
import '../theme/theme_context_ext.dart';
import 'gem_loading_painter.dart';

/// 기다림 화면 가운데 보석: 떠오르며 천천히 돌고, 진행률만큼 빛이 차오르고, 끝나면 반짝임 한 번
///
/// 일과 만들기 로딩 · 카드 그림 만들기 · 카드 내보내기 준비 · 결제 확인 등 모든 기다림이 같은 보석을 씀 (#1548).
class GemLoadingCenterpiece extends StatefulWidget {
  const GemLoadingCenterpiece({super.key, required this.size, this.progress, this.isComplete = false});

  /// 대기 줄 · 창 · 카드 그림 칸 안 작은 보석 (진행률 모름)
  factory GemLoadingCenterpiece.compact({Key? key}) => GemLoadingCenterpiece(key: key, size: _compactSize.w);

  // 작은 보석 상자 한 변 (스피너 32 자리 + 후광)
  static const _compactSize = 72.0;

  /// 상자 한 변 (화면 비율 적용한 값, 후광 · 반짝임 포함)
  final double size;

  /// 진행률 0~1. null 이면 진행률 모름 > 중간 밝기로 고정
  final double? progress;

  /// 작업이 끝났는가: false > true 로 바뀌는 순간 반짝임 한 번
  final bool isComplete;

  @override
  State<GemLoadingCenterpiece> createState() => _GemLoadingCenterpieceState();
}

class _GemLoadingCenterpieceState extends State<GemLoadingCenterpiece> with TickerProviderStateMixin {
  // 한 바퀴 도는 시간. 떠오름 · 숨쉬기 · 반짝임 주기가 모두 이 값의 약수라 이음매가 튀지 않음
  // (12초 > 떠오름 4초 · 숨쉬기 3초 · 반짝임 2.4초). 아무것도 막지 않는 배경 연출이라 500 상한 밖
  static const _turnLoop = AppMotion.celebrationAmbientLoop;
  // 끝 반짝임이 퍼져 사라지는 시간 (축하 등장과 같은 호흡)
  static const _completeBurst = AppMotion.celebrationEntrance;
  // 한 바퀴 안 반복 횟수: 떠오름 3 · 숨쉬기 4 · 반짝임 5
  static const _floatCyclesPerTurn = 3;
  static const _breatheCyclesPerTurn = 4;
  static const _twinkleCyclesPerTurn = 5;
  // 떠오름 폭 (상자 한 변 대비), 숨쉬기 폭 (크기 배율)
  static const _floatAmplitude = 0.035;
  static const _breatheAmplitude = 0.025;
  // 진행률 모를 때 밝기 (0~1)
  static const _unknownProgress = 0.55;
  // 동작 줄이기에서 멈춰 둘 자리 (한 바퀴 중 비율): 빛이 윗면 왼쪽에 걸린 각
  static const _stillTurnPosition = 0.06;

  late final AnimationController _turn = AnimationController(vsync: this, duration: _turnLoop);
  late final AnimationController _burst = AnimationController(vsync: this, duration: _completeBurst);
  late final Listenable _repaint = Listenable.merge([_turn, _burst]);

  var _isReducedMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 접근성 설정은 실행 중에도 바뀜 > 켜지면 멈춘 보석 한 장
    _isReducedMotion = AppMotion.isReducedMotionOf(context);
    if (_isReducedMotion) {
      _turn
        ..stop()
        ..value = _stillTurnPosition;
      _burst.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void didUpdateWidget(GemLoadingCenterpiece oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasJustCompleted = widget.isComplete && !oldWidget.isComplete;
    if (hasJustCompleted && !_isReducedMotion) _burst.forward(from: 0);
  }

  @override
  void dispose() {
    _turn.dispose();
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = (
      deepMint: colors.celebrationGaugeFill,
      violet: colors.auroraViolet,
      glow: colors.auroraMint,
      light: colors.surface,
      shade: colors.textPrimary,
    );
    final targetProgress = widget.isComplete ? 1.0 : (widget.progress ?? _unknownProgress).clamp(0.0, 1.0);

    // 장식 그림 > 낭독기는 옆 문구(진행률 · 안내)를 읽음
    return ExcludeSemantics(
      // 쉬지 않고 도는 연출 > 보석만 다시 칠하게 격리
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          // 진행률이 단계마다 튀지 않게 이전 값에서 이어 차오름
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: targetProgress),
            duration: _isReducedMotion ? Duration.zero : AppMotion.countUp,
            curve: AppMotion.decelerate,
            builder: (context, progress, _) => CustomPaint(
              painter: GemLoadingPainter(
                repaint: _repaint,
                palette: palette,
                frame: () => _frameOf(progress),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 지금 시점 모습 (회전 · 떠오름 · 숨쉬기 · 반짝임 · 진행률 · 끝 반짝임)
  GemFrame _frameOf(double progress) {
    final turn = _turn.value;
    final isMoving = !_isReducedMotion;
    return (
      turnRadians: turn * 2 * math.pi,
      floatFraction: isMoving ? math.sin(turn * 2 * math.pi * _floatCyclesPerTurn) * _floatAmplitude : 0,
      breatheScale: isMoving ? 1 + math.sin(turn * 2 * math.pi * _breatheCyclesPerTurn) * _breatheAmplitude : 1,
      twinklePhase: turn * _twinkleCyclesPerTurn,
      progress: progress,
      completeBurst: _burst.isAnimating ? _burst.value : 0,
    );
  }
}
