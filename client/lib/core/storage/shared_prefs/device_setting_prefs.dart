import '../../logger/app_logger.dart';
import '../local_storage.dart';
import '../storage_keys.dart';
import 'shared_prefs_access.dart';

/// 이 기기의 사용 설정: 이룸이 진동, 칭찬 소리, 느리게 읽기, 화면 켜 두기, 이야기 보기 방식
/// SharedPrefsStorage 의 한 조각 (키 범위 분류는 StorageKeys)
mixin DeviceSettingPrefs on SharedPrefsAccess implements LocalStorage {
  @override
  bool get isChildHapticOn => prefs.getBool(StorageKeys.childHapticOn) ?? true;

  @override
  Future<void> setChildHapticOn(bool v) async {
    AppLogger.storageWrite(StorageKeys.childHapticOn, '$v');
    await prefs.setBool(StorageKeys.childHapticOn, v);
  }

  @override
  bool get isChildPraiseSoundOn => prefs.getBool(StorageKeys.childPraiseSoundOn) ?? true;

  @override
  Future<void> setChildPraiseSoundOn(bool v) async {
    AppLogger.storageWrite(StorageKeys.childPraiseSoundOn, '$v');
    await prefs.setBool(StorageKeys.childPraiseSoundOn, v);
  }

  @override
  bool get isChildSlowReadingOn => prefs.getBool(StorageKeys.childSlowReadingOn) ?? false;

  @override
  Future<void> setChildSlowReadingOn(bool v) async {
    AppLogger.storageWrite(StorageKeys.childSlowReadingOn, '$v');
    await prefs.setBool(StorageKeys.childSlowReadingOn, v);
  }

  @override
  bool get isChildScreenAwakeOn =>
      prefs.getBool(StorageKeys.childScreenAwakeOn) ?? true;

  @override
  Future<void> setChildScreenAwakeOn(bool v) async {
    AppLogger.storageWrite(StorageKeys.childScreenAwakeOn, '$v');
    await prefs.setBool(StorageKeys.childScreenAwakeOn, v);
  }

  @override
  bool get isTalkGridView => prefs.getBool(StorageKeys.talkGridView) ?? true;

  @override
  Future<void> setTalkGridView(bool isGridView) async {
    AppLogger.storageWrite(StorageKeys.talkGridView, '$isGridView');
    await prefs.setBool(StorageKeys.talkGridView, isGridView);
  }
}
