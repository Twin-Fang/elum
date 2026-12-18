import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/settings_switch_tile.dart';
import '../../../../core/widgets/show_failure.dart';
import '../../../credit/application/credit_costs.dart';
import '../../../credit/domain/credit_period_unit.dart';
import '../../application/notification_settings_controller.dart';
import '../../domain/notification_settings.dart';

/// 알림 설정 스위치 묶음 2개: 모든 알림 받기 카드 + 종류별 카드 (시안 1732:8563, 자동 알림 3줄 #1275)
class NotificationSettingRows extends ConsumerWidget {
  const NotificationSettingRows({
    super.key,
    required this.settings,
  });

  final NotificationSettings settings;

  /// 스위치 하나 > 저장, 실패하면 팝업 (값은 컨트롤러가 되돌림)
  Future<void> _onSettingToggled(
    BuildContext context,
    WidgetRef ref,
    NotificationSettingField field,
    bool isOn,
  ) async {
    final error = await ref
        .read(notificationSettingsControllerProvider.notifier)
        .toggle(field, isOn);
    if (error == null || !context.mounted) return;
    await showFailure(
      context,
      error,
      fallback: context.l10n.notificationSettingSaveFailed,
      fallbackCode: 'E-NOTIF-SETTING',
    );
  }

  Widget _buildSwitchTile(
    BuildContext context,
    WidgetRef ref,
    NotificationSettingField field,
  ) =>
      SettingsSwitchTile(
        isInCard: true,
        label: _labelOf(context.l10n, field, ref.watch(creditPeriodUnitProvider)),
        value: settings.valueOf(field),
        onChanged: (isOn) => _onSettingToggled(context, ref, field, isOn),
      );

  /// 스위치 > 줄 이름
  static String _labelOf(AppLocalizations l10n, NotificationSettingField field, CreditPeriodUnit periodUnit) =>
      switch (field) {
        NotificationSettingField.all => l10n.notificationSettingAll,
        NotificationSettingField.routineCompleted => l10n.notificationSettingRoutineCompleted,
        NotificationSettingField.routineSent => l10n.notificationSettingRoutineSent,
        NotificationSettingField.coGuardianJoined => l10n.notificationSettingCoGuardianJoined,
        NotificationSettingField.creditRefilled => periodUnit.notificationSettingCreditRefilled(l10n),
        NotificationSettingField.feedbackResolved => l10n.notificationSettingFeedbackResolved,
        NotificationSettingField.talkCommented => l10n.notificationSettingTalkCommented,
        NotificationSettingField.talkImported => l10n.notificationSettingTalkImported,
        NotificationSettingField.routineNudge => l10n.notificationSettingRoutineNudge,
        NotificationSettingField.suggestion => l10n.notificationSettingSuggestion,
        NotificationSettingField.planReminder => l10n.notificationSettingPlanReminder,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(
          children: [_buildSwitchTile(context, ref, NotificationSettingField.all)],
        ),
        SizedBox(height: context.space.cardGap.h),
        SettingsGroup(
          children: [
            for (final type in NotificationSettingField.types)
              _buildSwitchTile(context, ref, type),
          ],
        ),
      ],
    );
  }
}
