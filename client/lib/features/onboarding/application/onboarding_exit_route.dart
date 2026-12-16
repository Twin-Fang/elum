import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/router/routes.dart';
import '../../../core/storage/local_storage.dart';
import '../../auth/application/auth_session_controller.dart';
import '../../link/application/linked_device_check.dart';

final onboardingExitRouteProvider = Provider<OnboardingExitRoute>(OnboardingExitRoute.new);

/// 온보딩 끝 순서: 이룸이 기기 연결 단계 > 보호자 홈 (알림 켜기 안내는 홈 위 시트·창, 코치마크 전 #1455)
/// 비밀암호 저장 뒤 · 초대 코드 합류 뒤(암호가 없으면 만들기 먼저) · 연결 단계 뒤가 모두 여기서 다음 자리를 받음
class OnboardingExitRoute {
  OnboardingExitRoute(this._ref);

  final Ref _ref;

  /// 이룸이가 준비된 직후: 비밀암호가 없으면(초대 합류) 만들기 먼저. 기기가 이미 붙어 있으면 연결 단계 건너뜀 (모르면 보여 줌, 건너뛸 수 있는 단계)
  Future<String> resolveAfterProfileReady() async {
    if (!await _hasPin()) {
      // 방금 인증해 합류한 보호자에게 만들기 허가 (보호자 화면은 만들 때까지 닫힘)
      _ref.read(authSessionControllerProvider).requireGuardianPinSetup();
      return Routes.guardianPinCreateAfterJoin;
    }
    final bool? hasDevice;
    try {
      hasDevice = await _ref.read(linkedDeviceCheckProvider)();
    } catch (e, stack) {
      AppLogger.error('onboarding', e, stack, {'step': 'linkCheck'});
      return Routes.onboardingLinkDevice;
    }
    if (hasDevice == true) return resolveAfterLinkStep();
    return Routes.onboardingLinkDevice;
  }

  /// 읽지 못하면 없는 것으로 봄 (만들기 화면이 다시 확인)
  Future<bool> _hasPin() async {
    try {
      return await _ref.read(localStorageProvider).hasPin();
    } catch (e, stack) {
      AppLogger.error('onboarding', e, stack, {'step': 'pinCheck'});
      return false;
    }
  }

  /// 연결 단계를 지난 뒤 (연결함 · 나중에): 보호자 홈
  Future<String> resolveAfterLinkStep() async => Routes.guardian;
}
