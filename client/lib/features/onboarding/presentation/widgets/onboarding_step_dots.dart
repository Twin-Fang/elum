import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../domain/onboarding_step.dart';

/// 온보딩 단계 점: 지난 단계 채움, 지금 단계 긴 알약(들어올 때 늘어남), 남은 단계 빈 점 (#1535)
/// 뒤로가기 줄 가운데에 놓임 (ElumScaffold.headerCenter). 낭독기는 `6단계 중 n단계` 한 번만 읽음
class OnboardingStepDots extends StatelessWidget {
  const OnboardingStepDots({super.key, required this.step});

  final OnboardingStep step;

  /// 점 지름 · 지금 단계 알약 폭 · 점 사이 (시안 없음, 뒤로가기 아이콘 24 줄에 맞춘 크기)
  static const _dotExtent = 8.0;
  static const _currentDotWidth = 24.0;
  static const _dotGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isReducedMotion = AppMotion.isReducedMotionOf(context);
    return Semantics(
      container: true,
      label: context.l10n.onboardingStepLabel(
        step.number,
        OnboardingStep.count,
      ),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final dotStep in OnboardingStep.values) ...[
              if (dotStep.index > 0) SizedBox(width: _dotGap.w),
              if (dotStep == step)
                // 지금 단계: 점 > 알약으로 늘어나 "여기로 왔다"를 보여 줌 (동작 줄이기면 바로 알약)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: isReducedMotion ? 1 : 0, end: 1),
                  duration: AppMotion.normal,
                  curve: AppMotion.decelerate,
                  builder: (context, progress, _) => _dot(
                    width:
                        _dotExtent + (_currentDotWidth - _dotExtent) * progress,
                    color: colors.checkDone,
                  ),
                )
              else
                _dot(
                  width: _dotExtent,
                  color: dotStep.index < step.index
                      ? colors.checkDone
                      : colors.pinDotEmpty,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dot({required double width, required Color color}) => Container(
    width: width.w,
    height: _dotExtent.w,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(_dotExtent.w),
    ),
  );
}
