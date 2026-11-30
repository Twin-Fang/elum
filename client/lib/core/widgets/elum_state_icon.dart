import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../theme/app_colors.dart';
import '../theme/theme_context_ext.dart';
import 'app_pop_in.dart';

/// 상태 4가지: 성공(민트 체크), 실패·주의(산호 느낌표), 안내(라벤더 i), 삭제(산호 휴지통, 팝업 전용)
enum ElumStateKind { success, failure, info, delete }

/// 평면 상태 아이콘 한 벌 (소유자 결정 2026-11-29, #1551): 앱의 체크·성공·실패 표시는 모두 여기로
/// 모양 2가지: 원판(꽉 찬 색 원 + 흰 기호: 팝업 머리, 다 한 일과, 완료 단계) / 판([ElumStateIcon.tile]: 연한 네모판 + 색 기호, 토스트 앞)
/// 20 크기 체크 칸은 이 부품이 아니라 [ElumCheckCircle]
class ElumStateIcon extends StatelessWidget {
  const ElumStateIcon({
    super.key,
    required this.kind,
    this.size = discDefaultSize,
    this.isPoppingIn = false,
    this.discColor,
    this.glyphColor,
  }) : isTile = false;

  const ElumStateIcon.success({
    Key? key,
    double size = discDefaultSize,
    bool isPoppingIn = false,
    Color? discColor,
    Color? glyphColor,
  }) : this(
         key: key,
         kind: ElumStateKind.success,
         size: size,
         isPoppingIn: isPoppingIn,
         discColor: discColor,
         glyphColor: glyphColor,
       );

  /// 토스트 앞 판: 연한 상태색 네모판 38 · 모서리 10 + 진한 상태색 기호 18
  const ElumStateIcon.tile({super.key, required this.kind, this.isPoppingIn = false})
    : size = tileSize,
      isTile = true,
      discColor = null,
      glyphColor = null;

  final ElumStateKind kind;

  /// 한 변 (설계 단위, 안에서 .w 적용)
  final double size;

  /// 등장 때 한 번 톡 튐 (동작 줄이기면 끝 모습만)
  final bool isPoppingIn;

  /// 판 모양인지 (아니면 원판)
  final bool isTile;

  /// 원판 색 덮어쓰기 (없으면 상태색. 일과 만들기 완료 단계는 진한 회색 원)
  final Color? discColor;

  /// 원판 위 기호 색 덮어쓰기 (없으면 흰색. 보호자 홈 다 한 일과는 타일 바탕색으로 뚫은 모양)
  final Color? glyphColor;

  /// 원판 기본 지름 (팝업 머리 40)
  static const discDefaultSize = 40.0;

  /// 토스트 앞 판 한 변, 모서리, 기호 크기
  static const tileSize = 38.0;
  static const _tileRadius = 10.0;
  static const _tileGlyphSize = 18.0;

  /// 판 바탕: 상태색을 흰 바탕에 옅게 섞음 (성공은 기존 연한 민트 토큰 그대로)
  static const _tileTintAlpha = 0.14;

  // 원판 안 기호 크기 (지름 대비): 체크 21.82×16.26 / 40 (Figma 726:4882), 휴지통·느낌표 22 / 40 (Figma 931:4877, 1045:5212)
  static const _discCheckWidthRatio = 21.82 / 40;
  static const _discCheckHeightRatio = 16.26 / 40;
  static const _discGlyphRatio = 22 / 40;

  /// 원판 상태색: 성공 민트, 실패·삭제 산호 빨강, 안내 라벤더
  static Color discColorOf(ElumStateKind kind, AppColors colors) => switch (kind) {
    ElumStateKind.success => colors.routineRingProgress,
    ElumStateKind.failure || ElumStateKind.delete => colors.dialogDanger,
    ElumStateKind.info => colors.catSelectedBorder,
  };

  /// 판 기호 색 (판 바탕은 이 색을 옅게): 성공 진한 민트, 실패·삭제 산호 빨강, 안내 라벤더
  static Color tileGlyphColorOf(ElumStateKind kind, AppColors colors) => switch (kind) {
    ElumStateKind.success => colors.infoHighlightMintAccent,
    ElumStateKind.failure || ElumStateKind.delete => colors.danger,
    ElumStateKind.info => colors.catSelectedBorder,
  };

  static Color _tileFillOf(ElumStateKind kind, AppColors colors) => kind == ElumStateKind.success
      ? colors.infoHighlightMintFill
      : Color.alphaBlend(tileGlyphColorOf(kind, colors).withValues(alpha: _tileTintAlpha), colors.surface);

  @override
  Widget build(BuildContext context) {
    final icon = isTile ? _buildTile(context.colors) : _buildDisc(context.colors);
    return isPoppingIn ? AppPopIn(child: icon) : icon;
  }

  /// 원판: 꽉 찬 상태색 원 + 가운데 흰 기호
  Widget _buildDisc(AppColors colors) {
    final side = size.w;
    final color = glyphColor ?? colors.surface;
    final glyph = kind == ElumStateKind.success
        ? _svgGlyph(AppAssets.childCheckMark, side * _discCheckWidthRatio, side * _discCheckHeightRatio, color)
        : _glyph(side * _discGlyphRatio, color);
    return SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: discColor ?? discColorOf(kind, colors)),
        child: Center(child: glyph),
      ),
    );
  }

  /// 판: 연한 네모판 + 진한 기호 (기존 보내기 토스트 체크 판과 같은 모양)
  Widget _buildTile(AppColors colors) {
    final glyphSide = _tileGlyphSize.w;
    final color = tileGlyphColorOf(kind, colors);
    final glyph = kind == ElumStateKind.success
        ? _svgGlyph(AppAssets.iconCheck, glyphSide, glyphSide, color)
        : _glyph(glyphSide, color);
    return ClipRRect(
      borderRadius: BorderRadius.circular(_tileRadius.r),
      child: SizedBox.square(
        dimension: size.w,
        child: ColoredBox(color: _tileFillOf(kind, colors), child: Center(child: glyph)),
      ),
    );
  }

  /// 체크 외 기호 (한 변 [side]): 휴지통 에셋, 느낌표, i
  Widget _glyph(double side, Color color) => switch (kind) {
    ElumStateKind.delete => _svgGlyph(AppAssets.iconTrash, side, side, color),
    ElumStateKind.failure || ElumStateKind.info => CustomPaint(
      size: Size.square(side),
      painter: _StateMarkPainter(isDotOnTop: kind == ElumStateKind.info, color: color),
    ),
    ElumStateKind.success => _svgGlyph(AppAssets.iconCheck, side, side, color),
  };

  static Widget _svgGlyph(String asset, double width, double height, Color color) => SvgPicture.asset(
    asset,
    width: width,
    height: height,
    excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// 느낌표(점 아래) / i(점 위): 둥근 막대 + 점. 비율은 팝업 주의 아이콘 원본(Figma 1045:5212) 그대로
class _StateMarkPainter extends CustomPainter {
  const _StateMarkPainter({required this.isDotOnTop, required this.color});

  final bool isDotOnTop;
  final Color color;

  // 기호 높이 22 기준: 막대 폭 4 · 길이 16, 점 반지름 2 (막대와 점 사이 2)
  static const _unit = 22.0;
  static const _barWidth = 4.0;
  static const _barLength = 16.0;
  static const _dotRadius = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _unit;
    final paint = Paint()..color = color;
    final centerX = size.width / 2;
    final barTop = isDotOnTop ? (_unit - _barLength) * scale : 0.0;
    final dotCenterY = isDotOnTop ? _dotRadius * scale : (_unit - _dotRadius) * scale;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - _barWidth / 2 * scale, barTop, _barWidth * scale, _barLength * scale),
        Radius.circular(_barWidth / 2 * scale),
      ),
      paint,
    );
    canvas.drawCircle(Offset(centerX, dotCenterY), _dotRadius * scale, paint);
  }

  @override
  bool shouldRepaint(_StateMarkPainter oldDelegate) =>
      oldDelegate.isDotOnTop != isDotOnTop || oldDelegate.color != color;
}
