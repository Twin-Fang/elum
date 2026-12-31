import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'child_routine_detail_screen.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_pressable.dart';

/// 88×88 체크 버튼 + 체크 순간 터지는 컨페티.
///
/// 체크 전에는 테두리만, 체크 후에는 채워진다. 체크는 한 번, 해제는 1초 꾹 (#1869)
/// 부모가 [confettiController]로 `play()`를 호출하면 버튼 중심에서 색종이가
/// 사방으로 터진다 — 발동 조건(미체크→체크·동작 줄이기 존중)은 부모가 판단한다.
class ChildRoutineCheckButton extends StatelessWidget {
  const ChildRoutineCheckButton({
    super.key,
    required this.cardId,
    required this.isChecked,
    required this.confettiController,
    required this.onTap,
    this.sizeScale = 1.0,
  });

  /// 기본 크기(88) 대비 배율. 태블릿 카드 안에서 키운다 (폰은 1)
  final double sizeScale;

  /// 지금 버튼이 가리키는 카드. 누르는 중에 바뀌면 그 누름을 버림
  final String cardId;

  final bool isChecked;
  final ConfettiController confettiController;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size =
        ChildRoutineDetailScreen.checkButtonSize.w.clamp(
          ChildRoutineDetailScreen.minTouchTarget,
          double.infinity,
        ) *
        sizeScale;

    // 색종이가 버튼 중심에서 사방으로 뿜어져 나오도록 겹쳐 놓는다.
    // ConfettiWidget은 자식(버튼)이 놓인 지점을 방출 원점으로 삼는다.
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ConfettiWidget(
          confettiController: confettiController,
          // 한 방향이 아니라 원점에서 사방으로 터지는 '폭죽' 형태
          blastDirectionality: BlastDirectionality.explosive,
          // 아동 화면이라 과하지 않게. 짧게 팍 터지고 사라진다.
          emissionFrequency: 0,
          numberOfParticles: 18,
          maxBlastForce: 18,
          minBlastForce: 8,
          gravity: 0.25,
          shouldLoop: false,
          colors: colors.confetti,
        ),
        // 그림(체크 표시)뿐인 버튼: 낭독 이름·켜짐 상태·해제 동작은 _HoldToUndo 가 알림
        _HoldToUndo(
          cardId: cardId,
          isChecked: isChecked,
          onTap: onTap,
          ringSize: size,
          child: AnimatedContainer(
            // 아동 화면은 300ms 이상으로 둔다 (docs/motion.md)
            duration: AppMotion.normal,
            curve: AppMotion.standard,
            // 원형 버튼이라 가로세로 모두 .w. 좁은 기기에서 줄어들어도
            // 아동 모드 최소 터치 타겟(64) 아래로는 내려가지 않게 막는다.
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isChecked ? colors.checkDone : Colors.transparent,
              // 완료되면 채움만 남긴다 — 회색 테두리가 남으면 덜 끝난 느낌을 준다
              // (Figma 309:3682)
              border: isChecked
                  ? null
                  : Border.all(
                      color: colors.checkPending,
                      width: 8.w * sizeScale,
                    ),
              // 채워진 뒤에만 그림자가 붙는다 (시안 `309:3682` — 0 2 5 · 5%).
              // 카드가 쓰는 것과 같은 그림자다.
              boxShadow: isChecked
                  ? [
                      BoxShadow(
                        color: colors.glassShadow,
                        blurRadius: 5.w,
                        offset: Offset(0, 2.h),
                      ),
                    ]
                  : null,
            ),
            // **`Icons.check_rounded`가 아니다.** 그건 획이 가늘어 시안과 나란히
            // 놓으면 진한 픽셀이 607 대 212로 벌어진다. 시안(`993:4331`)은
            // 48×35.76이고 88 상자 한가운데에 온다.
            child: Center(
              child: SvgPicture.asset(
                AppAssets.childCheckMark,
                width: 48.w * sizeScale,
                height: 35.76.w * sizeScale,
                colorFilter: ColorFilter.mode(
                  isChecked ? colors.surface : colors.checkPending,
                  BlendMode.srcIn,
                ),
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 누름 처리: 체크 전 한 번 누름 > 체크, 체크 후 1초 꾹 > 해제 (떼면 취소, 테두리가 차오름)
class _HoldToUndo extends StatefulWidget {
  const _HoldToUndo({
    required this.cardId,
    required this.isChecked,
    required this.onTap,
    required this.ringSize,
    required this.child,
  });

  final String cardId;
  final bool isChecked;
  final VoidCallback onTap;
  final double ringSize;
  final Widget child;

  @override
  State<_HoldToUndo> createState() => _HoldToUndoState();
}

class _HoldToUndoState extends State<_HoldToUndo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold =
      AnimationController(vsync: this, duration: AppMotion.holdToUndo)
        ..addStatusListener((status) {
          if (status != AnimationStatus.completed) return;
          _isPressSpent = true;
          _hold.reset();
          widget.onTap();
        });

  /// 이번 누름을 더 쓰지 않는지: 이미 풀었거나, 누르는 중에 카드·체크 상태가 바뀜
  bool _isPressSpent = false;

  /// 누르는 중인지 (눌림 크기 표시)
  bool _isPressed = false;

  @override
  void didUpdateWidget(_HoldToUndo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cardId == widget.cardId &&
        oldWidget.isChecked == widget.isChecked) {
      return;
    }
    // 다른 카드가 대신 눌리지 않게 (카드를 넘기는 중에도 버튼은 그대로 있음)
    _isPressSpent = true;
    _hold.reset();
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    _isPressSpent = false;
    setState(() => _isPressed = true);
    if (widget.isChecked) _hold.forward(from: 0);
  }

  void _onTapUp(TapUpDetails _) {
    _release();
    if (!_isPressSpent && !widget.isChecked) widget.onTap();
  }

  void _release() {
    _hold.reset();
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ringSize = widget.ringSize + 14.w;
    // 화면 낭독기: 체크는 두 번 탭, 해제는 길게 누르기 또는 동작 메뉴
    return Semantics(
      container: true,
      button: true,
      checked: widget.isChecked,
      label: context.l10n.childDetailCheckLabel,
      onTap: widget.isChecked ? null : widget.onTap,
      onLongPress: widget.isChecked ? widget.onTap : null,
      customSemanticsActions: widget.isChecked
          ? {
              CustomSemanticsAction(
                label: context.l10n.childDetailUncheckAction,
              ): widget.onTap,
            }
          : null,
      child: GestureDetector(
        key: ChildRoutineDetailScreen.checkButtonKey,
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _release,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            AnimatedScale(
              scale: _isPressed && !AppMotion.isReducedMotionOf(context)
                  ? AppPressable.scaleButton
                  : 1,
              duration: AppMotion.instant,
              child: widget.child,
            ),
            // 누르는 동안 차오르는 테두리 (버튼 밖에 겹쳐 자리를 차지하지 않음)
            Positioned(
              left: (widget.ringSize - ringSize) / 2,
              top: (widget.ringSize - ringSize) / 2,
              width: ringSize,
              height: ringSize,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _hold,
                  builder: (context, _) => CustomPaint(
                    painter: _HoldRingPainter(
                      progress: _hold.value,
                      strokeWidth: 6.w,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 누른 시간만큼 위에서부터 차오르는 원 테두리
class _HoldRingPainter extends CustomPainter {
  const _HoldRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
  });

  final double progress;
  final double strokeWidth;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;
    canvas.drawArc(
      (Offset.zero & size).deflate(strokeWidth / 2),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_HoldRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
