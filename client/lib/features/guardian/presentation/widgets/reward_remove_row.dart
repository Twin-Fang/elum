import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/settings_tile.dart';

/// 보상 고치기 화면 맨 아래 위험 줄: 별도 묶음 한 줄, 산호색 글자 `보상 없애기` (설정의 `회원탈퇴` 줄과 같은 모양)
/// 누르면 화면이 넘어가지 않고 확인 팝업만 떠서 `>` 를 그리지 않음. [onTap] null 이면 눌리지 않음, [isSaving] 이면 스피너
class RewardRemoveRow extends StatelessWidget {
  const RewardRemoveRow({super.key, required this.onTap, this.isSaving = false});

  final VoidCallback? onTap;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.space.buttonMarginH),
      child: SettingsGroup(
        children: [
          SettingsTile(
            label: context.l10n.rewardRemoveLabel,
            destructive: true,
            shouldShowChevron: false,
            loading: isSaving,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
