import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_guide_panel.dart';
import '../../../../core/widgets/elum_guide_steps.dart';
import 'reward_fading_journey.dart';

/// `보상이 왜 필요한가요?` 안내 시트 띄우기 (보상 정하기 화면 도움말, #1550)
Future<void> showRewardWhySheet(BuildContext context) =>
    showElumGuideSheet<void>(context: context, builder: (_) => const RewardWhySheet());

/// 보상 안내 시트 (안내 뼈대, 배치안 B): 제목 > 한 줄 이유 > 줄이기 흐름 칸 > 주는 법 3단계 > 안심 한 줄 > `알겠어요`
/// ABA 보상 원리를 쉬운 말로: 바로(마친 뒤에만) · 작게 자주 · 칭찬을 함께 하며 점점 줄이기 > 목표는 스스로
class RewardWhySheet extends StatelessWidget {
  const RewardWhySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final space = context.space;
    return ElumGuidePanel(
      placement: ElumGuidePlacement.sheet,
      title: l10n.rewardWhyTitle,
      description: l10n.rewardWhyDescription,
      content: [
        const RewardFadingJourney(),
        SizedBox(height: space.md.h),
        ElumGuideSectionLabel(text: l10n.rewardWhyStepsTitle),
        ElumGuideStepRow(
          number: 1,
          pictureAsset: AppAssets.rewardWhyRightAway,
          title: l10n.rewardWhyStepRightAwayTitle,
          description: l10n.rewardWhyStepRightAwayBody,
        ),
        ElumGuideStepRow(
          number: 2,
          pictureAsset: AppAssets.rewardWhySmallOften,
          title: l10n.rewardWhyStepSmallTitle,
          description: l10n.rewardWhyStepSmallBody,
        ),
        ElumGuideStepRow(
          number: 3,
          pictureAsset: AppAssets.rewardWhyPraise,
          title: l10n.rewardWhyStepPraiseTitle,
          description: l10n.rewardWhyStepPraiseBody,
        ),
        SizedBox(height: space.xs.h),
        // 안 정해도 된다는 말은 맨 끝에 한 번 (되돌릴 수 있다고 먼저 말함, docs/08 ④)
        ElumGuideFeatureRow(iconAsset: AppAssets.iconCheck, title: l10n.rewardWhyOptionalNote),
      ],
      primaryAction: ElumGuideAction(label: l10n.rewardWhyConfirm, onTap: () => Navigator.of(context).pop()),
    );
  }
}
