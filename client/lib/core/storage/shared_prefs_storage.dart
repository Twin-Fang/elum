import 'package:shared_preferences/shared_preferences.dart';

import 'guardian_lock_store.dart';
import 'local_storage.dart';
import 'shared_prefs/device_guide_prefs.dart';
import 'shared_prefs/device_setting_prefs.dart';
import 'shared_prefs/home_suggestion_prefs.dart';
import 'shared_prefs/routine_data_prefs.dart';
import 'shared_prefs/server_cache_prefs.dart';
import 'shared_prefs/session_profile_prefs.dart';
import 'shared_prefs/shared_prefs_access.dart';
import 'storage_keys.dart';

/// SharedPreferences 기반 실제 구현: 보호자 잠금, 범위별 지우기, 키별 읽기·쓰기 조각 조립
/// 키별 읽기·쓰기는 shared_prefs/ 의 조각(mixin)이 맡음
class SharedPrefsStorage extends SharedPrefsAccess
    with
        SessionProfilePrefs,
        RoutineDataPrefs,
        ServerCachePrefs,
        DeviceGuidePrefs,
        HomeSuggestionPrefs,
        DeviceSettingPrefs
    implements LocalStorage {
  SharedPrefsStorage(super.prefs, {GuardianLockStore? lock}) : _lock = lock;

  GuardianLockStore? _lock;
  GuardianLockStore get _guardianLock => _lock ?? (throw StateError('E-PIN: installation not configured'));

  /// 설치 판정 뒤에만 평문 레거시 값을 이전한다. 재설치 잔존 암호는 폐기한다.
  Future<void> configureLock(String installationId, {required bool reset}) async {
    _lock = GuardianLockStore(installationId: installationId);
    if (reset) {
      await _guardianLock.clear();
    } else {
      final legacy = prefs.getString(StorageKeys.legacyGuardianPin);
      if (legacy != null && legacy.isNotEmpty && !await _guardianLock.hasPin()) {
        await _guardianLock.setPin(legacy);
      }
    }
    if (!await prefs.remove(StorageKeys.legacyGuardianPin)) throw StateError('E-PIN: legacy cleanup failed');
  }

  static Future<SharedPrefsStorage> create({GuardianLockStore? lock}) async {
    return SharedPrefsStorage(await SharedPreferences.getInstance(), lock: lock);
  }

  @override
  Future<void> setPin(String v) => _guardianLock.setPin(v);

  @override
  Future<bool> hasPin() => _guardianLock.hasPin();

  @override
  Future<bool> verifyPin(String pin) => _guardianLock.verifyPin(pin);

  @override
  Future<void> clearPin() => _guardianLock.clear();

  @override
  Future<void> clearChildProfile() async {
    for (final key in [
      StorageKeys.childNickname,
      StorageKeys.supportGoals,
      // 지운 이룸이의 예시를 다음 이룸이에 만들지 않게
      StorageKeys.pendingExampleCategories,
      StorageKeys.exampleSeedAttempts,
      StorageKeys.pendingExampleProfileId,
      StorageKeys.cardCharacter,
      StorageKeys.imageStyle,
      StorageKeys.onboardingCompleted,
      StorageKeys.selectedProfileId,
    ]) {
      await prefs.remove(key);
    }
    // 진행 기록·캐시도 이전 아이의 것이다
    for (final key in prefs.getKeys().where(
      (k) =>
          k.startsWith(StorageKeys.progressPrefix) ||
          k == StorageKeys.cachedTodayRoutines ||
          k == StorageKeys.cachedTodayRoutinesOwner,
    )) {
      await prefs.remove(key);
    }
  }

  @override
  Future<void> clearAll() async {
    // 앱이 쓰는 키만 지운다. prefs.clear()는 다른 패키지가 저장한 값까지
    // 날려 원인 모를 오작동을 만든다.
    //
    // 토큰도 함께 지운다 — 이것이 곧 로그아웃이다. 온보딩 값만 지우고 토큰이
    // 남으면 이전 계정의 일과가 새 이름과 섞여 보인다.
    await _guardianLock.clear();
    if (!await prefs.remove(StorageKeys.legacyGuardianPin)) throw StateError('E-PIN: legacy cleanup failed');
    // 계정 범위 키 전부 (분류표 한 곳 · 역할·이룸이 표식 포함: 이룸이 기기의 로그아웃은 곧 연결 끊기)
    await _removeAccountScopedKeys();
  }

  @override
  Future<void> clearAccountForElumiLink() =>
      _removeAccountScopedKeys(keptKeys: StorageKeys.keptOnElumiLinkKeys);

  /// 계정 범위 키·접두사 키 지우기 ([keptKeys] 제외, 로그아웃·연결 공통)
  Future<void> _removeAccountScopedKeys({
    List<String> keptKeys = const [],
  }) async {
    for (final key in StorageKeys.accountScopedKeys) {
      if (keptKeys.contains(key)) continue;
      await prefs.remove(key);
    }
    for (final key in prefs.getKeys().where(
      (k) => StorageKeys.accountScopedKeyPrefixes.any(k.startsWith),
    )) {
      await prefs.remove(key);
    }
  }
}
