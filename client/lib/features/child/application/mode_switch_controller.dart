import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_storage.dart';

final modeSwitchControllerProvider =
    Provider<ModeSwitchController>((ref) => ModeSwitchController(ref));

/// 화면 전환 암호 화면이 쓰는 저장소 호출을 모았다.
class ModeSwitchController {
  ModeSwitchController(this._ref);

  final Ref _ref;

  Future<bool> hasPin() => _ref.read(localStorageProvider).hasPin();

  bool get isElumiDevice => _ref.read(localStorageProvider).isElumiDevice;

  Future<bool> verifyPin(String entered) =>
      _ref.read(localStorageProvider).verifyPin(entered);

  /// 비밀암호를 맞힌 뒤 보호자 화면 잠금 풀기 (이동보다 먼저, #1632)
  Future<void> unlockGuardian() =>
      _ref.read(localStorageProvider).setResumeOnElumiScreen(false);
}
