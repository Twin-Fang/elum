import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/action_card.dart';
import '../../../shared/models/routine.dart';
import '../data/progress_store.dart';
import '../data/step_progress_repository.dart';
import '../domain/routine_progress_record.dart';
import '../../guardian/application/routine_providers.dart';
import '../../../core/analytics/app_analytics.dart';
import '../../../core/logger/app_logger.dart';

/// 아이 모드에서 보는 일과 진행 상태 (오프라인 퍼스트).
///
/// **기기가 진실이다.** [progress]에 기록이 있는 일과는 서버 `completed`를 무시하고
/// 기록을 보여준다. 기록이 없는 일과만 서버 값을 쓴다. 서버 반영이 안 끝난 일과는
/// [pending]에 남아 있다가 다음 기회에 다시 전송된다.
class ChildRoutineState {
  const ChildRoutineState({
    this.progress = const {},
    this.pending = const {},
    this.gone = const {},
  });

  /// routineId → 로컬 진행 기록.
  final Map<String, RoutineProgressRecord> progress;

  /// 서버 반영이 아직 안 끝난 routineId.
  final Set<String> pending;

  /// 서버가 "없다"고 답한 routineId — 그 일과를 만든 보호자가 이룸이에서 나갔다 (E11).
  /// 일과 상세 화면이 이것을 보고 홈으로 돌아간다.
  final Set<String> gone;

  ChildRoutineState copyWith({
    Map<String, RoutineProgressRecord>? progress,
    Set<String>? pending,
    Set<String>? gone,
  }) {
    return ChildRoutineState(
      progress: progress ?? this.progress,
      pending: pending ?? this.pending,
      gone: gone ?? this.gone,
    );
  }

  /// 화면에 체크로 보이는가. 로컬 기록이 있으면 그것이, 없으면 서버 값이 기준이다.
  bool isChecked(String routineId, ActionCard card) {
    final record = progress[routineId];
    if (record == null) return card.completed;
    return record.completed.contains(card.id);
  }

  bool hasRewarded(String routineId, String cardId) =>
      progress[routineId]?.rewarded.contains(cardId) ?? false;
}

final childRoutineProvider =
    NotifierProvider<ChildRoutineNotifier, ChildRoutineState>(
      ChildRoutineNotifier.new,
    );

class ChildRoutineNotifier extends Notifier<ChildRoutineState> {
  /// 서버 전송 체인. 한 번에 하나씩, 큐에 넣은 순서대로 보낸다.
  Future<void> _syncChain = Future<void>.value();

  /// 체인에 이미 들어가 대기 중인 routineId. 같은 일과를 연타해도 한 번만 줄 선다 —
  /// 전송 시점에 최신 집합을 읽으므로 한 번이면 충분하다.
  final Set<String> _queued = {};

  @override
  ChildRoutineState build() => const ChildRoutineState();

  ProgressStore get _store => ref.read(progressStoreProvider);

  /// 앱 시작 시 저장된 기록·대기열을 복원하고 곧바로 동기화를 시도한다.
  Future<void> hydrate() async {
    final pending = _store.pending;
    final progress = <String, RoutineProgressRecord>{};
    for (final id in pending) {
      final record = _store.load(id);
      if (record != null) progress[id] = record;
    }
    state = state.copyWith(progress: progress, pending: pending);
    syncPending();
  }

  /// 카드 체크를 토글하고, **보상을 띄워야 하면 true**를 돌려준다.
  ///
  /// 순서 제한은 없다 — 서버 일괄 반영 API가 순서를 검사하지 않는다(스펙 확정).
  /// 즉시 로컬에 반영·저장하고 서버 전송은 뒤에서 따라온다.
  ///
  /// 보상은 "처음 완료로 바뀔 때" 한 번만이다. 해제했다 다시 체크해도 안 준다.
  bool toggle({required Routine routine, required ActionCard card}) {
    final current = state.progress[routine.id] ?? _fromServer(routine);
    final wasChecked = current.completed.contains(card.id);

    final completed = Set<String>.from(current.completed);
    wasChecked ? completed.remove(card.id) : completed.add(card.id);

    final shouldReward = !wasChecked && !current.rewarded.contains(card.id);
    final record = current.copyWith(
      completed: completed,
      rewarded: shouldReward
          ? {...current.rewarded, card.id}
          : current.rewarded,
    );

    final isServerRoutine = routine.id.isNotEmpty && routine.id != 'local';
    state = state.copyWith(
      progress: {...state.progress, routine.id: record},
      pending: isServerRoutine ? {...state.pending, routine.id} : state.pending,
    );

    // 저장은 기다리지 않는다 — 아동이 누르는 즉시 화면이 바뀌어야 한다
    unawaited(_persist(routine.id, record));
    if (isServerRoutine) _enqueue(routine.id);
    // 처음 체크한 카드로 전부 끝났을 때 한 번 (해제 후 다시 체크는 보상처럼 세지 않음)
    if (shouldReward && _isEveryCardCompleted(routine, completed)) {
      AppAnalytics.logChildRoutineCompleted(cardCount: routine.steps.length);
    }

    return shouldReward;
  }

  /// 위젯에서 체크한 카드 반영: 이미 체크됐으면 건너뜀 (토글 아님, #1465 2단계) · 반영했으면 true
  /// 이 체크로 일과가 끝나면 축하 대기에 넣음 ([takePendingCelebration], #1531)
  bool markCheckedFromWidget({required Routine routine, required ActionCard card}) {
    if (state.isChecked(routine.id, card)) return false;
    toggle(routine: routine, card: card);
    // 앱 밖에서 일과를 끝냄: 앱에서 그 일과를 열 때 일과완료 화면 한 번
    final completed = state.progress[routine.id]?.completed ?? const <String>{};
    if (_isEveryCardCompleted(routine, completed)) {
      _pendingCelebrationRoutineIds.add(routine.id);
    }
    return true;
  }

  /// 위젯·잠금화면 체크로 끝나 아직 축하를 못 본 일과 (앱이 떠 있는 동안만 기억)
  final Set<String> _pendingCelebrationRoutineIds = {};

  /// 못 본 축하가 있으면 꺼내며 true (한 번만)
  bool takePendingCelebration(String routineId) => _pendingCelebrationRoutineIds.remove(routineId);

  bool _isEveryCardCompleted(Routine routine, Set<String> completedCardIds) =>
      routine.steps.isNotEmpty &&
      routine.steps.every((card) => completedCardIds.contains(card.id));

  /// 대기열 전체를 다시 전송한다. 앱 시작·복귀·온라인 전환 시 호출된다.
  void syncPending() {
    for (final id in state.pending) {
      _enqueue(id);
    }
  }

  /// 계정이 바뀌기 전 대기열 전부 보내고 기다리기: 저장소 대기열 합치기 > 전송 > 체인이 빌 때까지 대기
  ///
  /// 지금 토큰(바뀌기 전 계정)으로 보냄. 남은 체크가 없으면 true, 못 보낸 것이 있으면 false
  /// (대기열·기록은 그대로 둠, 호출부가 계정 전환을 멈춤)
  Future<bool> sendPendingBeforeAccountSwitch() async {
    _mergeStoredPending();
    syncPending();
    // 전송 중 다시 줄 선 것까지 (응답 사이 체크가 바뀌면 체인 끝에 다시 붙음)
    Future<void> awaitedChain;
    do {
      awaitedChain = _syncChain;
      await awaitedChain;
      if (!ref.mounted) return false;
    } while (!identical(awaitedChain, _syncChain));
    return state.pending.isEmpty;
  }

  /// 아직 복원 안 된 저장소 대기열·기록을 메모리에 합치기 (이룸이 화면을 안 연 기기)
  void _mergeStoredPending() {
    final storedOnly = _store.pending.difference(state.pending);
    if (storedOnly.isEmpty) return;
    final progress = Map<String, RoutineProgressRecord>.from(state.progress);
    for (final id in storedOnly) {
      if (progress.containsKey(id)) continue;
      final record = _store.load(id);
      if (record != null) progress[id] = record;
    }
    state = state.copyWith(
      progress: progress,
      pending: {...state.pending, ...storedOnly},
    );
  }

  /// 로컬 기록이 없을 때의 출발점 — 서버가 준 완료 상태를 그대로 옮긴다.
  RoutineProgressRecord _fromServer(Routine routine) => RoutineProgressRecord(
    completed: routine.steps.where((s) => s.completed).map((s) => s.id).toSet(),
  );

  Future<void> _persist(String routineId, RoutineProgressRecord record) async {
    await _store.save(routineId, record);
    await _store.setPending(state.pending);
  }

  void _enqueue(String routineId) {
    if (!_queued.add(routineId)) return;
    // 한 건 예외가 체인 전체를 막지 않게 (대기열은 남아 다음 기회에 다시 보냄)
    _syncChain = _syncChain.then((_) => _sync(routineId)).catchError(
      (Object error, StackTrace stack) => AppLogger.error(
        '[sync] failed, queue kept',
        error,
        stack,
        {'routineId': routineId},
      ),
    );
  }

  Future<void> _sync(String routineId) async {
    _queued.remove(routineId);
    final record = state.progress[routineId];
    if (record == null) {
      await _clearPending(routineId);
      return;
    }

    // 전송한 집합을 기억해 둔다. 응답을 기다리는 동안 또 체크됐으면 그건 아직
    // 서버에 없는 것이므로 대기열에서 빼지 않는다.
    final sent = Set<String>.from(record.completed);
    final outcome = await ref
        .read(stepProgressRepositoryProvider)
        .syncProgress(routineId: routineId, completedStepIds: sent);

    // 응답을 기다리는 동안 provider가 내려갔을 수 있다(테스트 teardown 등).
    if (!ref.mounted) return;

    switch (outcome) {
      case SyncOutcome.accepted:
        final latest = state.progress[routineId]?.completed ?? const <String>{};
        if (setEquals(latest, sent)) {
          await _clearPending(routineId);
        } else {
          // 전송 중 바뀌었다 — 최신 집합을 다시 보낸다
          _enqueue(routineId);
        }
        _refreshLists();
      case SyncOutcome.rejected:
        // 서버가 이 상태를 거부했다(승인 전·삭제 등). 기기 기록을 버리고 서버 값으로 돌아간다.
        AppLogger.info('[sync] rejected : local progress discarded $routineId');
        final progress = Map<String, RoutineProgressRecord>.from(state.progress)
          ..remove(routineId);
        state = state.copyWith(progress: progress);
        await _store.remove(routineId);
        await _clearPending(routineId);
        _refreshLists();
      case SyncOutcome.gone:
        // 일과가 사라졌다 (E11). 기록을 버리고 사라졌다고 표시한다 — 화면이 홈으로 돌아가
        // 목록을 다시 받는다. 오류로 알리지 않는다: 이룸이가 잘못한 것이 아니다.
        AppLogger.info('[sync] routine gone : local progress discarded $routineId');
        final progress = Map<String, RoutineProgressRecord>.from(state.progress)
          ..remove(routineId);
        state = state.copyWith(
          progress: progress,
          gone: {...state.gone, routineId},
        );
        await _store.remove(routineId);
        await _clearPending(routineId);
        _refreshLists();
      case SyncOutcome.unreachable:
        // 그대로 둔다. 다음 트리거(복귀·온라인 전환·조작)에서 다시 보낸다.
        AppLogger.info('[sync] unreachable : queue kept $routineId');
    }
  }

  Future<void> _clearPending(String routineId) async {
    if (!state.pending.contains(routineId)) return;
    state = state.copyWith(pending: {...state.pending}..remove(routineId));
    await _store.setPending(state.pending);
  }

  /// 목록이 서버 진실(진행률·별)을 다시 읽게 한다.
  void _refreshLists() {
    ref.refreshRoutines();
  }

  /// 새 일과를 시작할 때 화면 상태만 초기화한다. 저장소는 건드리지 않는다.
  void reset() => state = const ChildRoutineState();
}
