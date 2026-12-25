import 'package:dio/dio.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/storage/token_store.dart';
import 'auth_result.dart';

/// 리프레시 토큰 > 새 토큰 저장. 동시에 온 갱신은 한 번으로 묶음
class SessionTokenRefresher {
  SessionTokenRefresher({required Dio dio, required TokenStore tokens})
    : _dio = dio,
      _tokens = tokens;

  final Dio _dio;
  final TokenStore _tokens;

  /// 진행 중인 갱신 요청. **동시에 여러 번 갱신하지 않기 위한 장치다.**
  ///
  /// 홈 화면이 API 3개를 동시에 부르다 다 같이 401을 받으면 각자 갱신을 시도한다.
  /// 서버는 리프레시 토큰을 한 번 쓰면 폐기하는 회전 방식이라, 두 번째 요청은
  /// **탈취로 간주돼 계정의 모든 세션이 끊긴다.** 첫 요청만 실제로 보내고
  /// 나머지는 그 결과를 함께 기다린다.
  Future<String?>? _refreshInFlight;

  /// 리프레시 토큰으로 액세스 토큰을 다시 받는다. [AuthInterceptor]가 401에서 부른다.
  Future<String?> refresh() {
    return _refreshInFlight ??= _performRefresh().whenComplete(
      () => _refreshInFlight = null,
    );
  }

  Future<String?> _performRefresh() async {
    final refresh = _tokens.refreshToken;
    if (refresh == null || refresh.isEmpty) return null;

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/refresh',
        data: {'refreshToken': refresh},
      );

      final access = response.data?['accessToken']?.toString();
      final nextRefresh = response.data?['refreshToken']?.toString();
      if (access == null ||
          access.isEmpty ||
          nextRefresh == null ||
          nextRefresh.isEmpty) {
        return null;
      }

      // 기다리는 동안 다른 계정이 로그인하면 늦은 응답으로 새 세션을 덮어쓰지 않는다.
      if (_tokens.refreshToken != refresh) return null;
      // 회전 방식이라 리프레시 토큰도 매번 새 값으로 바뀐다. 반드시 덮어쓴다.
      await _tokens.save(accessToken: access, refreshToken: nextRefresh);
      return access;
    } on DioException catch (e) {
      if (isOfflineFailure(AppFailure.of(e))) {
        // 네트워크 문제는 세션 문제가 아니다. 토큰을 지우면 안 된다.
        AppLogger.error('토큰 갱신', '서버에 닿지 못했다');
        return null;
      }
      // 401이면 토큰이 만료·폐기됐거나 재사용으로 감지된 것이다.
      // 어느 쪽이든 이 세션은 끝났으므로 지우고 다시 로그인시킨다.
      if (e.response?.statusCode == 401 && _tokens.refreshToken == refresh) {
        AppLogger.error('토큰 갱신', '세션이 만료되었다');
        await _tokens.clear();
      }
      return null;
    } catch (e) {
      AppLogger.error('토큰 갱신', e);
      return null;
    }
  }
}
