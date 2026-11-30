import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_back_button.dart';
import 'coach_help_button.dart';
import 'top_bar_icon_button.dart';

/// 뒤로가기 + 홈 (Figma x=24 / x=72, y=87) + 오른쪽 `?` · 임시저장. 누름 영역은 모두 40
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

  /// 뒤로 · 홈 그림 한 변 (시안 24)
  static const _navGlyphSize = 24.0;

  /// 뒤로 > 홈 그림 사이 (시안 x=24 > x=74, 그림 끝 48 에서 26)
  static const _backToHomeGlyphGap = 26.0;

  /// 오른쪽 끝 그림 여백 (시안 그림 끝에서 화면 끝까지 18)
  static const _trailingGlyphInset = 18.0;

  /// `?` > 임시저장 그림 사이
  static const _helpToDraftGlyphGap = 20.0;

  @override
  Widget build(BuildContext context) {
    final inset = TopBarIconButton.touchInset;
    // 누름 영역 40 은 그림 둘레 [inset] 만큼 넓음 > 그 폭만큼 바깥 여백을 줄여 그림 자리는 시안 그대로
    final glyphInsetOf20 = (TopBarIconButton.touchSize - TopBarIconButton.defaultGlyphSize) / 2;
    return Padding(
      // 시안(262:4766)은 아이콘(24)이 안전영역 안 16 에서 시작하고 아래 12 를 더 둔다
      padding: EdgeInsets.only(
        left: context.space.screenH - inset.w,
        top: (16 - inset).h,
        bottom: (12 - inset).h,
      ),
      child: Row(
        children: [
          if (onBack != null)
            // 공통 뒤로가기 (누름 상자 40 = 자리 그대로라 가장자리까지 눌림)
            ElumBackButton(onTap: onBack
            )
          else
            SizedBox(width: TopBarIconButton.touchSize.w),
          if (onHome case final onHome?) ...[
            SizedBox(width: (_backToHomeGlyphGap - inset * 2).w),
            TopBarIconButton(
              iconAsset: AppAssets.iconHome,
              semanticLabel: context.l10n.routineFlowHomeLabel,
              onTap: onHome,
              glyphSize: _navGlyphSize,
              isTinted: false,
            ),
          ],
          if (onHelp != null || showDraft) const Spacer(),
          if (onHelp != null) ...[
            CoachHelpButton(onTap: onHelp!),
            if (showDraft) SizedBox(width: (_helpToDraftGlyphGap - glyphInsetOf20 * 2).w),
          ],
          if (showDraft)
            TopBarIconButton(
              iconAsset: AppAssets.iconDraftSave,
              semanticLabel: context.l10n.routineFlowDraftLabel,
              onTap: onDraft,
            ),
          if (onHelp != null || showDraft) SizedBox(width: (_trailingGlyphInset - glyphInsetOf20).w),
        ],
      ),
    );
  }
}
