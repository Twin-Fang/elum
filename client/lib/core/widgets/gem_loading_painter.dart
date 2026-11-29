import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// 보석 색 5개: 깊은 민트, 보라, 후광, 빛, 그늘 (화면 토큰에서 받음)
typedef GemPalette = ({Color deepMint, Color violet, Color glow, Color light, Color shade});

/// 한 프레임 모습: 회전 각, 떠오름, 숨쉬기, 반짝임 위상, 진행률, 끝 반짝임 진행
typedef GemFrame = ({
  double turnRadians,
  double floatFraction,
  double breatheScale,
  double twinklePhase,
  double progress,
  double completeBurst,
});

/// 입체 보석 그리기: 면 24개 Y축 회전 > 투영 > 뒷면 제거 > 깊이순 칠하기 > 후광 > 반짝임
///
/// 면마다 빛 방향과의 각도로 밝기를 정해 돌 때 빛이 면을 타고 흐른다. 진행률이 오를수록 색이 짙어지고 후광이 커짐.
class GemLoadingPainter extends CustomPainter {
  GemLoadingPainter({required this.frame, required this.palette, super.repaint});

  final GemFrame Function() frame;
  final GemPalette palette;

  // 보석 반지름 = 상자 한 변 × 0.3 (후광 · 반짝임이 상자 안에 들어오는 크기)
  static const _gemSizeFraction = 0.3;
  // 보석 무게중심이 아래(뾰족한 끝)로 쏠려 위로 올리는 정도 (반지름 배수)
  static const _centerLift = 0.2;
  // 위에서 내려다보는 기울기 (라디안, 윗면이 살짝 보임)
  static const _viewTilt = -0.45;
  // 후광 반지름 (보석 반지름 배수)
  static const _glowSpreadFactor = 1.6;
  // 반짝임 4개 자리 (보석 반지름 배수 x, y, 위상)
  static const _sparkleSpots = [(-0.9, -0.6, 0.0), (0.85, -0.3, 0.33), (0.6, 0.75, 0.66), (-0.7, 0.5, 0.5)];
  // 끝 반짝임 개수 (둘레에 고르게 퍼짐)
  static const _burstSparkleCount = 8;

  static final _faces = _buildFaces();
  static final _light = _normalize((-0.5, -0.8, 0.6));

  @override
  void paint(Canvas canvas, Size size) {
    final current = frame();
    final radius = size.shortestSide * _gemSizeFraction * current.breatheScale;
    final center = Offset(
      size.width / 2,
      size.height / 2 - radius * _centerLift + current.floatFraction * size.shortestSide,
    );

    _paintGlow(canvas, center, radius, current);
    _paintFacets(canvas, center, radius, current);
    _paintSparkles(canvas, center, radius, current);
    if (current.completeBurst > 0) _paintBurst(canvas, center, radius, current.completeBurst);
  }

  /// 후광: 진행률만큼 진해지고 숨쉬기에 맞춰 일렁임, 끝 반짝임 동안 한 번 밝아짐
  void _paintGlow(Canvas canvas, Offset center, double radius, GemFrame current) {
    final burstBoost = current.completeBurst > 0 ? (1 - current.completeBurst) * 0.3 : 0.0;
    final alpha = (0.22 + 0.35 * current.progress + (current.breatheScale - 1) * 3 + burstBoost).clamp(0.0, 1.0);
    final glowRadius = radius * _glowSpreadFactor;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [palette.glow.withValues(alpha: alpha), palette.glow.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(center, glowRadius, paint);
  }

  /// 면 칠하기: 앞을 보는 면만, 먼 면부터
  void _paintFacets(Canvas canvas, Offset center, double radius, GemFrame current) {
    final visible = <({List<_Vec3> points, _Vec3 normal, double depth, int index})>[];
    for (final (index, face) in _faces.indexed) {
      final points = [for (final point in face) _rotate(point, current.turnRadians, _viewTilt)];
      final normal = _normalize(_cross(_subtract(points[1], points[0]), _subtract(points[2], points[0])));
      if (normal.$3 <= 0) continue;
      final depth = points.fold(0.0, (sum, point) => sum + point.$3) / points.length;
      visible.add((points: points, normal: normal, depth: depth, index: index));
    }
    visible.sort((a, b) => a.depth.compareTo(b.depth));

    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, radius / 70)
      ..color = palette.light.withValues(alpha: 0.55);
    for (final facet in visible) {
      final path = Path();
      for (final (pointIndex, point) in facet.points.indexed) {
        final offset = center + Offset(point.$1 * radius, point.$2 * radius);
        pointIndex == 0 ? path.moveTo(offset.dx, offset.dy) : path.lineTo(offset.dx, offset.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = _facetColor(facet.normal, facet.index, current));
      canvas.drawPath(path, edgePaint);
    }
  }

  /// 면 색: 민트~보라 사이 면마다 다른 색 > 진행률만큼 짙게 > 빛 각도로 그늘 · 반사광
  Color _facetColor(_Vec3 normal, int faceIndex, GemFrame current) {
    final lambert = math.max(0.0, _dot(normal, _light));
    final hue = (math.sin(faceIndex * 1.7 + current.turnRadians * 2) + 1) / 2;
    final saturated = Color.lerp(palette.deepMint, palette.violet, hue * 0.55)!;
    final pale = Color.lerp(saturated, palette.light, 0.75)!;
    final filled = Color.lerp(pale, saturated, 0.35 + 0.65 * current.progress)!;
    final shaded = Color.lerp(filled, palette.shade, 0.12 * (1 - lambert))!;
    final specular = math.pow(lambert, 6) * 0.85 + 0.15 * lambert;
    return Color.lerp(shaded, palette.light, specular.toDouble())!.withValues(alpha: 0.94);
  }

  /// 둘레 반짝임 4개: 각자 위상이 달라 번갈아 켜짐
  void _paintSparkles(Canvas canvas, Offset center, double radius, GemFrame current) {
    for (final (x, y, phase) in _sparkleSpots) {
      final twinkle = math.max(0.0, math.sin((current.twinklePhase + phase) * 2 * math.pi));
      if (twinkle == 0) continue;
      final spot = center + Offset(x * radius * 1.25, y * radius * 1.15);
      _paintSparkle(canvas, spot, radius * (0.04 + 0.16 * twinkle), 0.9 * twinkle);
    }
  }

  /// 끝 반짝임: 보석에서 바깥으로 퍼지며 사라짐 (한 번)
  void _paintBurst(Canvas canvas, Offset center, double radius, double burst) {
    final eased = Curves.easeOutCubic.transform(burst);
    for (var index = 0; index < _burstSparkleCount; index++) {
      final angle = index / _burstSparkleCount * 2 * math.pi;
      final distance = radius * (1 + eased * 0.6);
      final spot = center + Offset(math.cos(angle) * distance, math.sin(angle) * distance);
      _paintSparkle(canvas, spot, radius * (0.02 + 0.18 * (1 - eased)), 1 - eased);
    }
  }

  /// 네 갈래 별 하나 (긴 팔 4개 + 짧은 팔 4개)
  void _paintSparkle(Canvas canvas, Offset spot, double armLength, double opacity) {
    final path = Path();
    for (var index = 0; index < 8; index++) {
      final length = index.isOdd ? armLength * 0.22 : armLength;
      final angle = index / 8 * 2 * math.pi - math.pi / 2;
      final point = spot + Offset(math.cos(angle) * length, math.sin(angle) * length);
      index == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = palette.light.withValues(alpha: opacity.clamp(0.0, 1.0)));
  }

  @override
  bool shouldRepaint(GemLoadingPainter oldDelegate) => oldDelegate.palette != palette || oldDelegate.frame != frame;

  /// 보석 면 24개: 윗면 1 + 별 면 8 + 연 면 8 + 아래 면 16 (윗면 8각, 허리 16점, 아래 꼭짓점 1)
  static List<List<_Vec3>> _buildFaces() {
    const sides = 8;
    const girdleCount = sides * 2;
    final table = [
      for (var index = 0; index < sides; index++)
        (0.52 * math.cos(index / sides * 2 * math.pi), -0.5, 0.52 * math.sin(index / sides * 2 * math.pi)),
    ];
    final girdle = [
      for (var index = 0; index < girdleCount; index++)
        (
          math.cos((index - 1) / girdleCount * 2 * math.pi),
          -0.2,
          math.sin((index - 1) / girdleCount * 2 * math.pi),
        ),
    ];
    _Vec3 girdleAt(int index) => girdle[index % girdleCount];
    const culet = (0.0, 1.0, 0.0);

    return [
      table.reversed.toList(),
      for (var index = 0; index < sides; index++) ...[
        [table[index], girdleAt(2 * index + 2), table[(index + 1) % sides]],
        [girdleAt(2 * index + 2), girdleAt(2 * index + 1), girdleAt(2 * index + girdleCount), table[index]],
      ],
      for (var index = 0; index < girdleCount; index++) [girdleAt(index + 1), culet, girdle[index]],
    ];
  }
}

typedef _Vec3 = (double, double, double);

/// Y축 회전 > X축 기울임
_Vec3 _rotate(_Vec3 point, double yawRadians, double pitchRadians) {
  final (x0, y0, z0) = point;
  final yawCos = math.cos(yawRadians);
  final yawSin = math.sin(yawRadians);
  final x1 = x0 * yawCos + z0 * yawSin;
  final z1 = -x0 * yawSin + z0 * yawCos;
  final pitchCos = math.cos(pitchRadians);
  final pitchSin = math.sin(pitchRadians);
  return (x1, y0 * pitchCos - z1 * pitchSin, y0 * pitchSin + z1 * pitchCos);
}

_Vec3 _subtract(_Vec3 a, _Vec3 b) => (a.$1 - b.$1, a.$2 - b.$2, a.$3 - b.$3);

_Vec3 _cross(_Vec3 a, _Vec3 b) => (a.$2 * b.$3 - a.$3 * b.$2, a.$3 * b.$1 - a.$1 * b.$3, a.$1 * b.$2 - a.$2 * b.$1);

double _dot(_Vec3 a, _Vec3 b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

_Vec3 _normalize(_Vec3 vector) {
  final length = math.sqrt(_dot(vector, vector));
  return length == 0 ? vector : (vector.$1 / length, vector.$2 / length, vector.$3 / length);
}
