import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/notifications/routine_reminder_reset_hook.dart';
import '../../../core/push/push_unregister_hook.dart';
import '../../../core/network/server_error_code.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/storage/token_store.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/storage/card_image_disk_cache.dart';
import 'auth_result.dart';
import 'member_destination_resolver.dart';
import 'oauth_sdk.dart';
import 'session_token_refresher.dart';
import '../../../core/storage/account_wipe.dart';
import '../../../app/dio_provider.dart';

export 'auth_result.dart';

/// 소셜 로그인 기반 인증.
///
/// 제공자 SDK로 받은 토큰을 서버에 넘기면 서버가 확인 후 우리 토큰을 준다.
/// 제공자 토큰은 여기서 버린다 — 저장하지 않는다.
///
/// **절대 throw하지 않는다.** 인증 실패가 화면을 깨뜨리면 안 된다 (docs 원칙 6번).
class AuthRepository {
  AuthRepository({
    required Dio dio,
    required LocalStorage storage,
    required TokenStore tokens,
    required OAuthSdk sdk,
    CardImageDiskCache? imageCache,
    PushUnregister? unregisterPush,
    RoutineReminderReset? resetRoutineReminders,
  }) : _dio = dio,
       _storage = storage,
       _tokens = tokens,
       _sdk = sdk,
       _imageCache = imageCache,
       _unregisterPush = unregisterPush,
       _resetRoutineReminders = resetRoutineReminders,
       _destinationResolver = MemberDestinationResolver(
         dio: dio,
         storage: storage,
         resetRoutineReminders: resetRoutineReminders,
       ),
       _tokenRefresher = SessionTokenRefresher(dio: dio, tokens: tokens);

  final Dio _dio;
  final LocalStorage _storage;
  final TokenStore _tokens;
  final OAuthSdk _sdk;
  final MemberDestinationResolver _destinationResolver;
  final SessionTokenRefresher _tokenRefresher;

  /// 기기에 남은 카드 그림. 보호자가 올린 사진이 들어 있어 계정이 끝나면 함께 지운다.
  final CardImageDiskCache? _imageCache;

  /// 로그아웃·회원삭제 직전 푸시 토큰 해제 (세션이 살아 있을 때만 서버 해제가 통함)
  final PushUnregister? _unregisterPush;

  /// 다른 계정 로그인·로그아웃·탈퇴 때 이 기기 일과 알림 예약 취소 (알림 글에 이전 계정 일과 제목)
  final RoutineReminderReset? _resetRoutineReminders;

  bool _isRestoring = false;
  bool get hasSession => !_isRestoring && _tokens.hasSession;
  bool _guardianPinSetupAllowed = false;
  bool guardianPinSetupPending = false;

  /// 앱 시작 때·초대 합류 직후, 세션은 있는데 이 휴대폰에 잠금이 없으면 암호 만들기를 세운다.
  ///
  /// 로그인 직후 메모리에만 있던 대기 표시는 앱을 끄면 사라져, 만들기를 건너뛴 채
  /// 재시작하면 잠금 없이 보호자 홈이 열린다. 이룸이 휴대폰·역할 미정은 대상이 아니다.
  void restoreGuardianPinRequirement({required bool lockMissing}) {
    if (!lockMissing || !hasSession) return;
    if (_storage.isElumiDevice || !_storage.isOnboardingCompleted) return;
    if (_storage.selectedRole == 'elumi') return;
    guardianPinSetupPending = true;
    _guardianPinSetupAllowed = true;
  }

  void finishGuardianPinSetup() {
    guardianPinSetupPending = false;
    _guardianPinSetupAllowed = false;
  }

  /// URL만으로 잠금을 새로 만들 수 없게 성공한 보호자 로그인에서 한 번만 허가한다.
  bool consumeGuardianPinSetupPermit() {
    final allowed =
        _guardianPinSetupAllowed && hasSession && !_storage.isElumiDevice;
    _guardianPinSetupAllowed = false;
    return allowed;
  }

  /// 제공자로 로그인한다.
  ///
  /// 실패는 **결과에 담아 돌려준다.** 저장소 필드에 남겨 화면이 꺼내 보게 하면
  /// 요청이 겹칠 때 엉뚱한 실패가 딸려 나온다.
  ///
  /// [isPinRecovery]: 비밀암호를 잊어 다시 로그인하는 경우. 계정 확인까지 성공해야 암호를 지우고,
  /// 그 전에 실패·취소하면 로그인 상태와 암호가 그대로 남는다 (#1632)
  ///
  /// [onSdkCompleted]: 제공자 SDK 결과가 온 시점 (이후는 서버 교환)
  Future<AuthResult> signInWith(
    OAuthProvider provider, {
    bool isPinRecovery = false,
    void Function()? onSdkCompleted,
  }) async {
    _guardianPinSetupAllowed = false;
    final sdkResult = await _sdk.signIn(provider, isReauthRequired: isPinRecovery);
    onSdkCompleted?.call();

    switch (sdkResult) {
      case OAuthSdkCancelled():
        return const AuthResult(AuthOutcome.cancelled);
      case OAuthSdkFailure(code: final code):
        AppLogger.error('소셜 로그인', code);
        return const AuthResult(AuthOutcome.failedSdk);
      case OAuthSdkSuccess(token: final providerToken):
        return _exchange(
          () => _dio.post<Map<String, dynamic>>(
            '/api/auth/oauth/${provider.path}',
            data: {'token': providerToken},
          ),
          lastLoginProviderName: provider.name,
          isPinRecovery: isPinRecovery,
        );
    }
  }

  /// 테스트 계정 가입 (개발자 도구, 운영이 아닌 서버만 열림). 성공이면 null, 실패면 사유
  Future<AppFailure?> signUpTestAccount({
    required String username,
    required String password,
  }) async {
    try {
      await _dio.post<dynamic>(
        '/api/auth/signup',
        data: {'username': username, 'password': password},
      );
      return null;
    } catch (e) {
      return AppFailure.of(e);
    }
  }

  /// 테스트 계정 로그인: 아이디·비밀번호 > 우리 토큰 (이후 갈래는 소셜 로그인과 같음)
  Future<AuthResult> signInWithTestAccount({
    required String username,
    required String password,
  }) {
    return _exchange(
      () => _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'username': username, 'password': password},
      ),
    );
  }

  /// 로그인 요청 > 우리 토큰 저장 > 다음 화면 갈래. [lastLoginProviderName] 은 소셜 로그인만
  Future<AuthResult> _exchange(
    Future<Response<Map<String, dynamic>>> Function() requestTokens, {
    String? lastLoginProviderName,
    bool isPinRecovery = false,
  }) async {
    _guardianPinSetupAllowed = false;
    _isRestoring = true;
    final previousOwner =
        _storage.accountMemberId ??
        (_tokens is SecureTokenStore ? _tokens.previousMemberId : null);
    final previousProfile = _storage.selectedProfileId;
    final previousAccess = _tokens.accessToken;
    final previousRefresh = _tokens.refreshToken;
    var exchanged = false;
    try {
      final response = await requestTokens();

      final access = response.data?['accessToken']?.toString();
      final refresh = response.data?['refreshToken']?.toString();
      if (access == null ||
          access.isEmpty ||
          refresh == null ||
          refresh.isEmpty) {
        AppLogger.error('소셜 로그인', '서버 응답에 토큰이 없다');
        return const AuthResult(AuthOutcome.failedToken);
      }

      // 회원 복원이 끝나기 전 토큰을 영속화하면 재실행 시 새 토큰에 옛 프로필이 붙는다.
      exchanged = true;
      await _tokens.clear();
      final outcome = await _destinationResolver.resolve(
        previousOwner,
        previousProfile,
        access,
        isPinRecovery: isPinRecovery,
      );
      // 보호자 홈으로 가는데 이 휴대폰에 잠금이 없으면 암호 만들기 대기
      if (outcome == AuthOutcome.home) {
        guardianPinSetupPending = !await _storage.hasPin();
        _guardianPinSetupAllowed = guardianPinSetupPending;
      }
      if (lastLoginProviderName != null) {
        await _storage.setLastLoginProvider(lastLoginProviderName);
      }
      await _tokens.save(accessToken: access, refreshToken: refresh);
      return AuthResult(outcome);
    } on OtherAccountException {
      await _discardIncompleteSession();
      await _restorePreviousSession(previousOwner, previousAccess, previousRefresh);
      return const AuthResult(AuthOutcome.otherAccount);
    } on DioException catch (e) {
      if (exchanged) {
        await _discardIncompleteSession();
        if (isPinRecovery) await _restorePreviousSession(previousOwner, previousAccess, previousRefresh);
      }
      // 판정은 전역 인터셉터가 이미 해 뒀다. 여기서 본문을 다시 파싱하지 않는다.
      final failure = AppFailure.of(e);
      if (isOfflineFailure(failure)) {
        return AuthResult(AuthOutcome.offline, failure: failure);
      }

      // **서버가 무엇이 잘못됐는지 이미 알려줬다.** 상태 코드만 보고 뭉개면
      // 정지된 계정에게 "잠시 후 다시 해주세요"라고 안내하게 된다 — 사용자는
      // 될 때까지 다시 누른다.
      // 같은 이메일이 다른 제공자로 이미 가입된 경우. 서버가 이메일로 계정을
      // 합치지 않기 때문에 사용자에게 안내해야 한다.
      if (failure.server?.code == ServerErrorCode.oauthEmailConflict ||
          e.response?.statusCode == 409) {
        return AuthResult(AuthOutcome.emailConflict, failure: failure);
      }
      AppLogger.error('소셜 로그인 교환', e);
      return AuthResult(AuthOutcome.failedApi, failure: failure);
    } catch (e) {
      AppLogger.error('소셜 로그인 교환', e);
      if (exchanged) {
        await _discardIncompleteSession();
        if (isPinRecovery) await _restorePreviousSession(previousOwner, previousAccess, previousRefresh);
      }
      return AuthResult(AuthOutcome.failed, failure: AppFailure.of(e));
    } finally {
      _isRestoring = false;
    }
  }

  /// 암호 찾기 로그인이 중간에 실패: 계정이 바뀌기 전이면 쓰던 로그인 상태 복원
  Future<void> _restorePreviousSession(String? owner, String? access, String? refresh) async {
    if (access == null || refresh == null || _storage.accountMemberId != owner) return;
    try {
      await _tokens.save(accessToken: access, refreshToken: refresh);
    } catch (error) {
      AppLogger.error('이전 세션 복원', error);
    }
  }

  Future<void> _discardIncompleteSession() async {
    _guardianPinSetupAllowed = false;
    try {
      await _tokens.clear();
    } catch (error) {
      AppLogger.error('불완전 세션 삭제', error);
    }
  }

  /// 리프레시 토큰으로 액세스 토큰을 다시 받는다. [AuthInterceptor]가 401에서 부른다.
  Future<String?> refreshAccessToken() => _tokenRefresher.refresh();

  /// 로그아웃: 푸시 토큰 해제 > 서버 세션 끊기 > 로컬 지우기 (일과 알림 예약·토큰·저장값)
  ///
  /// **서버 요청이 실패해도 로컬은 반드시 지운다.** 로컬에 남으면 사용자는
  /// 로그아웃했다고 생각하는데 앱은 로그인 상태로 동작한다.
  Future<void> logout() async {
    finishGuardianPinSetup();
    // 푸시 해제 (로그아웃 요청 전, 실패해도 계속)
    await _unregisterPush?.call();
    final refresh = _tokens.refreshToken;
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _dio.post<dynamic>(
          '/api/auth/logout',
          data: {'refreshToken': refresh},
        );
      } catch (e) {
        AppLogger.error('로그아웃', e);
      }
    }
    await wipeLocalAccount(
      tokens: _tokens,
      storage: _storage,
      imageCache: _imageCache,
      resetRoutineReminders: _resetRoutineReminders,
    );
  }

  /// 회원삭제: 푸시 토큰 해제 > 서버 계정 삭제 > 로컬 지우기 (일과 알림 예약·토큰·저장값). 지워졌으면 null
  ///
  /// 로그아웃과 다르다. 로그아웃 후 같은 계정으로 다시 들어오면 데이터가 그대로지만,
  /// 회원삭제 후에는 같은 소셜 계정으로 로그인해도 **신규 가입**이 된다.
  ///
  /// **서버가 실패하면 로컬도 건드리지 않고 실패 사유를 돌려준다**.
  /// 계정이 서버에 그대로 있는데 로컬만 비우면, 사용자는 지워진 줄 알고 떠나고
  /// 실제로는 아무것도 지워지지 않는다. 되돌릴 수 없다고 안내한 동작은 됐는지
  /// 안 됐는지를 말해야 한다.
  ///
  /// 삭제는 됐는데 응답만 유실된 경우가 남지만, 그때는 다음 요청이 401을 맞고
  /// 갱신까지 실패해 세션 종료 경로로 빠진다. 그쪽에 맡긴다.
  /// null 이면 지워졌다. 실패하면 **서버가 알려준 이유**가 담겨 온다.
  Future<AppFailure?> deleteAccount() async {
    finishGuardianPinSetup();
    // 푸시 해제 (계정 삭제 전, 실패해도 계속)
    await _unregisterPush?.call();
    try {
      await _dio.delete<dynamic>('/api/member/me');
    } catch (e) {
      AppLogger.error('회원삭제', e);
      return AppFailure.of(e);
    }
    await wipeLocalAccount(
      tokens: _tokens,
      storage: _storage,
      imageCache: _imageCache,
      resetRoutineReminders: _resetRoutineReminders,
    );
    // 기기 범위라 clearAll 이 남기는 값: 지운 계정의 `최근 로그인` 배지 제거 (#1303)
    await _storage.clearLastLoginProvider();
    return null;
  }
}

final oAuthSdkProvider = Provider<OAuthSdk>((ref) => OAuthSdk());

/// 토큰 갱신 전용 인스턴스.
///
/// **인터셉터가 붙지 않은 Dio**를 쓴다. 갱신 요청이 401을 받았을 때 인터셉터가
/// 또 갱신을 부르면 재귀가 된다. 그리고 앱 전체에서 이 인스턴스 하나만 쓰므로
/// 동시 갱신을 묶는 장치가 실제로 동작한다.
final tokenRefresherProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: DioClient.create(),
    storage: ref.watch(localStorageProvider),
    tokens: ref.watch(tokenStoreProvider),
    sdk: ref.watch(oAuthSdkProvider),
    imageCache: ref.watch(cardImageDiskCacheProvider),
  );
});

/// 인증 저장소. 인터셉터가 붙은 [dioProvider]를 쓴다.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    dio: ref.watch(dioProvider),
    storage: ref.watch(localStorageProvider),
    tokens: ref.watch(tokenStoreProvider),
    sdk: ref.watch(oAuthSdkProvider),
    imageCache: ref.watch(cardImageDiskCacheProvider),
    // 호출 시점에 읽는다 (알림 기능이 인증을 읽으므로 만들 때 읽으면 순환)
    unregisterPush: () => ref.read(pushUnregisterProvider)(),
    resetRoutineReminders: () => ref.read(routineReminderResetProvider)(),
  )..restoreGuardianPinRequirement(lockMissing: ref.watch(startupLockMissingProvider));
});

/// 앱 시작 시점에 이 휴대폰 잠금이 없었는가. main 이 읽어 주입한다(비동기 읽기라 provider 안에서 못 함).
final startupLockMissingProvider = Provider<bool>((ref) => false);
