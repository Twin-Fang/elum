import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/logger/app_logger.dart';

final deviceOwnerCheckProvider = Provider<DeviceOwnerCheck>((ref) => DeviceOwnerCheck());

/// 휴대폰 주인 확인 (생체 또는 기기 잠금). 로그인 재인증을 강제할 수 없는 제공자의 암호 찾기에서 씀 (#1664)
class DeviceOwnerCheck {
  DeviceOwnerCheck([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// 확인 성공 true, 취소·실패 false. 잠금이 없는 휴대폰은 확인 수단이 없어 true (막으면 보호자가 영영 못 엶)
  Future<bool> confirm(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return true;
      return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noCredentialsSet) return true;
      AppLogger.error('[pin recovery] device check failed', e);
      return false;
    } on PlatformException catch (e) {
      AppLogger.error('[pin recovery] device check failed', e);
      return false;
    }
  }
}
