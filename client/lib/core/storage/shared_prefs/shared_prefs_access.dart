import 'package:shared_preferences/shared_preferences.dart';

/// 저장 조각(mixin)들이 함께 쓰는 SharedPreferences 보관
/// SharedPrefsStorage 가 상속해 조각마다 같은 prefs 를 읽고 씀
abstract class SharedPrefsAccess {
  SharedPrefsAccess(this.prefs);

  final SharedPreferences prefs;
}
