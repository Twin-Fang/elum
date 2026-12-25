import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/config/client_tuning.dart';
import 'core/dev/dev_log_buffer.dart';
import 'core/dev/app_restart.dart';
import 'core/dev/dev_log_file.dart';
import 'core/dev/dev_server_store.dart';
import 'core/logger/app_diagnostics.dart';
import 'core/logger/app_logger.dart';
import 'core/notifications/routine_reminder_reset_hook.dart';
import 'core/push/push_unregister_hook.dart';
import 'core/push/firebase_bootstrap.dart';
import 'core/server_address/assigned_server_address_store.dart';
import 'core/state/provider_retry.dart';
import 'core/storage/local_storage.dart';
import 'core/storage/token_store.dart';
import 'core/storage/installation_store.dart';
import 'core/l10n/l10n_context.dart';
import 'core/layout/adaptive_screen_scale.dart';
import 'core/theme/app_theme.dart';
import 'core/time/service_date.dart';
import 'core/widgets/elum_error_view.dart';
import 'core/widgets/routine_preview_hook.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/oauth_sdk.dart';
import 'features/guardian/presentation/widgets/library_group_tile.dart';
import 'features/guardian/presentation/widgets/library_routine_tile.dart';
import 'features/notification/application/push_token_registrar.dart';
import 'features/reminder/application/routine_reminder_controller.dart';
import 'core/layout/orientation_policy.dart';
import 'core/storage/shared_prefs_storage.dart';

// 잠금화면 엔진 진입점을 앱 빌드에 포함 (main 에서 닿지 않는 라이브러리는 AOT 컴파일에서 빠짐)
export 'main_lock_screen.dart' show lockScreenMain;

Future<void> main() async {
  AppLogger.appStarted();

  WidgetsFlutterBinding.ensureInitialized();

  // 폰은 세로만, 태블릿은 네 방향 (네이티브가 풀려 있어도 폰이 가로로 돌지 않게)
  await OrientationPolicy.apply();

  // 처리하지 못한 오류·생명주기·연결 상태 기록. 가능한 한 일찍 건다.
  AppDiagnostics.install();

  // 환경변수를 먼저 읽는다 — 저장소·네트워크가 설정값에 의존한다.
  await AppConfig.load();

  // 푸시(FCM) 준비. 실패해도 앱은 계속 시작한다.
  // 저장소·토큰 읽기와 겹쳐 돌리고 첫 화면(runApp) 직전에 기다림 (서로 의존 없음, 첫 프레임 앞당김)
  final firebaseReady = initializeFirebase();

  // 실기기·릴리스 빌드에는 콘솔이 없다. 앱 안에서 로그를 보려면 미리 가로채야
  // 하므로 초기화 직후에 건다.
  // 개발자 도구를 켠 빌드에서만 로그를 붙잡는다.
  // 파일(2MB 상한)에도 남겨 앱이 죽어도 직전 로그가 남는다.
  // 파일 열기가 실패해도 앱 시작을 막지 않는다 — 로그는 보조 수단이다.
  if (AppConfig.showDevTools) {
    await DevLogFile.init();
    DevLogBuffer.install();
    // 개발자 도구에서 고른 서버 주소 (첫 Dio 생성 전)
    await DevServerStore.applySavedApiBaseUrl();
  }
  // 서버가 지정해 저장해 둔 주소 (첫 Dio 생성 전, 개발자 도구 지정이 있으면 그쪽이 먼저, #831)
  await AssignedServerAddressStore.applySavedApiBaseUrl();

  // 저장소는 앱 시작 시 한 번만 초기화하고 provider로 주입한다.
  final storage = await SharedPrefsStorage.create();
  AppLogger.storageRead('SharedPreferences', 'initialized');
  useFamilyTimeZone(storage.familyTimeZoneId);

  // 지난번 서버에서 받은 시간값으로 시작한다. 서버에 닿기 전 첫 요청(Dio 생성)부터
  // 이 값을 쓴다. 한 번도 받은 적 없으면 코드 기본값 그대로다.
  final cachedTuning = ClientTuning.tryParseJson(
    storage.cachedClientTuningJson,
  );
  if (cachedTuning != null) {
    AppConfig.applyTuning(cachedTuning, source: TuningSource.cached);
  }

  // 토큰은 보안 저장소에 있어 읽기가 비동기다. 첫 화면이 세션 유무를 바로
  // 판단할 수 있도록 여기서 미리 읽어 메모리에 올린다.
  late final SecureTokenStore tokens;
  var lockMissing = false;
  // 실패하면 이 단계의 오류 코드를 보여 준다
  var stage = StartupStage.installation;
  try {
    final installationId = await const InstallationStore().load();
    stage = StartupStage.tokens;
    tokens = SecureTokenStore(
      installationId: installationId,
      allowLegacyMigration: canMigrateLegacyInstallation(storage),
    );
    await tokens.load();
    stage = StartupStage.lock;
    await storage.configureLock(
      installationId,
      reset: tokens.installationChanged,
    );
    try {
      lockMissing = !await storage.hasPin();
    } catch (error) {
      // 잠금 기록이 깨졌으면 새로 만들 수 없다 — 기존 동작대로 둔다.
      AppLogger.error('잠금 확인', error);
    }
    stage = StartupStage.reset;
    if (tokens.installationChanged) {
      // 큐와 프로필은 회원 대조까지 보존하되 연결 상태로 로그인을 우회하지 못하게 한다.
      await storage.setElumiDevice(false);
      await storage.setElumiLinkLost(false);
      await storage.clearSelectedRole();
      await storage.setResumeOnElumiScreen(false);
      await storage.setOnboardingCompleted(false);
    }
  } catch (error) {
    AppLogger.error('설치 세션 초기화 (${stage.errorCode})', error);
    runApp(InstallationRetryApp(onRetry: main, errorCode: stage.errorCode));
    return;
  }

  // 세션 주입 (디버그 빌드 전용). 로그인 뒤 화면을 실기기로 확인하기 위한 통로다.
  // 이미 세션이 있으면 건드리지 않는다 — 실제 로그인을 덮어쓰면 안 된다.
  if (!tokens.hasSession && AppConfig.devRefreshToken.isNotEmpty) {
    await tokens.save(
      accessToken: AppConfig.devAccessToken,
      refreshToken: AppConfig.devRefreshToken,
    );
    debugPrint('[QA] .env의 토큰으로 세션을 주입했습니다 (디버그 빌드 전용)');
  }

  // 카카오 SDK는 초기화 전에 로그인을 부르면 예외가 난다.
  // 실패해도 다른 제공자는 동작해야 하므로 앱 시작을 막지 않는다.
  await OAuthSdk.initialize();
  await firebaseReady;

  runApp(
    // 개발자 도구가 서버를 바꾸거나 서버가 새 주소를 주면 이 아래를 통째로 다시 만든다
    AppRestart(
      builder: (_) => ProviderScope(
        // 실패한 provider 를 저절로 다시 부르지 않는다 — 실패를 40초 늦게 보여 줬다.
        retry: elumProviderRetry,
        overrides: [
          localStorageProvider.overrideWithValue(storage),
          tokenStoreProvider.overrideWithValue(tokens),
          startupLockMissingProvider.overrideWithValue(lockMissing),
          // 로그아웃·회원삭제·이룸이 기기 전환 직전 푸시 토큰 해제 (인증·연결 data 가 알림을 직접 모르므로 여기서 연결)
          pushUnregisterProvider.overrideWith(
            (ref) =>
                ref.read(pushTokenRegistrarProvider).unregisterBeforeSignOut,
          ),
          // 다른 계정 로그인·로그아웃·탈퇴·이룸이 기기 연결 때 일과 알림 예약 취소 (부를 때마다 지금 알림 상태를 읽음)
          routineReminderResetProvider.overrideWith(
            (ref) => () => ref
                .read(routineReminderProvider.notifier)
                .forgetPreviousAccountReminders(),
          ),
          // 이야기 올리기·가져오기의 일과 그림 (이야기 화면이 일과관리 화면 층을 직접 모르므로 여기서 연결)
          routineThumbnailBuilderProvider.overrideWithValue(
            (routine) => LibraryRoutineThumbnail(routine: routine),
          ),
          routineGroupPreviewBuilderProvider.overrideWithValue(
            (routines) => RoutineGroupPreviewGrid(routines: routines),
          ),
        ],
        child: const ElumApp(),
      ),
    ),
  );
}

/// 앱 시작 단계별 오류 코드 4개 (제보를 받았을 때 어느 단계가 실패했는지)
enum StartupStage {
  /// 설치 표식 읽기
  installation('E-INSTALL'),

  /// 보안 저장소 토큰 읽기
  tokens('E-TOKEN'),

  /// 잠금(PIN) 저장소 설정
  lock('E-LOCK'),

  /// 설치가 바뀐 뒤 연결·역할 상태 초기화
  reset('E-RESET');

  const StartupStage(this.errorCode);

  final String errorCode;
}

/// 설치 표식 확인 실패 화면: 인증·잠금 화면 대신 오류 안내와 다시 시도만 보여준다
/// ProviderScope·라우터 이전 단계라 테마·화면 배율·번역만 직접 감싼다
class InstallationRetryApp extends StatefulWidget {
  const InstallationRetryApp({
    required this.onRetry,
    required this.errorCode,
    super.key,
  });
  final Future<void> Function() onRetry;

  /// 실패한 시작 단계의 오류 코드 ([StartupStage.errorCode])
  final String errorCode;
  @override
  State<InstallationRetryApp> createState() => _InstallationRetryAppState();
}

class _InstallationRetryAppState extends State<InstallationRetryApp> {
  bool _isRetrying = false;

  Future<void> _onRetryPressed() async {
    if (_isRetrying) return; // 진행 중 중복 호출 차단
    setState(() => _isRetrying = true);
    try {
      await widget.onRetry();
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) => AdaptiveScreenScale(
    baseDesignSize: const Size(393, 852),
    minTextAdapt: true,
    builder: (context, child) => MaterialApp(
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Center(
              child: ElumErrorView(
                message: context.l10n.installationRetryTitle,
                description: context.l10n.installationRetryMessage,
                actionLabel: context.l10n.installationRetryButton,
                errorCode: widget.errorCode,
                onRetry: _onRetryPressed,
                isRetrying: _isRetrying,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
