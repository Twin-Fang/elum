import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/app_destination.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/login_scene.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../auth/application/auth_session_controller.dart';
import '../application/splash_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/logger/app_logger.dart';

/// Figma `스플래시` (1022:4415) — 서비스 진입 화면.
///
/// 그림은 [_SplashCanvas]가 그린다. 이 화면은 **언제 어디로 넘길지**만 맡는다.
///
/// **로그인 화면과 그림을 나눠 가진다**. 시작 화면은 로고 한 장이라 장면을
/// 공유하지 않는다.
///
/// 시작 화면을 건너뛸지 판단한다.
///
/// 이미 로그인했고 온보딩도 끝났다면 갈 곳이 하나로 정해져 있다. 그런데도 버튼을
/// 한 번 더 누르게 하면, 매일 여는 사용자에게 의미 없는 탭이 계속 쌓인다.
@visibleForTesting
bool shouldSkipSplash({
  required bool hasSession,
  required bool onboardingCompleted,
  bool isElumiDevice = false,
}) => hasSession && (onboardingCompleted || isElumiDevice);

/// 시작 화면에서 다음 화면으로 못 넘어갔을 때 보이는 식별자
const splashNavigationFailureCode = 'E-SPLASH-NAV';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  /// 연출이 자리를 잡을 만큼만 기다린다. 더 길면 기다리는 화면이 된다.
  static const _autoAdvanceAfter = Duration(milliseconds: 1700);

  /// 넘어가기 직전 로고가 로그인 로고 자리로 올라가기 시작하는 때 (이동 시간만큼 앞당김, #1535)
  static final _logoRaiseAfter = _autoAdvanceAfter - AppMotion.slow;

  Timer? _advance;
  Timer? _logoRaise;

  /// 로고가 로그인 로고 자리로 올라갔는가: 로그인으로 갈 때만 켬 (로고 두 개가 겹쳐 보이지 않게)
  bool _isLogoRaised = false;

  /// 라우터 이동에 실패했는가: 켜지면 로고 대신 에러 코드와 재시도를 보임
  bool _hasNavigationFailed = false;

  /// 실패한 이동의 재시도 (같은 목적지를 다시 계산해 이동)
  void _retryNavigation() {
    setState(() => _hasNavigationFailed = false);
    try {
      _goTo(_destination());
    } catch (e, stack) {
      // 목적지 계산 실패도 에러 화면으로 되돌림
      AppLogger.error('[splash] retry destination failed', e, stack);
      if (mounted) setState(() => _hasNavigationFailed = true);
    }
  }

  @override
  void initState() {
    super.initState();

    // 갈 곳이 정해진 사용자는 이 화면에 머물 이유가 없다.
    // build가 아니라 첫 프레임 뒤에 옮긴다 — 빌드 도중 라우팅하면 예외가 난다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final splash = ref.read(splashControllerProvider);
      final skip = shouldSkipSplash(
        hasSession: ref.read(authSessionControllerProvider).hasSession,
        onboardingCompleted: splash.isOnboardingCompleted,
        isElumiDevice: splash.isElumiDevice,
      );
      if (skip) {
        _goTo(_destination());
        return;
      }
      // 처음 오는 사람은 연출을 보고 **저절로** 다음 화면으로 넘어간다.
      //
      // 누를 것이 하나뿐인 버튼은 다음에 뭐가 나오는지 말해 주지 않으면서
      // 한 번 더 누르게만 만들므로 두지 않는다.
      if (_destination() == Routes.login) {
        _logoRaise = Timer(_logoRaiseAfter, () {
          if (mounted) setState(() => _isLogoRaised = true);
        });
      }
      _advance = Timer(_autoAdvanceAfter, () {
        if (!mounted) return;
        _goTo(_destination());
      });
    });
  }

  String _destination() => homeFor(ProviderScope.containerOf(context, listen: false));

  /// context.go()만으로는 DevToolsOverlay 레이어에서 라우터를 찾지 못한다.
  void _goTo(String route) {
    try {
      final router = GoRouter.of(context);
      // 연결 암호 넣기는 **뒤로 갈 수 있어야 한다**. go로 바로 띄우면
      // 스택이 비어 pop이 실패하므로, 돌아갈 화면을 깔고 그 위에 얹는다.
      if (route == Routes.linkEnter) {
        goToLinkEnter(
          router,
          hasSession: ref.read(authSessionControllerProvider).hasSession,
        );
        return;
      }
      router.go(route);
    } catch (e, stack) {
      // 이동 실패 (예외도 기록) > 에러 코드와 재시도 노출
      AppLogger.error('[splash] start navigation failed', e, stack);
      if (mounted) setState(() => _hasNavigationFailed = true);
    }
  }

  @override
  void dispose() {
    _advance?.cancel();
    _logoRaise?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasNavigationFailed) {
      return Scaffold(
        backgroundColor: context.colors.splashPlain,
        body: ElumErrorView(
          message: context.l10n.commonScreenNotFound,
          errorCode: splashNavigationFailureCode,
          onRetry: _retryNavigation,
        ),
      );
    }
    return Scaffold(body: _SplashCanvas(isLogoRaised: _isLogoRaised));
  }
}

/// Figma `스플래시`(1022:4415) — **단색 배경 위에 로고 하나뿐이다.**
///
/// 병아리도 `오늘의 하루,`도 없다. 그 그림은 로그인 화면(`238:1808`·`1022:4333`)
/// 것이고, 시작 화면은 1.7초 뒤 사라지므로 읽을 것을 얹지 않는다.
///
/// **등장 연출을 걸지 않는다.** 머무는 시간이 짧아 페이드를 넣으면 로고가 다 뜨기도
/// 전에 화면이 넘어간다.
/// 로그인으로 넘어가기 직전에는 로고가 로그인 화면 로고 자리로 올라감 > fade 동안 로고가 한 자리에 하나로 보임 (#1535)
class _SplashCanvas extends StatelessWidget {
  const _SplashCanvas({required this.isLogoRaised});

  /// 로고가 로그인 로고 자리(LoginSceneLayout.logoTop)로 올라갔는가
  final bool isLogoRaised;

  /// 로고 자리 — 시안 실측 (115, 396) 164×60.
  static const _logoLeft = 115.0;
  static const _logoTop = 396.0;
  static const _logoWidth = 164.0;

  /// 로고를 읽어 주는 이름.
  ///
  /// 이 화면에는 **글자가 하나도 없다.** 이름을 안 주면 화면 낭독기에 아무것도
  /// 읽히지 않아 "빈 화면"으로 들린다. 실기기 E2E 도 이 이름으로 이 화면이
  /// 떴는지 안다 — 없으면 앱이 뜨기 전에 셔터가 내려가 홈 화면이 찍힌다.
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.splashPlain,
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.slow,
            curve: AppMotion.decelerate,
            left: _logoLeft.w,
            top: (isLogoRaised ? LoginSceneLayout.ofThisPlatform.logoTop : _logoTop).h,
            child: SvgPicture.asset(
              AppAssets.logo,
              width: _logoWidth.w,
              semanticsLabel: context.l10n.onboardingSplashLogoLabel,
            ),
          ),
        ],
      ),
    );
  }
}
