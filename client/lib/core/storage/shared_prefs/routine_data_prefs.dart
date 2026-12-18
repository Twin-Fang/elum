import '../../logger/app_logger.dart';
import '../local_storage.dart';
import '../storage_keys.dart';
import 'shared_prefs_access.dart';

/// 일과 데이터: 카드 진행 기록, 서버 반영 대기열, 오늘 일과 캐시, 일과 알림, 이야기 일과 표시
/// SharedPrefsStorage 의 한 조각 (키 범위 분류는 StorageKeys)
mixin RoutineDataPrefs on SharedPrefsAccess implements LocalStorage {
  @override
  String? getRoutineProgressJson(String routineId) =>
      prefs.getString('${StorageKeys.progressPrefix}$routineId');

  @override
  Future<void> setRoutineProgressJson(String routineId, String json) {
    // 카드 id 집합뿐이라 로그에 남겨도 원문은 없다
    AppLogger.storageWrite('${StorageKeys.progressPrefix}$routineId', json);
    return prefs.setString('${StorageKeys.progressPrefix}$routineId', json);
  }

  @override
  Future<void> removeRoutineProgress(String routineId) {
    AppLogger.storageDelete('${StorageKeys.progressPrefix}$routineId');
    return prefs.remove('${StorageKeys.progressPrefix}$routineId');
  }

  @override
  List<String> get pendingSyncRoutineIds =>
      prefs.getStringList(StorageKeys.pendingSyncRoutineIds) ?? const [];

  @override
  Future<void> setPendingSyncRoutineIds(List<String> ids) {
    AppLogger.storageWrite(StorageKeys.pendingSyncRoutineIds, ids);
    return prefs.setStringList(StorageKeys.pendingSyncRoutineIds, ids);
  }

  @override
  String? get cachedTodayRoutinesJson {
    // 받은 회원 <-> 지금 회원 (다르면 캐시 없음으로 읽음)
    if (prefs.getString(StorageKeys.cachedTodayRoutinesOwner) != accountMemberId) return null;
    return prefs.getString(StorageKeys.cachedTodayRoutines);
  }

  @override
  Future<void> setCachedTodayRoutinesJson(
    String json, {
    required String? ownerMemberId,
  }) async {
    // 받은 회원과 지금 회원이 다르면 쓰지 않음 (계정 전환 중 늦게 온 응답)
    if (ownerMemberId != accountMemberId) {
      AppLogger.storageWrite(StorageKeys.cachedTodayRoutines, 'skipped: owner changed');
      return;
    }
    // 호출부가 원문 계열 키를 뺀 JSON 만 넘긴다. 그래도 값은 로그에 찍지 않는다.
    AppLogger.storageWrite(StorageKeys.cachedTodayRoutines, '${json.length}B');
    if (ownerMemberId == null) {
      await prefs.remove(StorageKeys.cachedTodayRoutinesOwner);
    } else {
      await prefs.setString(StorageKeys.cachedTodayRoutinesOwner, ownerMemberId);
    }
    await prefs.setString(StorageKeys.cachedTodayRoutines, json);
  }

  @override
  Future<void> clearCachedTodayRoutines() async {
    AppLogger.storageDelete(StorageKeys.cachedTodayRoutines);
    await prefs.remove(StorageKeys.cachedTodayRoutines);
    await prefs.remove(StorageKeys.cachedTodayRoutinesOwner);
  }

  @override
  String? get routineRemindersJson => prefs.getString(StorageKeys.routineReminders);

  @override
  Future<void> setRoutineRemindersJson(String json) async {
    AppLogger.storageWrite(StorageKeys.routineReminders, 'len=${json.length}');
    await prefs.setString(StorageKeys.routineReminders, json);
  }

  @override
  List<String> get talkImportedSeenRoutineIds =>
      prefs.getStringList(StorageKeys.talkImportedSeenRoutineIds) ?? const [];

  @override
  Future<void> setTalkImportedSeenRoutineIds(List<String> routineIds) {
    AppLogger.storageWrite(StorageKeys.talkImportedSeenRoutineIds, routineIds);
    return prefs.setStringList(StorageKeys.talkImportedSeenRoutineIds, routineIds);
  }

  @override
  List<String> get talkShareHintDismissedRoutineIds =>
      prefs.getStringList(StorageKeys.talkShareHintDismissedRoutineIds) ?? const [];

  @override
  Future<void> setTalkShareHintDismissedRoutineIds(List<String> routineIds) {
    AppLogger.storageWrite(StorageKeys.talkShareHintDismissedRoutineIds, routineIds);
    return prefs.setStringList(
      StorageKeys.talkShareHintDismissedRoutineIds,
      routineIds,
    );
  }
}
