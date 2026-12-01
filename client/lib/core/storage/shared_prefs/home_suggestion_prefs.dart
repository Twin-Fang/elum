import 'dart:convert';

import '../../logger/app_logger.dart';
import '../local_storage.dart';
import '../storage_keys.dart';
import 'shared_prefs_access.dart';

/// 보호자 홈 권유와 축하: 첫 체험 권유, 종류별 권유 기록, 크레딧 부족 카드, 자동 보내기 권유, 축하 기록 (계정 범위)
/// SharedPrefsStorage 의 한 조각 (키 범위 분류는 StorageKeys)
mixin HomeSuggestionPrefs on SharedPrefsAccess implements LocalStorage {
  @override
  bool get hasCelebratedFirstSend => prefs.getBool(StorageKeys.firstSendCelebrated) ?? false;

  @override
  Future<void> setHasCelebratedFirstSend(bool hasCelebrated) async {
    AppLogger.storageWrite(StorageKeys.firstSendCelebrated, '$hasCelebrated');
    await prefs.setBool(StorageKeys.firstSendCelebrated, hasCelebrated);
  }

  @override
  Set<String> get celebratedStreakMilestoneKeys =>
      (prefs.getStringList(StorageKeys.celebratedStreakMilestones) ?? const <String>[]).toSet();

  @override
  Future<void> setCelebratedStreakMilestoneKeys(Set<String> celebratedKeys) async {
    AppLogger.storageWrite(StorageKeys.celebratedStreakMilestones, celebratedKeys.toList());
    await prefs.setStringList(StorageKeys.celebratedStreakMilestones, celebratedKeys.toList());
  }

  @override
  DateTime? get firstTryEncourageDismissedAt {
    final raw = prefs.getString(StorageKeys.firstTryEncourageDismissedAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<void> setFirstTryEncourageDismissedAt(DateTime at) async {
    final raw = at.toIso8601String();
    AppLogger.storageWrite(StorageKeys.firstTryEncourageDismissedAt, raw);
    await prefs.setString(StorageKeys.firstTryEncourageDismissedAt, raw);
  }

  @override
  Map<String, DateTime> get homeSuggestionShownAtByKind {
    final raw = prefs.getString(StorageKeys.homeSuggestionShownAtByKind);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final entry in decoded.entries) entry.key: ?DateTime.tryParse('${entry.value}'),
      };
    } on FormatException catch (e) {
      // 깨진 값은 기록 없음으로 봄 (권유가 다시 나올 수 있을 뿐)
      AppLogger.error('storage', e, null, {'key': StorageKeys.homeSuggestionShownAtByKind});
      return const {};
    }
  }

  @override
  Future<void> setHomeSuggestionShownAtByKind(Map<String, DateTime> shownAtByKind) async {
    final raw = jsonEncode({
      for (final entry in shownAtByKind.entries) entry.key: entry.value.toIso8601String(),
    });
    AppLogger.storageWrite(StorageKeys.homeSuggestionShownAtByKind, raw);
    await prefs.setString(StorageKeys.homeSuggestionShownAtByKind, raw);
  }

  @override
  Set<String> get homeSuggestionDismissedKeys =>
      (prefs.getStringList(StorageKeys.homeSuggestionDismissedKeys) ?? const <String>[]).toSet();

  @override
  Future<void> setHomeSuggestionDismissedKeys(Set<String> dismissedKeys) async {
    AppLogger.storageWrite(StorageKeys.homeSuggestionDismissedKeys, dismissedKeys.toList());
    await prefs.setStringList(StorageKeys.homeSuggestionDismissedKeys, dismissedKeys.toList());
  }

  @override
  String? get lowCreditNoticeDismissedPeriod => prefs.getString(StorageKeys.lowCreditNoticeDismissedPeriod);

  @override
  Future<void> setLowCreditNoticeDismissedPeriod(String period) async {
    AppLogger.storageWrite(StorageKeys.lowCreditNoticeDismissedPeriod, period);
    await prefs.setString(StorageKeys.lowCreditNoticeDismissedPeriod, period);
  }

  @override
  String? get homeAutoSendUpsellFirstShownDay => prefs.getString(StorageKeys.homeAutoSendUpsellFirstShownDay);

  @override
  Future<void> setHomeAutoSendUpsellFirstShownDay(String day) async {
    AppLogger.storageWrite(StorageKeys.homeAutoSendUpsellFirstShownDay, day);
    await prefs.setString(StorageKeys.homeAutoSendUpsellFirstShownDay, day);
  }

  @override
  bool get isHomeAutoSendUpsellClosed => prefs.getBool(StorageKeys.homeAutoSendUpsellClosed) ?? false;

  @override
  Future<void> setHomeAutoSendUpsellClosed(bool isClosed) async {
    AppLogger.storageWrite(StorageKeys.homeAutoSendUpsellClosed, '$isClosed');
    await prefs.setBool(StorageKeys.homeAutoSendUpsellClosed, isClosed);
  }

  @override
  String? get homeUpsellShownRecord => prefs.getString(StorageKeys.homeUpsellShownRecord);

  @override
  Future<void> setHomeUpsellShownRecord(String record) async {
    AppLogger.storageWrite(StorageKeys.homeUpsellShownRecord, record);
    await prefs.setString(StorageKeys.homeUpsellShownRecord, record);
  }
}
