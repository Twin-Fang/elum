import 'package:dio/dio.dart';

import '../logger/app_logger.dart';
import 'app_failure.dart';

/// 실패를 **한 번만 해석해서** 실어 보낸다 — 서버 `@RestControllerAdvice` 의 반대편.
///
/// 서버는 던져진 예외를 한 곳에서 `{errorCode, errorMessage}` 로 바꿔 내려준다.
/// 이 인터셉터는 받는 쪽에서 그 반대를 한다 — 응답 본문을 한 번 읽어
/// [AppFailure] 로 바꾸고 `DioException.error` 에 실어 보낸다.
///
/// **그래서 호출부는 JSON 을 만지지 않는다.** 호출부마다
/// `(e.response!.data as Map)['errorCode']` 를 적으면 본문이
/// 비거나 형식이 다를 때 그 자리에서 깨진다.
///
/// 로그도 여기서 한 줄로 남긴다. 화면마다 따로 남기면 실패 하나가 여러 줄로
/// 흩어져 무엇이 먼저 터졌는지 못 읽는다.
///
/// > ⚠️ **인터셉터 순서 — 맨 뒤에 붙인다.** 앞에 있는 인증 인터셉터가 토큰을
/// > 갱신해 요청을 되살리면(`handler.resolve`) 그건 실패가 아니다. 앞에 붙이면
/// > 되살아날 401 까지 실패로 로그가 남고, 점검 인터셉터의 판단보다 먼저 끼어든다.
class FailureInterceptor extends Interceptor {
  const FailureInterceptor();

  /// [describeCause] 결과의 최대 글자 수. 넘으면 자르고 `...` 를 붙인다.
  static const maxCauseChars = 300;

  /// 응답 없이 끝난 실패의 **원래 예외**를 한 줄로 요약한다 (#1232).
  ///
  /// 연결 단계에서 끊기면 dio 는 `DioException [unknown]: null` 만 남기고, 이 인터셉터가
  /// `error` 를 [AppFailure] 로 덮어쓰면 실제로 던져진 예외(예:
  /// `HttpException: Connection closed before full header was received`)는
  /// [AppFailure.cause] 안에만 있다가 버려진다. 그래서 판정과 dio 포장을 벗겨 그 예외의
  /// 종류와 문구를 남긴다.
  ///
  /// - 원래 예외가 없으면 `none` (로그 칸이 비지 않게)
  /// - 줄바꿈·연속 공백은 공백 하나로 바꾸고 [maxCauseChars] 에서 자른다 (로그 한 줄을 깨지 않게)
  /// - 문구 속 주소의 쿼리는 지운다. `HttpException` 은 `uri = ...` 를 붙이는데, 쿼리에 인증 코드가
  ///   실릴 수 있다 (`AppLogInterceptor` 가 주소 쿼리를 가리는 것과 같은 이유)
  static String describeCause(Object? error) {
    Object? cause = error;
    // AppFailure > DioException > 실제 예외. 서로를 감싸도 끝없이 돌지 않게 횟수를 둔다.
    for (var depth = 0; depth < 4; depth++) {
      if (cause is AppFailure) {
        cause = cause.cause;
      } else if (cause is DioException) {
        cause = cause.error;
      } else {
        break;
      }
    }
    if (cause == null) return 'none';

    final type = cause.runtimeType.toString();
    var text = cause
        .toString()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAllMapped(
          RegExp(r'(https?://[^\s?#,]+)[?#][^\s,]*'),
          (m) => '${m[1]}?(query omitted)',
        )
        .trim();
    if (!text.startsWith(type)) text = text.isEmpty ? type : '$type: $text';
    return text.length > maxCauseChars
        ? '${text.substring(0, maxCauseChars)}...'
        : text;
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // 이미 붙어 있으면 다시 계산하지 않는다 (재시도로 두 번 흐를 수 있다).
    if (err.error is AppFailure) return handler.next(err);

    final failure = AppFailure.of(err);

    // 앱이 스스로 끊은 요청은 실패가 아니다 — 로그를 남기면 진짜 실패가 묻힌다.
    if (!failure.isSilent) {
      // **없는 코드를 지어내지 않는다.** 인터셉터는 화면 코드를 모르므로
      // 임의 문자열을 찍으면 코드베이스에 없어 제보를 받아도 추적할 수 없다.
      AppLogger.error('네트워크', failure, err.stackTrace, {
        'fault': failure.fault.name,
        if (failure.server != null && !failure.server!.isUnknownCode)
          'code': failure.server!.code.wire,
        'path': err.requestOptions.path,
        'status': err.response?.statusCode,
        // 응답 없이 끝났으면(연결 단계 실패) 원래 예외를 남긴다. offline 판정만으로는 원인을 못 가린다
        if (err.response == null) 'cause': describeCause(err.error),
        // 서버가 준 문구는 사용자용이라 로그에 남겨도 안전하다.
        // **본문 전체는 남기지 않는다** — 보호자 입력 원문이 섞일 수 있다.
        if (failure.serverMessage != null) 'message': failure.serverMessage,
      });
    }

    handler.next(err.copyWith(error: failure));
  }
}
