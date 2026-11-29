import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../data/guardian_voice_recorder.dart';

/// 막대 줄 높이 · 막대 폭 · 사이 (녹음 칸 시안 A)
const _barsHeight = 24.0;
const _barWidth = 3.0;
const _barGap = 3.0;

/// 막대 최소 높이 비율 (소리가 없어도 점으로 보이게)
const _minimumLevel = 0.12;

/// 녹음 중 소리 막대: 마이크 소리 크기가 오른쪽에서 들어와 왼쪽으로 흐름
///
/// 소리 크기가 [GuardianVoiceRules.levelSilenceTimeout] 동안 안 오면(못 받는 기기) 잔잔한 막대로 대신함
/// 동작 줄이기: 고정 막대 (타이머 없음)
class CardVoiceLiveBars extends StatefulWidget {
  const CardVoiceLiveBars({super.key, required this.levels});

  /// 0~1 소리 크기. null 이면 잔잔한 막대만
  final Stream<double>? levels;

  @override
  State<CardVoiceLiveBars> createState() => _CardVoiceLiveBarsState();
}

class _CardVoiceLiveBarsState extends State<CardVoiceLiveBars> {
  /// 칸 폭에 넉넉한 막대 수 (넘치는 왼쪽은 잘림)
  static const _historyLength = 48;

  final _history = List<double>.filled(_historyLength, _minimumLevel, growable: true);
  StreamSubscription<double>? _levelSubscription;
  Timer? _sampler;
  double? _latestLevel;
  DateTime? _latestLevelAt;
  var _tick = 0;
  var _isReducedMotion = false;

  @override
  void initState() {
    super.initState();
    _levelSubscription = widget.levels?.listen((level) {
      _latestLevel = level;
      _latestLevelAt = DateTime.now();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 반복 연출은 여기서 판정 (동작 줄이기면 타이머를 걸지 않음)
    _isReducedMotion = AppMotion.isReducedMotionOf(context);
    if (_isReducedMotion) {
      _sampler?.cancel();
      _sampler = null;
    } else {
      _sampler ??= Timer.periodic(GuardianVoiceRules.levelInterval, (_) => _pushNextLevel());
    }
  }

  @override
  void dispose() {
    _sampler?.cancel();
    _levelSubscription?.cancel();
    super.dispose();
  }

  bool get _hasRecentLevel {
    final at = _latestLevelAt;
    return at != null && DateTime.now().difference(at) < GuardianVoiceRules.levelSilenceTimeout;
  }

  /// 실제 소리 크기 > 없으면 잔잔한 물결 (두 파동을 곱해 높이가 고르지 않게)
  double _gentleLevel(int tick) {
    final wave = math.sin(tick * 0.35).abs() * (0.6 + 0.4 * math.sin(tick * 0.13));
    return 0.18 + 0.32 * wave;
  }

  void _pushNextLevel() {
    if (!mounted) return;
    _tick++;
    final level = _hasRecentLevel ? (_latestLevel ?? 0) : _gentleLevel(_tick);
    setState(() {
      _history
        ..removeAt(0)
        ..add(level.clamp(_minimumLevel, 1.0));
    });
  }

  @override
  Widget build(BuildContext context) {
    final levels = _isReducedMotion ? CardVoiceStaticWave.patternOf(0, _historyLength) : _history;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(double.infinity, _barsHeight.h),
        painter: _BarsPainter(levels: List.of(levels), color: context.colors.voiceLiveAccent, isAlignedRight: true),
      ),
    );
  }
}

/// 녹음됨 고정 파형: 녹음마다 같은 모양 ([seed]), 듣는 동안 [playedFraction] 만큼 진하게
class CardVoiceStaticWave extends StatelessWidget {
  const CardVoiceStaticWave({super.key, required this.seed, this.playedFraction = 0});

  final int seed;

  /// 0~1 들은 만큼
  final double playedFraction;

  static const _barCount = 28;

  /// 씨앗 > 막대 높이 목록 (말소리처럼 들쭉날쭉)
  static List<double> patternOf(int seed, int count) {
    final random = math.Random(seed);
    return [
      for (var index = 0; index < count; index++)
        (_minimumLevel + (0.25 + 0.75 * random.nextDouble()) * math.sin((index + 1) / count * math.pi).abs())
            .clamp(_minimumLevel, 1.0),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomPaint(
      size: Size(double.infinity, _barsHeight.h),
      painter: _BarsPainter(
        levels: patternOf(seed, _barCount),
        color: colors.textSecondary,
        playedColor: colors.textPrimary,
        playedFraction: playedFraction,
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.levels,
    required this.color,
    this.playedColor,
    this.playedFraction = 0,
    this.isAlignedRight = false,
  });

  final List<double> levels;
  final Color color;
  final Color? playedColor;
  final double playedFraction;

  /// 오른쪽 끝을 맞춤 (새 소리가 오른쪽에서 들어옴)
  final bool isAlignedRight;

  @override
  void paint(Canvas canvas, Size size) {
    final step = (_barWidth + _barGap).w;
    final fitCount = math.min(levels.length, (size.width / step).floor());
    final shown = isAlignedRight ? levels.sublist(levels.length - fitCount) : levels.sublist(0, fitCount);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _barWidth.w;
    for (var index = 0; index < shown.length; index++) {
      final x = index * step + _barWidth.w / 2;
      final barHeight = math.max(_barWidth.w, size.height * shown[index]);
      final isPlayed = playedColor != null && index / shown.length < playedFraction;
      paint.color = isPlayed ? playedColor! : color;
      canvas.drawLine(
        Offset(x, (size.height - barHeight) / 2 + _barWidth.w / 2),
        Offset(x, (size.height + barHeight) / 2 - _barWidth.w / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter oldDelegate) => true;
}

/// 녹음 중 민트 점: 숨 쉬듯 흐려졌다 돌아옴 (동작 줄이기면 그대로)
class CardVoiceLiveDot extends StatefulWidget {
  const CardVoiceLiveDot({super.key});

  @override
  State<CardVoiceLiveDot> createState() => _CardVoiceLiveDotState();
}

class _CardVoiceLiveDotState extends State<CardVoiceLiveDot> with SingleTickerProviderStateMixin {
  static const _dotSize = 10.0;
  static const _dimmedOpacity = 0.35;

  late final _controller = AnimationController(vsync: this, duration: AppMotion.float);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.isReducedMotionOf(context)) {
      _controller.value = 0;
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: _dotSize.w,
      height: _dotSize.w,
      decoration: BoxDecoration(color: context.colors.voiceLiveAccent, shape: BoxShape.circle),
    );
    return FadeTransition(
      opacity: Tween(begin: 1.0, end: _dimmedOpacity).animate(CurvedAnimation(parent: _controller, curve: AppMotion.standard)),
      child: dot,
    );
  }
}
