import '../../../core/logger/app_logger.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/network/server_error_code.dart';
import '../data/routine_repository.dart';

/// 일과 만들기 응답을 놓쳤을 때의 복구: 서버가 끝낸 일과를 같은 멱등 키로 다시 물어 받음
/// 응답 시간 초과 > 4초마다 재질문 > 만드는 중(409·429)이면 계속, 끝났으면 저장된 일과, 그 밖의 오류는 그대로 던짐
///
/// 재질문은 AI 를 다시 부르지 않고 크레딧도 또 쓰지 않는다 (서버가 같은 키의 끝난 일과를 돌려줌).
class RoutineCreationRecovery {
  const RoutineCreationRecovery._();

  /// 응답을 놓친 뒤 다시 묻는 간격
  static const recoveryIntervalSeconds = 4;

  /// 응답을 놓친 때부터 기다리는 최대 시간 (서버 생성은 보통 40초 안, 예비 제공자까지 넉넉히)
  static const recoveryDeadlineSeconds = 120;

  /// [requestCreation] 은 같은 멱등 키로 일과 만들기를 요청한다. 응답 시간 초과일 때만 복구하고, 그 밖의 실패는 그대로 던진다
  static Future<RoutineCreateResult> createRecoveringLostResponse(
    Future<RoutineCreateResult> Function() requestCreation,
  ) async {
    try {
      return await requestCreation();
    } catch (error) {
      if (!AppFailure.of(error).isResponseTimeout) rethrow;
      AppLogger.info('[routine create] response lost, recovering : ${AppFailure.of(error).fault.wire}');
      return _recover(requestCreation, error);
    }
  }

  static Future<RoutineCreateResult> _recover(
    Future<RoutineCreateResult> Function() requestCreation,
    Object lostResponseError,
  ) async {
    final deadline = DateTime.now().add(const Duration(seconds: recoveryDeadlineSeconds));
    var attemptCount = 0;
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(seconds: recoveryIntervalSeconds));
      attemptCount++;
      try {
        final created = await requestCreation();
        AppLogger.info('[routine create] recovered : attempt=$attemptCount');
        return created;
      } catch (error) {
        // 서버가 아직 만드는 중이거나 또 응답이 늦은 경우만 계속 기다림
        if (!_isStillWorking(AppFailure.of(error))) rethrow;
      }
    }
    AppLogger.info('[routine create] recovery gave up : attempts=$attemptCount');
    throw lostResponseError;
  }

  /// 같은 키 작업이 진행 중임을 뜻하는 실패인가: 만드는 중(409), 쿨다운(429), 또 응답 시간 초과
  static bool _isStillWorking(AppFailure failure) {
    if (failure.isResponseTimeout) return true;
    final code = failure.server?.code;
    return code == ServerErrorCode.aiCreditJobInProgress || code == ServerErrorCode.routineRequestTooFrequent;
  }
}
