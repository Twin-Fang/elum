import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/consent_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/role_select_screen.dart';
import '../../features/onboarding/presentation/aba_intro_screen.dart';
import '../../features/onboarding/presentation/character_screen.dart';
import '../../features/onboarding/presentation/example_category_screen.dart';
import '../../features/onboarding/presentation/image_style_screen.dart';
import '../../features/onboarding/presentation/link_device_step_screen.dart';
import '../../features/onboarding/presentation/name_screen.dart';
import '../../features/onboarding/presentation/pin_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/profile/presentation/invite_enter_screen.dart';
import '../widgets/login_scene.dart';
import 'app_transitions.dart';
import 'routes.dart';

/// 시작·로그인·동의·역할 선택·온보딩.
List<RouteBase> entryRoutes() => [
  GoRoute(
    path: Routes.splash,
    // 로그아웃 등으로 다시 올 때 맥락이 바뀌므로 fade (첫 실행은 전환 없이 바로 뜸)
    pageBuilder: (context, state) => fadePage(
      state,
      const SplashScreen(),
      backdrop: const SplashPlainBackdrop(),
    ),
  ),

  // --- 로그인 ---
  // **fade를 쓴다. 슬라이드를 쓰면 글자가 두 번 보인다**.
  //
  // 시작 화면 로고가 넘어가기 직전 로그인 로고 자리로 올라간다 (#1535). 수평
  // 슬라이드는 두 로고를 가로로 어긋나게 겹치지만, fade 는 같은 자리의 로고가
  // 그대로 남고 문구·병아리·버튼만 떠오르는 것처럼 읽힌다.
  GoRoute(
    path: Routes.login,
    pageBuilder: (context, state) => fadePage(
      state,
      LoginScreen(
        isPinRecovery: state.uri.queryParameters[Routes.loginRecoverQuery] == '1',
      ),
      // 태블릿에서 폰 비율 열 바깥도 같은 배경으로 채운다
      backdrop: const LoginSceneBackdrop(),
    ),
  ),

  GoRoute(
    path: Routes.consent,
    pageBuilder: (context, state) => slidePage(state, const ConsentScreen()),
  ),
  GoRoute(
    path: Routes.roleSelect,
    pageBuilder: (context, state) => slidePage(state, const RoleSelectScreen()),
  ),

  // --- 온보딩 ---
  // 단계 진행은 수평 슬라이드 — 즉시 교체는 motion.md 금지 사항이다.
  GoRoute(
    path: Routes.onboardingAbaIntro,
    pageBuilder: (context, state) => slidePage(state, const AbaIntroScreen(isFromSettings: false)),
  ),
  GoRoute(
    path: Routes.onboardingName,
    pageBuilder: (context, state) => slidePage(state, const NameScreen()),
  ),
  GoRoute(
    path: Routes.onboardingExampleCategories,
    pageBuilder: (context, state) => slidePage(state, const ExampleCategoryScreen()),
  ),
  GoRoute(
    path: Routes.onboardingCharacter,
    pageBuilder: (context, state) => slidePage(state, const CharacterScreen()),
  ),
  // 초대 코드 넣기 — 새로 가입한 보호자가 이룸이 등록 대신 들어온다.
  GoRoute(
    path: Routes.inviteEnter,
    pageBuilder: (context, state) => slidePage(
      state,
      InviteEnterScreen(
        // 설정에서 연 것만 설정 계열 머리 (온보딩 · 초대 링크는 온보딩 머리)
        isOpenedFromSettings:
            state.uri.queryParameters[Routes.inviteEnterFromQuery] == Routes.inviteEnterFromSettingsValue,
      ),
    ),
  ),
  GoRoute(
    path: Routes.onboardingImageStyle,
    pageBuilder: (context, state) => slidePage(state, const ImageStyleScreen()),
  ),
  GoRoute(
    path: Routes.onboardingPin,
    pageBuilder: (context, state) => slidePage(state, const PinScreen()),
  ),
  // 이룸이 기기 연결 단계 (비밀암호·초대 합류 뒤, 기기가 이미 붙어 있으면 건너뜀)
  GoRoute(
    path: Routes.onboardingLinkDevice,
    pageBuilder: (context, state) => slidePage(state, const LinkDeviceStepScreen()),
  ),
];
