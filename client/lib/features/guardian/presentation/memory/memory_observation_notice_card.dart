import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/elum_state_icon.dart';
import '../../../../core/widgets/elum_toast.dart';
import '../../../../core/widgets/home_notice_card.dart';
import '../../../../core/widgets/show_failure.dart';
import '../../application/memory_observation_notice.dart';
import '../../domain/routine_memory.dart';
import 'routine_memory_labels.dart';

/// 보호자 홈 안내 카드: AI 메모리가 찾은 수정 한 건 > `항상 이렇게`(규칙 적용) · x `이번만`
/// 여러 건이면 하나를 다루면 다음 건이 같은 자리에 뜸. 적용 실패는 실패 팝업(코드) + 카드 그대로
class MemoryObservationNoticeCard extends ConsumerWidget {
  const MemoryObservationNoticeCard({super.key});

  Future<void> _applyAlways(BuildContext context, WidgetRef ref, MemoryObservation observation) async {
    final l10n = context.l10n;
    final failure = await ref.read(memoryObservationNoticeProvider.notifier).applyAlways(observation);
    if (!context.mounted) return;
    if (failure == null) {
      showElumToast(context, l10n.memoryObsDone, state: ElumStateKind.success);
      return;
    }
    await showFailure(
      context,
      failure,
      title: l10n.routineMemorySaveFailedTitle,
      fallback: l10n.routineMemorySaveFailedFallback,
      fallbackCode: 'E-MEMORY-OBS',
    );
  }

  /// 바꾸기 전후 (`씻기 → 손 닦기`), 없으면 요약 한 줄 > 질문
  String _bodyOf(BuildContext context, MemoryObservation observation) {
    final l10n = context.l10n;
    final before = observation.before;
    final after = observation.after;
    final change = before != null && before.isNotEmpty && after != null ? '$before → $after' : observation.summary;
    return '$change\n${l10n.memoryObsAsk(observation.type.observationPhrase(l10n))}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final observation = ref.watch(memoryObservationNoticeProvider).firstOrNull;
    if (observation == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return HomeNoticeCard(
      key: ValueKey(observation.ruleId),
      title: l10n.memoryObsTitle,
      body: _bodyOf(context, observation),
      actionLabel: l10n.memoryObsAlways,
      onAction: () => _applyAlways(context, ref, observation),
      onDismiss: () => ref.read(memoryObservationNoticeProvider.notifier).dismiss(observation),
      dismissLabel: l10n.memoryObsOnce,
      tileAsset: AppAssets.routineMemoryHero,
    );
  }
}
