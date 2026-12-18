import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import '../theme/theme_context_ext.dart';
import 'app_animated_fraction.dart';
import 'elum_state_icon.dart';

/// 일과 진행률 링 (Figma 356:4688 / 356:5079 — 40×40, stroke 4).
///
/// 보호자 홈과 아이 홈의 일과 타일이 함께 쓴다.
/// - 진행 중: 트랙(#C9D6D4) 위에 진행분(#55CFBA)을 그리고 가운데 `NN%` (이룸이 홈은 숫자 없이)
/// - 100%: 링 대신 채워진 민트 체크 원 [ElumStateIcon] (Figma `채크_라운드` 726:4882)
/// - 등장: 진행분은 0에서 차오르며 숫자도 함께 셈. 체크 원은 진행 중에서 바뀌는 순간에만 톡 튐
///   (처음부터 다 한 일과, 목록 다시 그리기는 튀지 않음 · 동작 줄이기면 바로 끝 모습)
class RoutineProgressRing extends StatefulWidget {
  const RoutineProgressRing({
    super.key,
    required this.progress,
    this.doneCheckColor,
    this.isPercentVisible = true,
  });

  /// 0.0 ~ 1.0. 범위 밖 값이 와도 화면이 깨지지 않게 내부에서 자른다.
  final double progress;

  /// 완료 체크 색. 없으면 흰색(이룸이 홈 `1197:6810`). 보호자 홈 `931:3896`은 타일 바탕색 `#EEE9E6`
  final Color? doneCheckColor;

  /// 가운데 `NN%` 를 보일지. 이룸이 홈은 숫자 없이 채움만 (글자를 못 읽어도 뜻이 통하게)
  final bool isPercentVisible;

  /// Figma 실측 — 링 지름 40, 두께 4
  static const _size = 40.0;
  static const _stroke = 4.0;

  @override
  State<RoutineProgressRing> createState() => _RoutineProgressRingState();
}

class _RoutineProgressRingState extends State<RoutineProgressRing> {
  /// 이 링이 떠 있는 동안 진행 중 > 다 함으로 바뀌었는지 (그때만 튐)
  bool _hasJustFinished = false;

  static bool _isDoneValue(double progress) => progress.clamp(0.0, 1.0) >= 1.0;

  @override
  void didUpdateWidget(RoutineProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isDoneValue(oldWidget.progress) && _isDoneValue(widget.progress)) {
      _hasJustFinished = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final clampedProgress = widget.progress.clamp(0.0, 1.0);
    final isDone = clampedProgress >= 1.0;
    final percent = (clampedProgress * 100).round();

    // 낭독 이름 (진행 중 `N% 했어요`, 다 함 `다 했어요`). 다 한 링은 그림뿐이라 이름이 없으면 아무것도 안 읽힌다
    return Semantics(
      label: isDone
          ? context.l10n.routineProgressRingDoneLabel
          : context.l10n.routineProgressRingPercentLabel(percent),
      child: ExcludeSemantics(
        child: _buildRing(context, clampedProgress, isDone),
      ),
    );
  }

  Widget _buildRing(
    BuildContext context,
    double clampedProgress,
    bool isDone,
  ) {
    // 원형이라 가로세로 모두 .w — 화면비가 달라도 원은 원이어야 한다
    return SizedBox(
      width: RoutineProgressRing._size.w,
      height: RoutineProgressRing._size.w,
      child: isDone
          ? ElumStateIcon.success(
              size: RoutineProgressRing._size,
              isPoppingIn: _hasJustFinished,
              glyphColor: widget.doneCheckColor,
            )
          : AppAnimatedFraction(
              value: clampedProgress,
              builder: (context, fraction) => _progressRing(context, fraction),
            ),
    );
  }

  /// 진행 중: 트랙 + 진행 호 + 가운데 `NN%` ([RoutineProgressRing.isPercentVisible] 일 때, 차오르는 비율 [fraction] 기준)
  Widget _progressRing(BuildContext context, double fraction) {
    final colors = context.colors;
    return CustomPaint(
      painter: _RingPainter(
        progress: fraction,
        track: colors.routineRingTrack,
        fill: colors.routineRingProgress,
        strokeWidth: RoutineProgressRing._stroke.w,
      ),
      child: !widget.isPercentVisible
          ? null
          : Center(
              // 글자가 커져도 `25`/`%` 로 쪼개지지 않게 한 덩어리로 줄여 담는다.
              // 링 안쪽 지름이 고정이라 키울 자리가 없다.
              child: Padding(
                padding: EdgeInsets.all(RoutineProgressRing._stroke.w),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${(fraction * 100).round()}%',
                    maxLines: 1,
                    softWrap: false,
                    style: context.typo.ringPercent.copyWith(
                      color: colors.routineRingProgress,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// 트랙 원 + 진행 호. 12시 방향에서 시계 방향으로 채운다.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.fill,
    required this.strokeWidth,
  });

  final double progress;
  final Color track;
  final Color fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth) / 2;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = track;
    canvas.drawCircle(center, radius, trackPaint);

    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = fill;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.track != track ||
      oldDelegate.fill != fill;
}
