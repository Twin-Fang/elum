import '../../logger/app_logger.dart';
import '../local_storage.dart';
import '../storage_keys.dart';
import 'shared_prefs_access.dart';

/// 이 기기에서 본 안내 기록: 알림 권한 안내, 업데이트 권유, 코치마크, 가이드 팁, 스토어 별점 요청
/// SharedPrefsStorage 의 한 조각 (키 범위 분류는 StorageKeys)
mixin DeviceGuidePrefs on SharedPrefsAccess implements LocalStorage {
  @override
  bool get hasAskedPushPermission =>
      prefs.getBool(StorageKeys.hasAskedPushPermission) ?? false;

  @override
  Future<void> setHasAskedPushPermission(bool v) async {
    AppLogger.storageWrite(StorageKeys.hasAskedPushPermission, '$v');
    await prefs.setBool(StorageKeys.hasAskedPushPermission, v);
  }

  @override
  DateTime? get pushPermissionNudgedAt {
    final raw = prefs.getString(StorageKeys.pushPermissionNudgedAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> setPushPermissionNudgedAt(DateTime at) async {
    final raw = at.toIso8601String();
    AppLogger.storageWrite(StorageKeys.pushPermissionNudgedAt, raw);
    await prefs.setString(StorageKeys.pushPermissionNudgedAt, raw);
  }

  @override
  bool get isPushPermissionIntroSeen =>
      prefs.getBool(StorageKeys.pushPermissionIntroSeen) ?? false;

  @override
  Future<void> setPushPermissionIntroSeen(bool isSeen) async {
    AppLogger.storageWrite(StorageKeys.pushPermissionIntroSeen, '$isSeen');
    await prefs.setBool(StorageKeys.pushPermissionIntroSeen, isSeen);
  }

  @override
  String? get updateSuggestionShownRecord =>
      prefs.getString(StorageKeys.updateSuggestionShown);

  @override
  Future<void> setUpdateSuggestionShownRecord(String record) async {
    AppLogger.storageWrite(StorageKeys.updateSuggestionShown, record);
    await prefs.setString(StorageKeys.updateSuggestionShown, record);
  }

  @override
  bool get isHomeCoachSeen => prefs.getBool(StorageKeys.homeCoachSeen) ?? false;

  @override
  Future<void> setHomeCoachSeen(bool v) async {
    AppLogger.storageWrite(StorageKeys.homeCoachSeen, '$v');
    await prefs.setBool(StorageKeys.homeCoachSeen, v);
  }

  @override
  bool get isLinkDeviceSuggestionDismissed => prefs.getBool(StorageKeys.linkDeviceSuggestionDismissed) ?? false;

  @override
  Future<void> setLinkDeviceSuggestionDismissed(bool isDismissed) async {
    AppLogger.storageWrite(StorageKeys.linkDeviceSuggestionDismissed, '$isDismissed');
    await prefs.setBool(StorageKeys.linkDeviceSuggestionDismissed, isDismissed);
  }

  @override
  bool get isManageCoachSeen => prefs.getBool(StorageKeys.manageCoachSeen) ?? false;

  @override
  Future<void> setManageCoachSeen(bool isSeen) async {
    AppLogger.storageWrite(StorageKeys.manageCoachSeen, '$isSeen');
    await prefs.setBool(StorageKeys.manageCoachSeen, isSeen);
  }

  @override
  bool get isGroupCoachSeen => prefs.getBool(StorageKeys.groupCoachSeen) ?? false;

  @override
  Future<void> setGroupCoachSeen(bool isSeen) async {
    AppLogger.storageWrite(StorageKeys.groupCoachSeen, '$isSeen');
    await prefs.setBool(StorageKeys.groupCoachSeen, isSeen);
  }

  @override
  bool get isCardReviewCoachSeen =>
      prefs.getBool(StorageKeys.cardReviewCoachSeen) ?? false;

  @override
  Future<void> setCardReviewCoachSeen(bool isSeen) async {
    AppLogger.storageWrite(StorageKeys.cardReviewCoachSeen, '$isSeen');
    await prefs.setBool(StorageKeys.cardReviewCoachSeen, isSeen);
  }

  @override
  bool get isCardReviewScheduleCoachSeen =>
      prefs.getBool(StorageKeys.cardReviewScheduleCoachSeen) ?? false;

  @override
  Future<void> setCardReviewScheduleCoachSeen(bool isSeen) async {
    AppLogger.storageWrite(StorageKeys.cardReviewScheduleCoachSeen, '$isSeen');
    await prefs.setBool(StorageKeys.cardReviewScheduleCoachSeen, isSeen);
  }

  @override
  Future<void> resetCoachMarks() async {
    for (final key in [
      StorageKeys.homeCoachSeen,
      StorageKeys.manageCoachSeen,
      StorageKeys.groupCoachSeen,
      StorageKeys.cardReviewCoachSeen,
      StorageKeys.cardReviewScheduleCoachSeen,
    ]) {
      AppLogger.storageWrite(key, 'reset');
      await prefs.remove(key);
    }
  }

  @override
  List<String> get dismissedGuideTipSlugs => prefs.getStringList(StorageKeys.dismissedGuideTipSlugs) ?? const [];

  @override
  Future<void> setDismissedGuideTipSlugs(List<String> slugs) {
    AppLogger.storageWrite(StorageKeys.dismissedGuideTipSlugs, slugs);
    return prefs.setStringList(StorageKeys.dismissedGuideTipSlugs, slugs);
  }

  @override
  List<String> get storeReviewCompletedDays =>
      prefs.getStringList(StorageKeys.storeReviewCompletedDays) ?? const [];

  @override
  Future<void> setStoreReviewCompletedDays(List<String> days) async {
    AppLogger.storageWrite(StorageKeys.storeReviewCompletedDays, days.join(','));
    await prefs.setStringList(StorageKeys.storeReviewCompletedDays, days);
  }

  @override
  bool get hasRequestedStoreReview =>
      prefs.getBool(StorageKeys.storeReviewRequested) ?? false;

  @override
  Future<void> setHasRequestedStoreReview(bool isRequested) async {
    AppLogger.storageWrite(StorageKeys.storeReviewRequested, '$isRequested');
    await prefs.setBool(StorageKeys.storeReviewRequested, isRequested);
  }
}
