import '../../logger/app_logger.dart';
import '../local_storage.dart';
import '../storage_keys.dart';
import 'shared_prefs_access.dart';

/// 서버에서 받아 둔 값: 약관 전문, 대기·연출 시간값, Pro 판매 여부, 공지 숨김 (기기 범위)
/// SharedPrefsStorage 의 한 조각 (키 범위 분류는 StorageKeys)
mixin ServerCachePrefs on SharedPrefsAccess implements LocalStorage {
  @override
  String? get cachedClientTuningJson => prefs.getString(StorageKeys.cachedClientTuning);

  @override
  Future<void> setCachedClientTuningJson(String json) {
    AppLogger.storageWrite(StorageKeys.cachedClientTuning, json);
    return prefs.setString(StorageKeys.cachedClientTuning, json);
  }

  @override
  bool? get isCachedStoreSellingOpen => prefs.getBool(StorageKeys.cachedStoreSellingOpen);

  @override
  Future<void> setCachedStoreSellingOpen(bool isOpen) {
    AppLogger.storageWrite(StorageKeys.cachedStoreSellingOpen, isOpen);
    return prefs.setBool(StorageKeys.cachedStoreSellingOpen, isOpen);
  }

  @override
  String? get cachedConsentJson => prefs.getString(StorageKeys.cachedConsentDocuments);

  @override
  Future<void> setCachedConsentJson(String json) {
    // 약관 전문은 길다. 크기만 남긴다.
    AppLogger.storageWrite(StorageKeys.cachedConsentDocuments, '${json.length}B');
    return prefs.setString(StorageKeys.cachedConsentDocuments, json);
  }

  @override
  String? getNoticeHiddenJson(String noticeId) =>
      prefs.getString('${StorageKeys.noticeHiddenPrefix}$noticeId');

  @override
  Future<void> setNoticeHiddenJson(String noticeId, String json) {
    // 판과 기한 숫자뿐이라 값을 남겨도 된다
    AppLogger.storageWrite('${StorageKeys.noticeHiddenPrefix}$noticeId', json);
    return prefs.setString('${StorageKeys.noticeHiddenPrefix}$noticeId', json);
  }

  @override
  Future<void> clearNoticeHidden() async {
    for (final key in prefs.getKeys().where((k) => k.startsWith(StorageKeys.noticeHiddenPrefix)).toList()) {
      await prefs.remove(key);
    }
  }
}
