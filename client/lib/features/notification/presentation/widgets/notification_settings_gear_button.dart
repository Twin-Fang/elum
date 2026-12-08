import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/elum_circle_icon_button.dart';

/// 알림 화면 제목 줄 오른쪽의 톱니 버튼: 알림 설정으로 이동
class NotificationSettingsGearButton extends StatelessWidget {
  const NotificationSettingsGearButton({super.key});

  static const tapSize = ElumCircleIconButton.diameter;

  @override
  Widget build(BuildContext context) {
    return ElumCircleIconButton(
      iconAsset: AppAssets.iconSettings,
      semanticLabel: context.l10n.notificationSettingsTitle,
      onTap: () => context.push(Routes.guardianNotificationSettings),
    );
  }
}
