import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../dev/dev_simulation.dart';
import '../logger/app_logger.dart';
import '../network/app_failure.dart';
import '../server_address/server_address_switch.dart';
import 'app_status.dart';
import 'app_status_recheck.dart';
import '../../app/dio_provider.dart';

/// 앱 상태 조회 결과: 상태, 서버에 닿지 못했나 (서버 지정 주소 되돌리기 판단, #831),
/// 네트워크·인증서 문제로 응답을 못 받았나 (예비 주소 판단, #1133)
typedef AppStatusFetchResult = ({AppStatus status, bool isServerUnreachable, bool hasNoResponse});

/// 앱 상태 판정 재료: 상태, 지금 앱 버전, 새 서버로 바로 다시 띄워야 하나 (#831)
typedef AppStatusCheck = ({AppStatus status, String version, bool isServerSwitchReady});

// 서버 앞단(프록시)이 뒤 서버에 못 닿을 때 주는 코드 3개: 502, 503, 504 (앱 상태는 점검 중에도 200)
const _gatewayFailureStatusCodes = {502, 503, 504};

/// 서버에 닿지 못한 실패인가: 연결 실패·연결 대기 초과·응답 대기 초과·게이트웨이 실패
bool isServerUnreachableError(Object error) {
  if (error is! DioException) return false;
  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout => true,
    DioExceptionType.badResponse =>
      _gatewayFailureStatusCodes.contains(error.response?.statusCode),
    _ => false,
  };
}

/// 응답 없이 끝난 네트워크·인증서 실패인가 (401·4xx·5xx 처럼 응답이 온 것은 아님)
bool isNoResponseError(Object error) {
  if (error is! DioException || error.response != null) return false;
  return switch (AppFailure.of(error).fault) {
    NetworkFault.offline || NetworkFault.timeout || NetworkFault.badCertificate => true,
    NetworkFault.cancelled || NetworkFault.none || NetworkFault.app => false,
  };
}

/// 앱 상태를 서버에 묻는다.
///
/// **실패는 조용히 넘긴다.** 이 요청이 안 되면 그냥 평소처럼 진행한다 —
/// 서버 상태를 확인하지 못했다는 이유로 앱을 막으면, 서버가 죽었을 때
/// 아무도 앱을 열 수 없다.
class AppStatusRepository {
  AppStatusRepository(this._dio);

  final Dio _dio;

  Future<AppStatusFetchResult> fetch() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/app/status');
      final data = response.data;
      if (data == null) return (status: AppStatus.unknown, isServerUnreachable: false, hasNoResponse: false);
      return (status: AppStatus.fromJson(data), isServerUnreachable: false, hasNoResponse: false);
    } catch (e) {
      final isServerUnreachable = isServerUnreachableError(e);
      // 요청 실패 자체는 네트워크 기록이 남김 > 여기는 "그대로 진행"한 결정만 (오류 원문 없음)
      AppLogger.info('앱 상태를 확인하지 못해 그대로 진행 (서버 도달 불가: $isServerUnreachable)');
      return (
        status: AppStatus.unknown,
        isServerUnreachable: isServerUnreachable,
        hasNoResponse: isNoResponseError(e),
      );
    }
  }

  /// 지금 앱 버전. 읽지 못하면 빈 문자열이고, 그러면 어떤 비교도 하지 않는다.
  static Future<String> currentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (e) {
      AppLogger.error('앱 버전 읽기', e);
      return '';
    }
  }
}

final appStatusRepositoryProvider = Provider<AppStatusRepository>(
  (ref) => AppStatusRepository(ref.watch(dioProvider)),
);

/// 지금 앱 버전만 필요할 때 (설정 화면 맨 아래).
///
/// [appStatusProvider] 를 쓰지 않는 이유 — 그쪽은 서버에 앱 상태를 물으러 간다.
/// 버전 한 줄을 보여주려고 네트워크를 타면 서버가 느릴 때 설정 화면이 같이 느려진다.
final appVersionProvider = FutureProvider<String>(
  (ref) => AppStatusRepository.currentVersion(),
);

/// 앱이 뜰 때 한 번, 그리고 [appStatusRecheckProvider] 가 올라갈 때마다 다시 묻는다.
/// 화면을 옮길 때마다 묻지는 않는다.
final appStatusProvider = FutureProvider<AppStatusCheck>(
  (ref) async {
    ref.watch(appStatusRecheckProvider);
    // 개발자 도구 앱 상태 흉내 (서버에 묻지 않음)
    final simulated = DevSimulation.simulatedAppStatus();
    if (simulated != null) {
      return (
        status: simulated,
        version: await AppStatusRepository.currentVersion(),
        isServerSwitchReady: false,
      );
    }
    final repo = ref.watch(appStatusRepositoryProvider);
    final results = await Future.wait<Object>([
      repo.fetch(),
      AppStatusRepository.currentVersion(),
    ]);
    final fetched = results[0] as AppStatusFetchResult;
    // 서버 주소 확인을 점검·업데이트 판정보다 먼저 (점검 중인 옛 서버에서도 새 주소로 넘어감)
    final serverAddressSwitch = ref.read(serverAddressSwitchProvider);
    await serverAddressSwitch.recordLaunchOutcome(
      isServerUnreachable: fetched.isServerUnreachable,
    );
    final isServerSwitchReady = fetched.hasNoResponse
        ? await serverAddressSwitch.prepareFallbackSwitch()
        : await serverAddressSwitch.prepareSwitch(fetched.status);
    return (
      status: fetched.status,
      version: results[1] as String,
      isServerSwitchReady: isServerSwitchReady,
    );
  },
);
