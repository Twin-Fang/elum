import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_back_button.dart';
import '../../../../core/widgets/elum_circle_icon_button.dart';

/// 뒤로가기 + 홈 + 오른쪽 `?` · 임시저장. 모두 상단 원형 버튼
class RoutineFlowTopBar extends StatelessWidget {
  const RoutineFlowTopBar({
    super.key,
    this.onBack,
    this.onHome,
    required this.showDraft,
    required this.onDraft,
    this.onHelp,
  });

  final VoidCallback? onBack;

  /// 오른쪽 `임시저장`. 홈과 같은 확인을 거친다.
  final bool showDraft;
  final VoidCallback onDraft;

  /// 홈도 나가는 길이다 — 뒤로가기와 같은 확인을 거친다. null 이면 홈 없음 (카드 확인: 임시저장과 같은 길이라 하나만)
  final VoidCallback? onHome;

  /// 오른쪽 `?` (카드 검토: 사용법 다시 보기, 일과 입력: 쓰는 요령 시트). null 이면 그리지 않는다
  final VoidCallback? onHelp;

  /// 안전 영역 > 원형 버튼 (중심이 하위 화면 뒤로가기와 같은 y)
  static const _top = 4.0;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final gap = SizedBox(width: space.xs.w);
    return Padding(
      padding: EdgeInsets.fromLTRB(space.screenH.w, _top.h, space.screenH.w, 0),
      child: Row(
        children: [
          if (onBack != null) ElumBackButton(onTap: onBack) else SizedBox(width: ElumBackButton.boxSize.w),
          if (onHome case final onHome?) ...[
            gap,
            ElumCircleIconButton(
              iconAsset: AppAssets.iconHome,
              semanticLabel: context.l10n.routineFlowHomeLabel,
              onTap: onHome,
            ),
          ],
          const Spacer(),
          if (onHelp case final onHelp?)
            ElumCircleIconButton(
              iconAsset: AppAssets.iconQuestionCircle,
              iconSize: 20,
              semanticLabel: context.l10n.coachHelpLabel,
              onTap: onHelp,
            ),
          if (showDraft) ...[
            gap,
            ElumCircleIconButton(
              iconAsset: AppAssets.iconDraftSave,
              iconSize: 20,
              semanticLabel: context.l10n.routineFlowDraftLabel,
              onTap: onDraft,
            ),
          ],
        ],
      ),
    );
  }
}
