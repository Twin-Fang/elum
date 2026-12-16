import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/child/application/mode_switch_controller.dart';
import 'features/ads/data/ad_consent.dart';
import 'core/app_status/app_status_gate.dart';
import 'core/app_status/app_status_repository.dart';
import 'core/app_status/store_selling.dart';
import 'core/config/client_tuning.dart';
import 'core/dev/dev_locale_override.dart';
import 'core/dev/dev_tools_overlay.dart';
import 'core/l10n/app_l10n.dart';
import 'core/l10n/current_l10n.dart';
import 'core/logger/app_logger.dart';
import 'core/layout/adaptive_screen_scale.dart';
import 'core/layout/app_text_scale.dart';
import 'core/network/session_expiry.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/elum_state_icon.dart';
import 'core/widgets/elum_toast.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/child/application/sync_triggers.dart';
import 'features/link/application/link_code_intake.dart';
import 'features/link/application/link_reset.dart';
import 'features/child/application/child_routine_notifier.dart';
import 'features/credit/application/credit_start_gate.dart';
import 'features/guardian/presentation/routine_start_entry.dart';
import 'features/lock_screen/application/lock_screen_route_opener.dart';
import 'features/lock_screen/application/widget_check_processor.dart';
import 'core/lock_screen/home_widget_bridge.dart';
import 'core/lock_screen/lock_screen_bridge.dart';
import 'features/guardian/application/routine_providers.dart';
import 'features/notification/application/push_message_router.dart';
import 'features/notification/application/push_token_registrar.dart';
import 'features/profile/application/invite_inbox.dart';
import 'features/profile/application/invite_link_intake.dart';
import 'features/profile/presentation/invite_link_host.dart';
import 'features/subscription/application/plan_paywall_entry.dart';
import 'features/talk/application/talk_post_link_intake.dart';
import 'core/storage/local_storage.dart';
import 'app/dio_provider.dart';
import 'core/router/routes.dart';

class ElumApp extends ConsumerStatefulWidget {
  const ElumApp({super.key});

  @override
  ConsumerState<ElumApp> createState() => _ElumAppState();
}

class _ElumAppState extends ConsumerState<ElumApp> {
  // 라우터는 앱 수명 동안 하나만 유지한다.
  // build마다 새로 만들면 화면 전환 시 스택이 초기화된다.
  late final GoRouter _router = createRouter(
    // 온보딩 미완료 상태로 보호자·아동 화면에 들어오는 것을 막는다
    isOnboardingCompleted: () =>
        ref.read(localStorageProvider).isOnboardingCompleted,
    // 세션이 없으면 로그인 화면으로 되돌린다 — 로그아웃·회원삭제 후 재진입을 막는다
    hasToken: () => ref.read(authRepositoryProvider).hasSession,
    requiresGuardianPinSetup: () =>
        ref.read(authRepositoryProvider).guardianPinSetupPending,
    // 이룸이 화면으로 넘겨 둔 보호자 휴대폰 > 비밀암호 전에는 보호자 화면 잠금 (#1632)
    isHandedToElumi: () => ref.read(localStorageProvider).resumeOnElumiScreen,
    // 이룸이 휴대폰은 로그인이 아니라 연결로 붙는다
    isElumiDevice: () => ref.read(localStorageProvider).isElumiDevice,
    // 역할을 고르기 전에는 보호자·이룸이 어느 쪽 화면도 열지 않는다
    hasRole: () => ref.read(localStorageProvider).selectedRole != null,
    // 앱이 꺼져 있다 초대 링크로 열릴 때. 켜져 있을 때는 아래 InviteLinkHost 가 먼저 받는다.
    onInviteLink: (link) => _inviteIntake.accept(link),
    // 같은 경우의 이룸이 휴대폰 연결 암호 링크
    onLinkCodeLink: (link) => _linkCodeIntake.accept(link),
    // 같은 경우의 이야기 글 링크
    onTalkPostLink: (link) => _talkPostIntake.accept(link),
  );

  // 연결 암호 링크의 코드를 로그인·역할 선택 뒤 암호 넣기 화면까지 맡겨 둔다.
  late final LinkCodeIntake _linkCodeIntake = LinkCodeIntake(
    inbox: ref.read(linkCodeInboxProvider),
    hasSession: () => ref.read(authRepositoryProvider).hasSession,
    isElumiDevice: () => ref.read(localStorageProvider).isElumiDevice,
    topLocation: () =>
        _router.routerDelegate.currentConfiguration.lastOrNull?.matchedLocation,
    // 첫 화면이 그려지기 전일 수 있어 다음 프레임에 띄운다 (초대 링크 안내와 같은 이유).
    onNotice: (notice) {
      WidgetsBinding.instance
        ..addPostFrameCallback(
          (_) => showElumToastOn(
            _messengerKey.currentState,
            switch (notice) {
              LinkCodeNotice.alreadyLinked => appL10n.linkRejectedAlreadyLinked,
              LinkCodeNotice.openOnElumiPhone =>
                appL10n.linkRejectedOnGuardianPhone,
            },
            // 링크를 받지 않은 이유 안내 (성공 아님)
            state: ElumStateKind.info,
          ),
        )
        ..ensureVisualUpdate();
    },
  );

  // 초대 링크를 알맞은 때에 입력 화면으로 이어 준다.
  late final InviteLinkIntake _inviteIntake = InviteLinkIntake(
    inbox: ref.read(inviteInboxProvider),
    isElumiDevice: () => ref.read(localStorageProvider).isElumiDevice,
    hasSession: () => ref.read(authRepositoryProvider).hasSession,
    // 위에 쌓은 화면까지 센 맨 위 화면 — 설정 하위 화면 위에 입력 화면을 얹지 않는다
    topLocation: () =>
        _router.routerDelegate.currentConfiguration.lastOrNull?.matchedLocation,
    open: () => _router.push(Routes.inviteEnter),
    // 앱이 꺼져 있다 열린 링크는 첫 화면이 그려지기 전일 수 있어 다음 프레임에 띄운다.
    // 켜져 있는 앱은 가만히 있으면 프레임이 없어 콜백이 다음 터치까지 밀리므로 프레임을 요청한다.
    onElumiDeviceRejected: () {
      WidgetsBinding.instance
        ..addPostFrameCallback(
          (_) => showElumToastOn(
            _messengerKey.currentState,
            appL10n.inviteRejectedOnElumiDevice,
            state: ElumStateKind.info,
          ),
        )
        ..ensureVisualUpdate();
    },
  );

  // 이야기 글 링크를 보호자 홈·이야기에 닿았을 때 글 상세로 이어 준다.
  late final TalkPostLinkIntake _talkPostIntake = TalkPostLinkIntake(
    isElumiDevice: () => ref.read(localStorageProvider).isElumiDevice,
    hasSession: () => ref.read(authRepositoryProvider).hasSession,
    topLocation: () =>
        _router.routerDelegate.currentConfiguration.lastOrNull?.matchedLocation,
    open: (postId) => _router.push(Routes.guardianTalkPostOf(postId)),
    // 초대 링크 안내와 같은 이유로 다음 프레임에 띄우고 프레임을 요청한다
    onElumiDeviceRejected: () {
      WidgetsBinding.instance
        ..addPostFrameCallback(
          (_) => showElumToastOn(
            _messengerKey.currentState,
            appL10n.talkPostLinkRejectedOnElumiDevice,
            state: ElumStateKind.info,
          ),
        )
        ..ensureVisualUpdate();
    },
  );

  /// 잠금화면·알림에서 연 경로 구독 (Android, 앱 수명 동안)
  StreamSubscription<String>? _lockScreenRouteSubscription;
  StreamSubscription<String>? _homeWidgetRouteSubscription;
  WidgetCheckProcessor? _widgetCheckProcessor;

  /// 컨텍스트 없이 토스트를 띄우기 위한 키 — 초대 링크는 화면 밖에서 들어온다.
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// 화면 이동마다: 푸시 대기 이동 확인 > 마지막 화면 기억
  void _onRouteChanged() {
    ref.read(pushMessageRouterProvider).onRouteChanged();
    _rememberScreen();
  }

  /// 보호자 휴대폰이 지금 어느 화면에 있는지 남긴다.
  ///
  /// 이룸이 화면으로 가는 길이 여럿이라(보호자 홈 버튼·일과 완료 뒤 등) 화면마다 저장하면
  /// 하나를 빠뜨리기 쉽다. 라우터가 옮길 때마다 여기 한 곳에서 본다.
  void _rememberScreen() {
    final storage = ref.read(localStorageProvider);
    // 이룸이 전용 휴대폰은 늘 이룸이 화면이다 — 따로 기억할 것이 없다
    if (storage.isElumiDevice) return;
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    final bool onElumi;
    if (path == Routes.child || path.startsWith('${Routes.child}/')) {
      onElumi = true;
    } else if (path == Routes.guardian ||
        path.startsWith('${Routes.guardian}/')) {
      onElumi = false;
    } else {
      // 모드 전환·설정 밖 화면은 어느 쪽도 아니다. 마지막 값을 그대로 둔다.
      return;
    }
    storage.setResumeOnElumiScreen(onElumi).catchError((Object e) {
      // 저장에 실패해도 화면은 그대로 쓸 수 있다. 다음에 켤 때 보호자 홈이 열릴 뿐이다.
      AppLogger.error('E-SCREEN-SAVE 마지막 화면 저장', e);
    });
  }

  /// 푸시로 화면을 열어도 되는 때의 루트 네비게이터 컨텍스트 (보호자 화면 안일 때만, 아니면 null)
  BuildContext? _contextIfInGuardianArea() {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    final isInGuardianArea =
        path == Routes.guardian || path.startsWith('${Routes.guardian}/');
    return isInGuardianArea
        ? _router.routerDelegate.navigatorKey.currentContext
        : null;
  }

  /// 위젯 「빠른 만들기」: 크레딧 확인 > 일과 만들기 시작 (보호자 화면 안일 때만, #1465)
  Future<void> _startRoutineCreationFromWidget() async {
    final blocked = await creditBlocksRoutineStart(ref);
    final context = _contextIfInGuardianArea();
    if (context == null || !context.mounted) return;
    await continueRoutineStart(context, ref, blocked);
  }

  /// 이룸이 기기 푸시로 일과를 열어도 되는 때의 루트 네비게이터 컨텍스트 (이룸이 화면 안일 때만, 아니면 null)
  BuildContext? _contextIfInElumiArea() {
    final path = _router.routerDelegate.currentConfiguration.uri.path;
    final isInElumiArea =
        path == Routes.child || path.startsWith('${Routes.child}/');
    return isInElumiArea
        ? _router.routerDelegate.navigatorKey.currentContext
        : null;
  }

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_onRouteChanged);
    // 추적 허용(ATT)은 광고 요청이 아니라 앱을 열자마자 묻는다. 광고가 안 뜨는 경로로 쓰는
    // 사람도 팝업을 보게 하려는 것이다. 첫 프레임을 그린 뒤 불러야 팝업이 뜬다.
    // 이룸이 전용 휴대폰은 광고를 보여 주지 않으므로 묻지 않는다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ref.read(localStorageProvider).isElumiDevice) return;
      AdConsent.requestOnLaunch();
      // 끝나지 않은 스토어 결제를 서버에 다시 확인 (판매 스위치·로그인 조건은 안에서 봄)
      startStorePurchaseSync(ref);
    });
    // 잠금화면 카드의 앱 열기·시작하기 > 홈 · 일과 카드 (켜진 앱·막 켠 앱 모두)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _lockScreenRouteSubscription = startLockScreenRouteOpener(
        bridge: ref.read(lockScreenBridgeProvider),
        router: _router,
        isElumiDevice: () => ref.read(localStorageProvider).isElumiDevice,
        loadTodayRoutines: () => ref.read(todayRoutinesProvider.future),
      );
      // 홈 화면 위젯을 눌러 연 경로 (iOS·Android, #1465)
      _homeWidgetRouteSubscription = startHomeWidgetRouteOpener(
        bridge: ref.read(homeWidgetBridgeProvider),
        router: _router,
        isElumiDevice: () => ref.read(localStorageProvider).isElumiDevice,
        loadTodayRoutines: () => ref.read(todayRoutinesProvider.future),
        markCardChecked: (routine, card) =>
            ref.read(childRoutineProvider.notifier).markCheckedFromWidget(routine: routine, card: card),
        startRoutineCreation: _startRoutineCreationFromWidget,
        isHandedToElumi: () => ref.read(localStorageProvider).resumeOnElumiScreen,
        unlockGuardian: () => ref.read(modeSwitchControllerProvider).unlockGuardian(),
      );
      // 위젯에서 체크해 둔 카드 > 진행 기록 (이룸이 기기, #1465 2단계)
      _widgetCheckProcessor = WidgetCheckProcessor(
        bridge: ref.read(homeWidgetBridgeProvider),
        isElumiDevice: () => ref.read(localStorageProvider).isElumiDevice,
        loadTodayRoutines: () => ref.read(todayRoutinesProvider.future),
        markChecked: (routine, card) =>
            ref.read(childRoutineProvider.notifier).markCheckedFromWidget(routine: routine, card: card),
      )..start();
    });
    // 로그인한 보호자 기기면 푸시 토큰을 서버에 맞춤 (첫 프레임을 막지 않음, 조건·실패는 안에서 처리)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(pushTokenRegistrarProvider).syncRegistration());
      ref
          .read(pushMessageRouterProvider)
          .start(
            readyContext: _contextIfInGuardianArea,
            readyElumiContext: _contextIfInElumiArea,
          );
    });
  }

  @override
  void dispose() {
    _lockScreenRouteSubscription?.cancel();
    _homeWidgetRouteSubscription?.cancel();
    _widgetCheckProcessor?.dispose();
    _router.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 세션이 끝나면 로그인으로 되돌린다.
    //
    // 라우터 가드는 **화면을 옮길 때**만 평가된다. 홈에 머무는 중에 토큰이 만료되면
    // 가드가 다시 불리지 않아, 서버 요청은 전부 401인데 화면은 캐시로 정상처럼
    // 남아 있었다. 그래서 신호를 듣고 여기서 직접 옮긴다.
    // 서버가 준 대기·연출 시간값을 받자마자 적용하고 다음 실행을 위해 저장한다.
    // 관리자 화면에서 고친 값이 앱을 다시 올리지 않아도 반영된다.
    ref.listen(appStatusProvider, (previous, next) {
      // Pro 판매 스위치도 다음 실행용으로 저장 (#1132)
      cacheServerStoreSelling(
        next.value?.status.isStoreSellingOpen,
        storage: ref.read(localStorageProvider),
      );
      final tuning = next.value?.status.tuning;
      if (tuning == null) return;
      applyServerTuning(
        tuning,
        dio: ref.read(dioProvider),
        storage: ref.read(localStorageProvider),
      );
    });

    ref.listen<int>(sessionExpiryProvider, (previous, next) async {
      if (previous == null || next <= previous) return;
      await handleSessionExpired(
        router: _router,
        container: ProviderScope.containerOf(context),
      );
    });

    // 켜져 있는 앱에 들어오는 초대 링크를 라우터보다 먼저 받는다 — MaterialApp.router 위에 둔다.
    return InviteLinkHost(
      router: _router,
      intake: _inviteIntake,
      linkIntake: _linkCodeIntake,
      talkPostIntake: _talkPostIntake,
      child: _buildApp(),
    );
  }

  Widget _buildApp() {
    // 언어 관련 인자는 AppL10n 한 곳에서 만든다 — 개발자 도구 강제 언어의 게이트도 거기서 건다.
    final l10n = AppL10n.routerArgs(
      forcedLocale: ref.watch(devLocaleOverrideProvider),
      inner: (context, child) => SyncTriggers(
        // 동기화 트리거는 라우터·오버레이와 무관하므로 가장 바깥에 둔다
        // 개발자 도구는 앱 상태 게이트 바깥 (점검·강제 업데이트 화면에서도 흉내를 끌 수 있게)
        child: DevToolsOverlay(
          // 오버레이는 GoRouter보다 위에 있어 context로 라우터를 찾지 못한다.
          // 라우터를 들고 있는 여기서 이동 방법을 넘겨준다.
          onNavigate: _router.go,
          // 견본 공지 팝업을 띄울 화면 (라우터 Navigator)
          navigatorContext: () =>
              _router.routerDelegate.navigatorKey.currentContext,
          // 상태 복사에 담을 지금 화면 경로
          currentLocation: () =>
              _router.routerDelegate.currentConfiguration.uri.toString(),
          child: AppStatusGate(
            // 점검 중이거나 너무 낮은 버전이면 여기서 화면을 대신 그린다.
            // 확인하지 못하면 그대로 통과시키므로 평소에는 비용이 없다.
            child: child ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );

    return AdaptiveScreenScale(
      // Figma 프레임 크기(iPhone 16). 이 기준으로 .w/.h/.sp가 계산되므로
      // 화면 코드에서 Figma 좌표를 그대로 쓸 수 있다.
      // 태블릿(창 폭 600dp 이상)은 창에 맞춰 배율이 정해진다.
      baseDesignSize: const Size(393, 852),
      minTextAdapt: true,
      builder: (context, child) => MaterialApp.router(
        onGenerateTitle: l10n.onGenerateTitle,
        theme: AppTheme.light,
        locale: l10n.locale,
        supportedLocales: l10n.supportedLocales,
        localizationsDelegates: l10n.localizationsDelegates,
        localeListResolutionCallback: l10n.localeListResolutionCallback,
        routerConfig: _router,
        scaffoldMessengerKey: _messengerKey,
        debugShowCheckedModeBanner: false,
        // 개발자 도구를 모든 화면 위에 얹는다. 화면별 코드는 건드리지 않는다.
        // 글자 배율: 시스템 글자 크기(시안보다 작게는 안 줄임) × 폰 폭 비례 (AppTextScale)
        builder: (context, child) =>
            AppTextScale(child: l10n.builder(context, child)),
      ),
    );
  }
}
