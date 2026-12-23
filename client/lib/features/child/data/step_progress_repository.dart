import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../auth/data/auth_repository.dart';
import '../../../app/dio_provider.dart';
import '../../../core/logger/app_logger.dart';
import '../../../shared/models/routine.dart';

/// 서버가 완료 집합을 받아들였는가.
///
/// - [accepted]: 반영됨. 대기열에서 빼도 된다.
/// - [rejected]: 서버가 이 상태를 거부했다(승인 전 일과, 삭제된 단계 등). 로컬 기록을
///   버리고 서버 값으로 돌아가야 한다.
/// - [gone]: 일과가 **사라졌다**(404). 그 일과를 만든 보호자가 이룸이에서 나갔다 (다중 보호자
///   E11). 기록을 버리는 것은 [rejected]와 같지만, 보던 화면이 없는 일과를 붙잡고
///   있으면 안 되므로 따로 알린다 — 화면이 오류가 아니라 홈으로 돌아가 목록을 다시 받는다.
/// - [unreachable]: 네트워크·서버 장애. 로컬 기록을 유지하고 다음에 다시 보낸다.
enum SyncOutcome { accepted, rejected, gone, unreachable }

/// 아동 카드 진행 상태를 서버에 반영한다.
///
/// 단계별 complete/cancel을 쓰지 않고 **완료 집합을 통째로** `PUT /progress`에 보낸다.
/// 서버가 순서를 검사하지 않고 멱등으로 맞추므로, 오프라인에서 쌓인 변경을 몇 번을
/// 보내도 결과가 같다. 출처: server/.../RoutineControllerDocs.java (syncProgress)
///
/// **절대 throw하지 않는다.** 결과를 [SyncOutcome]으로 돌려주고 판단은 notifier가 한다.
class StepProgressRepository {
  StepProgressRepository({Dio? dio, bool Function()? canSync})
    : _dio = dio ?? DioClient.create(),
      _canSync = canSync ?? (() => true);

  final bool Function() _canSync;

  final Dio _dio;

  /// 서버의 지금 완료 카드 id (보내기 직전 합치기용, #1743)
  Future<({SyncOutcome outcome, Set<String> completedStepIds})> fetchCompletedStepIds(String routineId) async {
    if (!_canSync()) return (outcome: SyncOutcome.unreachable, completedStepIds: const <String>{});
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/routines/$routineId');
      final body = response.data;
      if (body == null) return (outcome: SyncOutcome.unreachable, completedStepIds: const <String>{});
      final completed = {
        for (final step in Routine.fromJson(body).steps)
          if (step.completed) step.id,
      };
      return (outcome: SyncOutcome.accepted, completedStepIds: completed);
    } catch (e) {
      return (outcome: _outcomeOfFailure(routineId, e), completedStepIds: const <String>{});
    }
  }

  Future<SyncOutcome> syncProgress({
    required String routineId,
    required Set<String> completedStepIds,
  }) async {
    // 새 계정 복원이 끝나기 전에는 이전 계정 큐를 새 토큰으로 보내지 않는다.
    if (!_canSync()) return SyncOutcome.unreachable;
    // 로컬 카드(mock)는 서버에 없다. 보낼 곳이 없으므로 반영된 것으로 본다.

    try {
      await _dio.put<dynamic>(
        '/api/routines/$routineId/progress',
        data: {'completedStepIds': completedStepIds.toList()},
      );
      return SyncOutcome.accepted;
    } catch (e) {
      return _outcomeOfFailure(routineId, e);
    }
  }

  /// 요청 실패 > 결과: 404 사라짐, 400·403·409 거부, 나머지는 다음에 재시도
  SyncOutcome _outcomeOfFailure(String routineId, Object error) {
    if (error is! DioException) {
      AppLogger.error('[sync] unexpected failure, retry later', error, StackTrace.current, {'routineId': routineId});
      return SyncOutcome.unreachable;
    }
    final status = error.response?.statusCode;
    // 404 는 일과가 없어졌다는 뜻이다 — 다른 거부와 다르게 다룬다 (E11).
    if (status == 404) {
      AppLogger.info('[sync] routine gone 404 : $routineId');
      return SyncOutcome.gone;
    }
    // 4xx 중 서버가 "이 상태는 안 된다"고 답한 것만 거부로 본다.
    // 401은 인터셉터가 토큰을 재발급하므로 여기까지 오면 일시 장애로 취급한다.
    if (status != null && const {400, 403, 409}.contains(status)) {
      AppLogger.info('[sync] rejected $status : $routineId');
      return SyncOutcome.rejected;
    }
    AppLogger.info('[sync] unreachable, retry later : $routineId (${error.type.name} ${error.message})');
    return SyncOutcome.unreachable;
  }
}

final stepProgressRepositoryProvider = Provider<StepProgressRepository>(
  (ref) => StepProgressRepository(
    dio: ref.watch(dioProvider),
    canSync: () => ref.read(authRepositoryProvider).hasSession,
  ),
);
