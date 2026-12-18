import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/assets/app_assets.dart';
import '../core/l10n/l10n_context.dart';
import '../core/router/routes.dart';
import '../core/widgets/settings_group.dart';
import '../core/widgets/settings_tile.dart';
import '../features/link/data/device_link_repository.dart';
import '../features/member/application/plan_access.dart';
import '../features/subscription/domain/plan_benefit.dart';

/// 이룸이 정보의 `함께 돌보기` 묶음 (#1463): 이룸이 기기 연결 > 함께하는 사람 > AI 메모리(Pro)
///
/// 셋 다 지금 보는 이룸이 기준이라 그 이룸이 정보 화면에서만 연다. 설정·내 정보에 흩어져 있던 입구를 모음
class ElumiCareSettingsGroup extends ConsumerWidget {
  const ElumiCareSettingsGroup({super.key, required this.isBusy});

  /// 화면이 저장 중이면 줄을 막음
  final bool isBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final access = ref.watch(planAccessProvider);
    return SettingsGroup(
      header: l10n.elumiInfoCareHeader,
      children: [
        _LinkDeviceTile(isBusy: isBusy),
        SettingsTile(
          label: l10n.guardianSettingsPeople,
          leadingIllustrationAsset: AppAssets.featureIconPeople,
          onTap: isBusy ? null : () => context.push(Routes.guardianPeople),
        ),
        // Free 는 판매 중일 때만 줄이 보이고 들어가면 Pro 미리 보기 (살 수 없으면 막힌 기능으로 읽혀 숨김)
        if (access.shouldShowEntryFor(PlanBenefit.routineMemory))
          SettingsTile(
            label: l10n.guardianSettingsRoutineMemory,
            leadingIllustrationAsset: AppAssets.featureIconAiMemory,
            shouldShowProBadge: access.shouldShowTeaserFor(PlanBenefit.routineMemory),
            onTap: isBusy ? null : () => context.push(Routes.guardianRoutineMemory),
          ),
      ],
    );
  }
}

/// `이룸이 기기` 줄: 연결 전 `연결하기`, 연결 뒤 `연결됨 ›` (상태를 못 받으면 `연결하기`로 둠, 기존 연결은 그대로)
class _LinkDeviceTile extends ConsumerWidget {
  const _LinkDeviceTile({required this.isBusy});

  final bool isBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isConnected = ref
        .watch(linkStatusProvider)
        .maybeWhen(data: (attempt) => attempt.value?.hasDevice ?? false, orElse: () => false);
    return SettingsTile(
      leadingIllustrationAsset: AppAssets.featureIconLinkDevice,
      label: isConnected ? l10n.guardianSettingsLinkConnected : l10n.guardianSettingsLinkConnect,
      valueText: isConnected ? l10n.guardianSettingsLinkStatus : null,
      showChevronWithValue: isConnected,
      onTap: isBusy
          ? null
          : () async {
              // 들어가기 전·돌아온 뒤 새 값 (그사이 연결·끊기가 있었을 수 있음)
              ref.invalidate(linkStatusProvider);
              await context.push(isConnected ? Routes.guardianLinkStatus : Routes.linkCode);
              ref.invalidate(linkStatusProvider);
            },
    );
  }
}
