import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger/app_logger.dart';
import '../../member/application/plan_access.dart';
import '../data/routine_memory_repository.dart';
import '../domain/routine_memory.dart';
import 'routine_memory_controller.dart';

/// 고쳐서 보낸 직후 AI 메모리가 찾은 수정 (관찰 중인 것만). 홈 안내 카드가 한 장씩 보여 주고, 다룬 것은 뺌
final memoryObservationNoticeProvider =
    NotifierProvider<MemoryObservationNoticeNotifier, List<MemoryObservation>>(
  MemoryObservationNoticeNotifier.new,
);

/// AI 메모리 질문 자리: 보낸 뒤 조회 (2초 간격 최대 4번) > 목록 채움 > 카드에서 `항상 이렇게` 적용 · `이번만` 빼기
///
/// 홈 안내 카드 우선순위 안에서만 보임 (다른 화면을 덮지 않음). 조회 실패는 로그만 남기고 카드 없음
class MemoryObservationNoticeNotifier extends Notifier<List<MemoryObservation>> {
  @override
  List<MemoryObservation> build() => const [];

  static const _maxPolls = 4;
  static const _pollInterval = Duration(seconds: 2);

  /// 적용 중인 규칙 id (연타 시 두 번 보내지 않게)
  final _savingRuleIds = <String>{};

  /// 보낸 일과의 관찰 조회 (Pro + AI 메모리 켜짐일 때만): READY 에 관찰 중 항목이 있으면 목록 교체
  Future<void> watchAfterSend(String routineId) async {
    try {
      if (!ref.read(planAccessProvider).canUseRoutineMemory) return;
      final memory = await ref.read(routineMemoryControllerProvider.future);
      if (!memory.isEnabled) return;
      final repository = ref.read(routineMemoryRepositoryProvider);
      for (var attempt = 0; attempt < _maxPolls; attempt++) {
        final observations = await repository.fetchObservations(routineId);
        if (!ref.mounted || observations.status == MemoryObservationStatus.none) return;
        if (observations.status == MemoryObservationStatus.ready) {
          state = [
            for (final observation in observations.items)
              if (observation.ruleStatus == MemoryRuleStatus.watching) observation,
          ];
          return;
        }
        await Future<void>.delayed(_pollInterval);
      }
    } catch (error, stack) {
      // 덤 안내라 화면을 막지 않음 (로그만, 카드 없음)
      AppLogger.error('routine memory', error, stack, {'step': 'observations'});
    }
  }

  /// `항상 이렇게`: 규칙 적용 > 성공이면 목록에서 뺌. 실패 원인을 돌려줌 (성공 · 이미 적용 중이면 null)
  Future<Object?> applyAlways(MemoryObservation observation) async {
    if (!_savingRuleIds.add(observation.ruleId)) return null;
    try {
      await ref.read(routineMemoryRepositoryProvider).setRuleStatus(observation.ruleId, MemoryRuleStatus.active);
      ref.invalidate(routineMemoryControllerProvider);
      _remove(observation);
      return null;
    } catch (error, stack) {
      AppLogger.error('routine memory', error, stack, {'step': 'applyObservation'});
      return error;
    } finally {
      // 성공 · 실패 공통
      _savingRuleIds.remove(observation.ruleId);
    }
  }

  /// `이번만`: 이 수정은 묻지 않고 목록에서 뺌 (규칙은 관찰 중 그대로)
  void dismiss(MemoryObservation observation) => _remove(observation);

  void _remove(MemoryObservation observation) {
    state = [for (final pending in state) if (pending.ruleId != observation.ruleId) pending];
  }
}
