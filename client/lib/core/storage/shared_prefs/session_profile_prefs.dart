import '../../logger/app_logger.dart';
import '../local_storage.dart';
import '../storage_keys.dart';
import 'shared_prefs_access.dart';

/// 로그인 세션과 이룸이 프로필: 계정 식별, 호칭, 온보딩 결과, 토큰, 역할, 이룸이 기기 표식
/// SharedPrefsStorage 의 한 조각 (키 범위 분류는 StorageKeys)
mixin SessionProfilePrefs on SharedPrefsAccess implements LocalStorage {
  @override
  String? get accountMemberId => prefs.getString(StorageKeys.accountMemberId);

  @override
  Future<void> setAccountMemberId(String id) => prefs.setString(StorageKeys.accountMemberId, id);

  @override
  String? get nickname {
    final value = prefs.getString(StorageKeys.childNickname);
    AppLogger.storageRead(StorageKeys.childNickname, value);
    return value;
  }

  @override
  Future<void> setNickname(String v) {
    AppLogger.storageWrite(StorageKeys.childNickname, v);
    return prefs.setString(StorageKeys.childNickname, v);
  }

  @override
  String? get familyTimeZoneId => prefs.getString(StorageKeys.familyTimeZoneId);

  @override
  Future<void> setFamilyTimeZoneId(String v) => prefs.setString(StorageKeys.familyTimeZoneId, v);

  @override
  String? get lastLoginProvider {
    final value = prefs.getString(StorageKeys.lastLoginProvider);
    AppLogger.storageRead(StorageKeys.lastLoginProvider, value);
    return value;
  }

  @override
  Future<void> setLastLoginProvider(String v) {
    AppLogger.storageWrite(StorageKeys.lastLoginProvider, v);
    return prefs.setString(StorageKeys.lastLoginProvider, v);
  }

  @override
  Future<void> clearLastLoginProvider() {
    AppLogger.storageWrite(StorageKeys.lastLoginProvider, null);
    return prefs.remove(StorageKeys.lastLoginProvider);
  }

  @override
  List<String> get goals {
    final value = prefs.getStringList(StorageKeys.supportGoals) ?? const [];
    AppLogger.storageRead(StorageKeys.supportGoals, value);
    return value;
  }

  @override
  Future<void> setGoals(List<String> v) {
    AppLogger.storageWrite(StorageKeys.supportGoals, v);
    return prefs.setStringList(StorageKeys.supportGoals, v);
  }

  @override
  List<String> get pendingExampleCategories {
    final categories =
        prefs.getStringList(StorageKeys.pendingExampleCategories) ?? const [];
    AppLogger.storageRead(StorageKeys.pendingExampleCategories, categories);
    return categories;
  }

  @override
  Future<void> setPendingExampleCategories(List<String> v) {
    AppLogger.storageWrite(StorageKeys.pendingExampleCategories, v);
    return prefs.setStringList(StorageKeys.pendingExampleCategories, v);
  }

  @override
  String? get pendingExampleProfileId =>
      prefs.getString(StorageKeys.pendingExampleProfileId);

  @override
  Future<void> setPendingExampleProfileId(String? v) async {
    AppLogger.storageWrite(StorageKeys.pendingExampleProfileId, v ?? '');
    if (v == null) {
      await prefs.remove(StorageKeys.pendingExampleProfileId);
    } else {
      await prefs.setString(StorageKeys.pendingExampleProfileId, v);
    }
  }

  @override
  int get exampleSeedAttempts => prefs.getInt(StorageKeys.exampleSeedAttempts) ?? 0;

  @override
  Future<void> setExampleSeedAttempts(int v) {
    AppLogger.storageWrite(StorageKeys.exampleSeedAttempts, '$v');
    return prefs.setInt(StorageKeys.exampleSeedAttempts, v);
  }

  @override
  String? get character {
    final value = prefs.getString(StorageKeys.cardCharacter);
    AppLogger.storageRead(StorageKeys.cardCharacter, value);
    return value;
  }

  @override
  Future<void> setCharacter(String v) {
    AppLogger.storageWrite(StorageKeys.cardCharacter, v);
    return prefs.setString(StorageKeys.cardCharacter, v);
  }

  @override
  String? get imageStyle {
    final value = prefs.getString(StorageKeys.imageStyle);
    AppLogger.storageRead(StorageKeys.imageStyle, value);
    return value;
  }

  @override
  Future<void> setImageStyle(String v) {
    AppLogger.storageWrite(StorageKeys.imageStyle, v);
    return prefs.setString(StorageKeys.imageStyle, v);
  }

  @override
  bool get isOnboardingCompleted {
    final value = prefs.getBool(StorageKeys.onboardingCompleted) ?? false;
    AppLogger.storageRead(StorageKeys.onboardingCompleted, value);
    return value;
  }

  @override
  Future<void> setOnboardingCompleted(bool v) {
    AppLogger.storageWrite(StorageKeys.onboardingCompleted, v);
    return prefs.setBool(StorageKeys.onboardingCompleted, v);
  }

  @override
  String? get selectedProfileId {
    final value = prefs.getString(StorageKeys.selectedProfileId);
    return (value == null || value.isEmpty) ? null : value;
  }

  @override
  Future<void> setSelectedProfileId(String v) {
    AppLogger.storageWrite(StorageKeys.selectedProfileId, v);
    return prefs.setString(StorageKeys.selectedProfileId, v);
  }

  @override
  Future<void> clearSelectedProfileId() {
    AppLogger.storageDelete(StorageKeys.selectedProfileId);
    return prefs.remove(StorageKeys.selectedProfileId);
  }

  @override
  String? get accessToken {
    final value = prefs.getString(StorageKeys.accessToken);
    AppLogger.storageRead(StorageKeys.accessToken, value != null ? '***' : null);
    return value;
  }

  @override
  Future<void> setAccessToken(String v) {
    AppLogger.storageWrite(StorageKeys.accessToken, '***');
    return prefs.setString(StorageKeys.accessToken, v);
  }

  @override
  Future<void> clearAccessToken() {
    AppLogger.storageDelete(StorageKeys.accessToken);
    return prefs.remove(StorageKeys.accessToken);
  }

  @override
  bool get isElumiDevice => prefs.getBool(StorageKeys.elumiDevice) ?? false;

  @override
  Future<void> setElumiDevice(bool v) async {
    AppLogger.storageWrite(StorageKeys.elumiDevice, '$v');
    await prefs.setBool(StorageKeys.elumiDevice, v);
  }

  @override
  bool get isElumiLinkLost => prefs.getBool(StorageKeys.elumiLinkLost) ?? false;

  @override
  Future<void> setElumiLinkLost(bool v) async {
    AppLogger.storageWrite(StorageKeys.elumiLinkLost, '$v');
    await prefs.setBool(StorageKeys.elumiLinkLost, v);
  }

  @override
  String? get selectedRole => prefs.getString(StorageKeys.selectedRole);

  @override
  Future<void> setSelectedRole(String v) async =>
      prefs.setString(StorageKeys.selectedRole, v);

  @override
  Future<void> clearSelectedRole() async => prefs.remove(StorageKeys.selectedRole);

  @override
  bool get resumeOnElumiScreen => prefs.getBool(StorageKeys.resumeOnElumiScreen) ?? false;

  @override
  Future<void> setResumeOnElumiScreen(bool v) async {
    // 화면을 옮길 때마다 불린다. 같은 값이면 쓰지 않는다 — 로그만 쌓인다.
    if (resumeOnElumiScreen == v) return;
    AppLogger.storageWrite(StorageKeys.resumeOnElumiScreen, '$v');
    await prefs.setBool(StorageKeys.resumeOnElumiScreen, v);
  }
}
