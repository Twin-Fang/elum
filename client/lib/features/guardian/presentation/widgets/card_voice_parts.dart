import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/haptics/tap_haptics.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/elum_spinner.dart';

export 'card_voice_level_bars.dart';

/// 올리는 중 표시
class CardVoiceSpinner extends StatelessWidget {
  const CardVoiceSpinner({super.key});

  @override
  Widget build(BuildContext context) =>
      ElumSpinner(size: 20.w, strokeWidth: 2, color: context.colors.textPrimary);
}

/// 녹음 칸 바탕: 흰 판 · 모서리 20 · 테두리 (녹음 중이면 민트 선)
class CardVoiceFrame extends StatelessWidget {
  const CardVoiceFrame({super.key, required this.minHeight, required this.isLive, required this.child});

  final double minHeight;

  /// 녹음 중: 민트 테두리
  final bool isLive;
  final Widget child;

  static const _paddingH = 14.0;
  static const _paddingV = 10.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.standard,
      constraints: BoxConstraints(minHeight: minHeight),
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: _paddingH.w, vertical: _paddingV.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.space.fieldRadius.r),
        border: Border.all(color: isLive ? colors.voiceLiveBorder : colors.border, width: isLive ? 1.5 : 1),
      ),
      // 낭독기가 칸 내용이 바뀔 때마다 바로 읽음
      child: Semantics(liveRegion: true, child: child),
    );
  }
}

/// 칸 앞 동그라미 (연한 민트 판 + 민트 그림 또는 [child])
class CardVoiceLeadingBadge extends StatelessWidget {
  const CardVoiceLeadingBadge({super.key, this.iconAsset, this.child});

  final String? iconAsset;
  final Widget? child;

  static const size = 40.0;
  static const _iconSize = 18.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final iconAsset = this.iconAsset;
    return Container(
      width: size.w,
      height: size.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.voiceLiveFill, shape: BoxShape.circle),
      child: child ??
          (iconAsset == null
              ? null
              : SvgPicture.asset(
                  iconAsset,
                  width: _iconSize.w,
                  height: _iconSize.w,
                  excludeFromSemantics: true,
                  colorFilter: ColorFilter.mode(colors.voiceLiveAccent, BlendMode.srcIn),
                )),
    );
  }
}

/// 남색 동그라미 버튼 (녹음 · 멈추기 · 듣기). [progress] 가 있으면 둘레에 민트 고리 (15초까지 찬 정도)
class CardVoiceRoundButton extends StatelessWidget {
  const CardVoiceRoundButton({
    super.key,
    required this.iconAsset,
    required this.semanticLabel,
    required this.onTap,
    this.progress,
  });

  final String iconAsset;
  final String semanticLabel;
  final VoidCallback? onTap;

  /// 0~1. null 이면 고리 없음
  final double? progress;

  static const size = 44.0;
  static const _iconSize = 18.0;
  static const _ringWidth = 3.0;

  /// 고리가 버튼 밖으로 나오는 폭
  static const _ringGap = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = this.progress;
    final button = Container(
      width: size.w,
      height: size.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.textPrimary, shape: BoxShape.circle),
      child: SvgPicture.asset(
        iconAsset,
        width: _iconSize.w,
        height: _iconSize.w,
        excludeFromSemantics: true,
        colorFilter: ColorFilter.mode(colors.surface, BlendMode.srcIn),
      ),
    );
    final outer = (size + _ringGap * 2).w;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: AppPressable(
        onTap: withTapHaptic(onTap),
        child: SizedBox(
          width: outer,
          height: outer,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (progress != null)
                // 초가 바뀔 때 고리가 부드럽게 이어 참 (동작 줄이기면 바로)
                TweenAnimationBuilder<double>(
                  tween: Tween(end: progress.clamp(0.0, 1.0)),
                  duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.ambient,
                  curve: AppMotion.standard,
                  builder: (context, value, _) => CustomPaint(
                    size: Size.square(outer),
                    painter: _RingPainter(
                      progress: value,
                      trackColor: colors.voiceLiveFill,
                      color: colors.voiceLiveAccent,
                      strokeWidth: _ringWidth,
                    ),
                  ),
                ),
              button,
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.trackColor, required this.color, required this.strokeWidth});

  final double progress;
  final Color trackColor;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, paint..color = trackColor);
    // 12시에서 시계 방향
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * progress, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.color != color;
}

/// 글자 버튼 (`다시 녹음` · `지우기`): 누름 영역 48, 판 없이 글자만
class CardVoiceTextButton extends StatelessWidget {
  const CardVoiceTextButton({super.key, required this.label, required this.onTap, this.isSubtle = false});

  final String label;
  final VoidCallback? onTap;

  /// 덜 중요한 행동 (지우기): 보조 글자색
  final bool isSubtle;

  static const _paddingH = 8.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      child: AppPressable(
        onTap: withTapHaptic(onTap),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: _paddingH.w),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: context.typo.editChipLabel.copyWith(
                  color: isSubtle ? colors.textSecondary : colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
