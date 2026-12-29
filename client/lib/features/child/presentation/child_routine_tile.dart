import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/haptics/child_haptics.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/kept_text.dart';
import '../../../core/widgets/routine_progress_ring.dart';
import '../../../core/l10n/content_locale.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../shared/models/routine.dart';
import '../../../app/elumi_routine_picture.dart';
import '../../../core/router/routes.dart';

/// 일과 한 줄 (Figma 356:5079): 첫 카드 그림 > 이름·보상 > 진행 링
///
/// 미완료는 회색 + 진행률 링, 전부 끝내면 민트 배경 + 채운 체크.
/// 탭하면 카드 상세로 들어간다.
class ChildRoutineTile extends StatelessWidget {
  const ChildRoutineTile({
    super.key,
    required this.routine,
    required this.progress,
  });

  final Routine routine;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final isDone = progress >= 1.0;

    return AppPressable(
      onTap: () {
        playChildHaptic(context, ChildHapticKind.tap);
        context.push(Routes.childRoutineDetail, extra: routine);
      },
      scaleDown: AppPressable.scaleCard,
      child: Container(
        // 그림(64)이 들어가는 높이. 큰 글자에서 내용이 더 높아지면 늘어난다
        constraints: BoxConstraints(minHeight: (ElumiRoutinePicture.size + space.sm * 2).h),
        // 그림은 판 안 12, 진행 링 우 16 (위아래: 이름이 여러 줄로 늘어도 가장자리에 붙지 않게)
        padding: EdgeInsets.fromLTRB(space.sm.w, space.sm, space.md.w, space.sm),
        decoration: BoxDecoration(
          color: isDone ? colors.childTileDone : colors.routineTileBg,
          borderRadius: BorderRadius.circular(space.cardRadius),
        ),
        child: Row(
          children: [
            ElumiRoutinePicture(routine: routine),
            SizedBox(width: space.sm.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ContentLocale(
                    language: routine.language,
                    // 큰 글자에서도 이름이 말줄임 없이 줄바꿈으로 다 보이게 (줄 수 제한 없음, 어절 단위로 꺾음)
                    child: KeptText(
                      routine.displayTitle,
                      // 시안 제목은 18/800이다.
                      style: context.typo.childDetailTitle.copyWith(
                        color: colors.chipLabel,
                      ),
                    ),
                  ),
                  // 목록에서부터 "다 하면 뭘 받는지"가 보인다.
                  // 들어가야 알 수 있으면 시작할 이유가 약해진다.
                  // 시안: `다하면`은 회색(#74757D), 보상은 검정 70% — 둘 다 16.
                  if (routine.hasReward) ...[
                    SizedBox(height: 10.h),
                    // 좁은 화면에서 `다하면` 옆이 모자라면 보상이 통째로 다음 줄로 (#1773)
                    Wrap(
                      spacing: space.xs,
                      children: [
                        Text(
                          context.l10n.childHomeRewardPrefix,
                          style: context.typo.body.copyWith(
                            color: colors.routineTileLabel,
                          ),
                        ),
                        ContentLocale(
                          language: routine.language,
                          child: KeptText(
                            routine.rewardDisplay,
                            style: context.typo.body.copyWith(
                              // 시안 검정 70% > 본문 색 토큰 70% (다크에서도 읽힘)
                              color: colors.textPrimary.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: space.xs),
            // 숫자 없이 채움만 (이룸이 화면은 그림이 먼저)
            RoutineProgressRing(progress: progress, isPercentVisible: false),
          ],
        ),
      ),
    );
  }
}
