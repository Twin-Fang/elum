import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context_ext.dart';
import 'app_pop_in.dart';

/// 상태 4가지: 성공(민트 체크), 실패·주의(산호 느낌표), 안내(라벤더 i), 삭제(산호 휴지통, 팝업 전용)
enum ElumStateKind { success, failure, info, delete }

/// 3D 상태 아이콘 한 벌 (#1551): 토스트 앞, 다 한 일과, 완료 단계, 팝업 머리
/// [isPoppingIn] 이면 톡 튀어나오고 성공은 작은 반짝임 한 번 (동작 줄이기면 끝 모습만)
/// 20 미만 체크박스는 이 부품이 아니라 벡터 [ElumCheckCircle] 을 쓴다 (3D 그림이 뭉개짐)
class ElumStateIcon extends StatelessWidget {
  const ElumStateIcon({
    super.key,
    required this.kind,
    this.size = defaultSize,
    this.isPoppingIn = false,
  });

  const ElumStateIcon.success({Key? key, double size = defaultSize, bool isPoppingIn = false})
    : this(key: key, kind: ElumStateKind.success, size: size, isPoppingIn: isPoppingIn);

  const ElumStateIcon.failure({Key? key, double size = defaultSize, bool isPoppingIn = false})
    : this(key: key, kind: ElumStateKind.failure, size: size, isPoppingIn: isPoppingIn);

  const ElumStateIcon.info({Key? key, double size = defaultSize, bool isPoppingIn = false})
    : this(key: key, kind: ElumStateKind.info, size: size, isPoppingIn: isPoppingIn);

  final ElumStateKind kind;

  /// 한 변 (설계 단위, 안에서 .w 적용)
  final double size;

  /// 등장 때 한 번 튐 (+ 성공이면 반짝임)
  final bool isPoppingIn;

  /// 토스트 앞 크기 (보내기 안내 장면도 같은 크기)
  static const defaultSize = 32.0;

  static String assetOf(ElumStateKind kind) => switch (kind) {
    ElumStateKind.success => AppAssets.stateSuccess,
    ElumStateKind.failure => AppAssets.stateFailure,
    ElumStateKind.info => AppAssets.stateInfo,
    ElumStateKind.delete => AppAssets.stateDelete,
  };

  /// 그림을 못 읽었을 때 대신 칠할 단색 원 (빈 칸 방지)
  static Color fallbackColorOf(ElumStateKind kind, AppColors colors) => switch (kind) {
    ElumStateKind.success => colors.routineRingProgress,
    ElumStateKind.failure || ElumStateKind.delete => colors.danger,
    ElumStateKind.info => colors.catSelectedBorder,
  };

  @override
  Widget build(BuildContext context) {
    final side = size.w;
    final picture = Image.asset(
      assetOf(kind),
      width: side,
      height: side,
      // 256 원본을 작은 칸에 줄여 그리므로 부드럽게
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('[state icon] asset load failed : ${kind.name}');
        return SizedBox.square(
          dimension: side,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fallbackColorOf(kind, context.colors),
            ),
          ),
        );
      },
    );
    if (!isPoppingIn) return picture;

    final popped = AppPopIn(child: picture);
    if (kind != ElumStateKind.success) return popped;
    // 반짝임은 아이콘 밖으로 퍼지므로 겹쳐 그림
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // 자리는 아이콘 크기로 고정, 그 안에서 밖으로 넘쳐 그림 (Column 안에서도 크기 안 늘어남)
        Positioned.fill(
          child: _SuccessSparkle(side: side, color: context.colors.routineRingProgress),
        ),
        popped,
      ],
    );
  }
}

/// 성공 반짝임: 작은 점 6개가 아이콘 둘레 밖으로 퍼지며 사라짐 (한 번, 동작 줄이기면 안 그림)
class _SuccessSparkle extends StatefulWidget {
  const _SuccessSparkle({required this.side, required this.color});

  final double side;
  final Color color;

  @override
  State<_SuccessSparkle> createState() => _SuccessSparkleState();
}

class _SuccessSparkleState extends State<_SuccessSparkle> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.emphasis,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (AppMotion.isReducedMotionOf(context)) {
      _controller.value = 1;
      return;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 퍼지는 자리: 아이콘 한 변의 1.6배 정사각 (Stack 밖으로 넘쳐 그림)
    final canvasSide = widget.side * _SparklePainter.spreadRatio;
    return IgnorePointer(
      child: OverflowBox(
        minWidth: canvasSide,
        minHeight: canvasSide,
        maxWidth: canvasSide,
        maxHeight: canvasSide,
        child: SizedBox.square(
          dimension: canvasSide,
          child: CustomPaint(
            painter: _SparklePainter(
              progress: CurvedAnimation(parent: _controller, curve: AppMotion.decelerate),
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter({required this.progress, required this.color}) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  /// 퍼지는 범위 (아이콘 한 변 대비)
  static const spreadRatio = 1.6;

  // 점 6개 · 퍼짐 시작 0.30 > 끝 0.50 (캔버스 한 변 대비, 중심에서 거리) · 점 반지름 0.025
  static const _dotCount = 6;
  static const _startSpreadRatio = 0.30;
  static const _endSpreadRatio = 0.50;
  static const _dotSizeRatio = 0.025;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    // 끝났거나(1) 동작 줄이기로 바로 끝 모습이면 아무것도 안 남김
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * (_startSpreadRatio + (_endSpreadRatio - _startSpreadRatio) * t);
    final paint = Paint()..color = color.withValues(alpha: 1 - t);
    for (var index = 0; index < _dotCount; index++) {
      // 위쪽에서 시작해 고르게 (살짝 비껴 기계적인 대칭 피함)
      final angle = -math.pi / 2 + index * 2 * math.pi / _dotCount + math.pi / _dotCount / 2;
      final dot = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawCircle(dot, size.shortestSide * _dotSizeRatio * (1 - t * 0.5), paint);
    }
  }

  @override
  bool shouldRepaint(_SparklePainter oldDelegate) => oldDelegate.color != color;
}
