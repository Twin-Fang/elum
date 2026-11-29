import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/network/app_failure.dart';
import '../data/card_image_candidate_api.dart';
import '../domain/image_redraw_hint.dart';
import 'card_photo_controller.dart';

/// 카드 한 장의 다시 그리기 작업 상태: 그리는 중 > 고르기 기다림 또는 실패
@immutable
sealed class CardRedrawJob {
  const CardRedrawJob({required this.isFirstPicture, required this.request});

  /// AI 그림이 없던 카드에 처음 그리는가 (실패 제목·덮개 문구가 다름)
  final bool isFirstPicture;

  /// 같은 요청으로 다시 그릴 때 씀 (크레딧 더 받은 뒤 `이어서 그리기`)
  final CardRedrawRequest request;
}

/// 그리는 중 (응답을 놓쳐 서버에 남은 후보를 다시 받는 중 포함)
class CardRedrawDrawing extends CardRedrawJob {
  const CardRedrawDrawing({required super.isFirstPicture, required super.request});
}

/// 다 그림: 고르기 기다림 (시트가 닫혀 있으면 그 카드를 다시 열 때 고르기)
class CardRedrawReady extends CardRedrawJob {
  const CardRedrawReady({
    required super.isFirstPicture,
    required super.request,
    required this.candidateImagePath,
    required this.candidateImageBytes,
  });

  final String candidateImagePath;
  final Uint8List candidateImageBytes;
}

/// 실패 종류 3개: 그리기 실패(서버 응답), 결과 놓침(후보를 끝내 못 찾음), 그린 뒤 후보 받기 실패
enum CardRedrawFailureKind { draw, resultLost, candidateLoad }

/// 실패: 서버 응답이 있으면 [failure] 에 코드·문구
class CardRedrawFailed extends CardRedrawJob {
  const CardRedrawFailed({
    required super.isFirstPicture,
    required super.request,
    required this.kind,
    this.failure,
  });

  final CardRedrawFailureKind kind;
  final AppFailure? failure;
}

/// 카드별 다시 그리기 작업 보관소: 시트를 닫거나 앱을 내려도 그리기를 끝까지 진행하고 결과를 카드별로 남김 (#1553)
/// 그리기 > (응답을 놓치면) 서버 후보 다시 받기 > 결과 보관. 결과는 [takeFinished] 로 한 번만 꺼냄
class CardRedrawJobsNotifier extends Notifier<Map<String, CardRedrawJob>> {
  /// 응답을 놓친 뒤 후보를 다시 받아 보는 간격
  static const recoveryIntervalSeconds = 4;

  /// 그리기 시작부터 후보를 기다리는 최대 시간 (서버 그림 생성은 보통 20초, 예비 제공자까지 넉넉히)
  static const recoveryDeadlineSeconds = 180;

  /// 지금 이 카드를 보여 주는 그림 칸 수 (결과를 그 칸이 처리할지, 맨 위 화면에 알릴지 가름)
  final Map<String, int> _viewerCountByKey = {};

  @override
  Map<String, CardRedrawJob> build() => const {};

  static String keyOf(String routineId, String stepId) => '$routineId/$stepId';

  CardRedrawJob? jobFor(String routineId, String stepId) => state[keyOf(routineId, stepId)];

  bool isDrawing(String routineId, String stepId) => jobFor(routineId, stepId) is CardRedrawDrawing;

  /// 그림 칸 하나가 이 카드를 보여 주기 시작 / 그만 (상태 알림 없음)
  void attachViewer(String routineId, String stepId) {
    final key = keyOf(routineId, stepId);
    _viewerCountByKey[key] = (_viewerCountByKey[key] ?? 0) + 1;
  }

  void detachViewer(String routineId, String stepId) {
    final key = keyOf(routineId, stepId);
    final count = (_viewerCountByKey[key] ?? 0) - 1;
    if (count <= 0) {
      _viewerCountByKey.remove(key);
    } else {
      _viewerCountByKey[key] = count;
    }
  }

  bool hasViewer(String routineId, String stepId) => (_viewerCountByKey[keyOf(routineId, stepId)] ?? 0) > 0;

  /// 끝난 결과(고르기 기다림·실패)를 꺼내고 지움. 그리는 중이거나 이미 꺼냈으면 null (두 곳이 같은 결과를 처리하지 않게)
  CardRedrawJob? takeFinished(String routineId, String stepId) {
    final key = keyOf(routineId, stepId);
    final job = state[key];
    if (job == null || job is CardRedrawDrawing) return null;
    state = {...state}..remove(key);
    return job;
  }

  /// 그리기 시작 > 끝날 때까지 진행 (화면이 사라져도 멈추지 않음). 이미 그리는 중이면 새로 시작하지 않음
  Future<void> draw({
    required String routineId,
    required String stepId,
    required CardRedrawRequest request,
    required bool isFirstPicture,
  }) async {
    if (isDrawing(routineId, stepId)) return;
    final key = keyOf(routineId, stepId);
    final controller = ref.read(cardPhotoControllerProvider);
    final startedAt = DateTime.now();
    _put(key, CardRedrawDrawing(isFirstPicture: isFirstPicture, request: request));

    final drawResult = await controller.drawCandidate(routineId: routineId, stepId: stepId, request: request);
    final candidate = drawResult.candidate;
    final CardRedrawJob finishedJob;
    if (candidate != null) {
      finishedJob = await _fetchDrawnCandidate(controller, routineId, stepId, candidate, isFirstPicture, request);
    } else if (_isResponseLost(drawResult.failure)) {
      AppLogger.info('[card redraw] response lost, recovering : ${drawResult.failure?.fault.wire}');
      finishedJob = await _recoverDrawnCandidate(controller, routineId, stepId, startedAt, isFirstPicture, request);
    } else {
      finishedJob = CardRedrawFailed(
        isFirstPicture: isFirstPicture,
        request: request,
        kind: CardRedrawFailureKind.draw,
        failure: drawResult.failure,
      );
    }
    AppLogger.info('[card redraw] finished : ${finishedJob.runtimeType}');
    _put(key, finishedJob);
  }

  /// 응답을 받지 못한 실패인가 (연결 끊김·시간 초과): 서버는 끝까지 그렸을 수 있음. 앱이 끊은 요청은 제외
  static bool _isResponseLost(AppFailure? failure) =>
      failure != null &&
      failure.server == null &&
      (failure.fault == NetworkFault.offline || failure.fault == NetworkFault.timeout);

  /// 그리기 성공 > 후보 그림 받기 (못 받으면 그린 뒤 받기 실패: 크레딧은 이미 씀)
  Future<CardRedrawJob> _fetchDrawnCandidate(
    CardPhotoController controller,
    String routineId,
    String stepId,
    CardImageCandidate candidate,
    bool isFirstPicture,
    CardRedrawRequest request,
  ) async {
    final fetchResult = await controller.fetchCandidate(routineId: routineId, stepId: stepId);
    final bytes = fetchResult.imageBytes;
    if (bytes == null) {
      return CardRedrawFailed(
        isFirstPicture: isFirstPicture,
        request: request,
        kind: CardRedrawFailureKind.candidateLoad,
        failure: fetchResult.failure,
      );
    }
    return CardRedrawReady(
      isFirstPicture: isFirstPicture,
      request: request,
      candidateImagePath: candidate.candidateImagePath,
      candidateImageBytes: bytes,
    );
  }

  /// 응답을 놓친 그리기: 서버에 남은 후보를 간격마다 다시 받아 봄 (시작부터 [recoveryDeadlineSeconds] 까지)
  /// 후보 없음·연결 실패는 계속 기다림. 끝내 없으면 결과 놓침 (서버는 후보 저장과 정산을 함께 하므로 크레딧 안 씀)
  Future<CardRedrawJob> _recoverDrawnCandidate(
    CardPhotoController controller,
    String routineId,
    String stepId,
    DateTime startedAt,
    bool isFirstPicture,
    CardRedrawRequest request,
  ) async {
    final deadline = startedAt.add(const Duration(seconds: recoveryDeadlineSeconds));
    var attemptCount = 0;
    while (true) {
      attemptCount++;
      final fetchResult = await controller.fetchCandidate(routineId: routineId, stepId: stepId);
      final bytes = fetchResult.imageBytes;
      if (bytes != null) {
        controller.refreshCreditAfterRecovery();
        final candidateImagePath = fetchResult.candidateImagePath;
        AppLogger.info('[card redraw] recovered : attempt=$attemptCount, hasKey=${candidateImagePath != null}');
        // 예전 서버는 열쇠를 주지 않음 > 그렸지만 바꿀 수 없음: 그린 뒤 받기 실패로 알림 (크레딧은 그릴 때 씀)
        if (candidateImagePath == null) {
          return CardRedrawFailed(
            isFirstPicture: isFirstPicture,
            request: request,
            kind: CardRedrawFailureKind.candidateLoad,
          );
        }
        return CardRedrawReady(
          isFirstPicture: isFirstPicture,
          request: request,
          candidateImagePath: candidateImagePath,
          candidateImageBytes: bytes,
        );
      }
      if (!DateTime.now().isBefore(deadline)) break;
      await Future<void>.delayed(const Duration(seconds: recoveryIntervalSeconds));
      if (!ref.mounted) break;
    }
    AppLogger.info('[card redraw] result lost : attempts=$attemptCount');
    return CardRedrawFailed(isFirstPicture: isFirstPicture, request: request, kind: CardRedrawFailureKind.resultLost);
  }

  void _put(String key, CardRedrawJob job) {
    if (!ref.mounted) return;
    state = {...state, key: job};
  }
}

/// 카드별 다시 그리기 작업 (keepAlive: 시트·화면이 사라져도 그리기와 결과가 남음)
final cardRedrawJobsProvider = NotifierProvider<CardRedrawJobsNotifier, Map<String, CardRedrawJob>>(
  CardRedrawJobsNotifier.new,
);
