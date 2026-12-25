import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';

/// 이룸이 화면 진행 표시: 다 하면 `다 했어요!` 알약, 하는 중엔 점, 점이 너무 많으면 `2 / 12`
/// 숫자보다 점이 먼저 (설계 원칙 ③). 묶음 상자(일과 수)와 휴대폰 카드 화면(카드 수)이 같이 씀
class ChildProgressMarks extends StatelessWidget {
  const ChildProgressMarks({super.key, required this.doneCount, required this.total});

  final int doneCount;
  final int total;

  /// 점으로 보일 최대 개수
  static const _maximumDotCount = 8;

  @override
  Widget build(BuildContext context) {
    if (doneCount >= total) {
      return _ProgressPill(text: context.l10n.childHomeGroupAllDone, isAllDone: true);
    }
    if (total > _maximumDotCount) {
      return _ProgressPill(text: context.l10n.childHomeGroupProgress(doneCount, total), isAllDone: false);
    }
    return _ProgressDots(doneCount: doneCount, total: total);
  }
}

/// 진행 알약 (`2 / 4`, 다 하면 민트)
class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.text, required this.isAllDone});

  final String text;
  final bool isAllDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: space.sm,
        vertical: space.xs / 2,
      ),
      decoration: BoxDecoration(
        color: isAllDone ? colors.childTileDone : colors.routineTileBg,
        borderRadius: BorderRadius.circular(space.cardRadius),
      ),
      child: Text(
        text,
        style: context.typo.caption.copyWith(
          color: isAllDone ? colors.chipLabel : colors.routineTileLabel,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// 진행 점 (끝낸 것은 민트, 남은 것은 회색)
class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.doneCount, required this.total});

  final int doneCount;
  final int total;

  /// 점 지름 · 점 사이 (393 기준)
  static const _dotSize = 12.0;
  static const _dotGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < total; index++) ...[
          if (index > 0) SizedBox(width: _dotGap.w),
          AnimatedContainer(
            // 아동 화면 전환은 300ms 이상
            duration: AppMotion.normal,
            curve: AppMotion.standard,
            width: _dotSize.w,
            height: _dotSize.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: index < doneCount
                  ? colors.routineRingProgress
                  : colors.routineRingTrack,
            ),
          ),
        ],
      ],
    );
  }
}
