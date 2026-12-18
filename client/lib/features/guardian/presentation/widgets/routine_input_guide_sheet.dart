import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_bottom_sheet.dart';
import '../../../../core/widgets/elum_info_card.dart';
import '../../../../core/widgets/elum_sheet_frame.dart';
import '../../domain/guide_tip.dart';
import 'guide_tip_card.dart';

/// 일과 입력 머리 `?` 시트: 쓰는 요령 안내 글 두 편 (GuideTipPlacement.routineInput 후보 그대로)
/// 닫은 팁도 늘 보임 (화면 안 팁 카드 대신 여기서 언제든 다시 읽음). 누르면 시트 닫고 앱 안 읽기 화면
class RoutineInputGuideSheet extends StatelessWidget {
  const RoutineInputGuideSheet({super.key});

  static Future<void> show(BuildContext context) => showElumSheet<void>(
    context: context,
    builder: (_) => const RoutineInputGuideSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final space = context.space;
    final tips = GuideTipPlacement.routineInput.candidates;
    return ElumSheetFrame(
      title: l10n.routineInputGuideTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, tip) in tips.indexed) ...[
            if (index > 0) SizedBox(height: space.sm),
            ElumInfoCard(
              illustrationAsset: GuideTipSlot.illustrationAssetOf(tip),
              title: GuideTipSlot.titleOf(tip, l10n),
              body: GuideTipSlot.bodyOf(tip, l10n),
              actionLabel: l10n.guideTipReadAction,
              onAction: () => _openArticle(context, tip),
              onTap: () => _openArticle(context, tip),
            ),
          ],
        ],
      ),
    );
  }

  // 시트 닫기 > 읽기 화면 (실패 화면·코드 E-GUIDE-LINK 는 읽기 화면 몫)
  void _openArticle(BuildContext context, GuideTip tip) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(Routes.guardianGuideArticleOf(tip.slug));
  }
}
