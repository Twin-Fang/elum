import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logger/app_logger.dart';
import '../storage/local_storage.dart';

/// 카드 읽기 배속 2단계: 보통 1.0 · 느리게 0.8 (음 높이는 그대로)
const normalReadingRate = 1.0;
const slowReadingRate = 0.8;

/// 카드 느리게 읽기 켜기/끄기. 보호자 설정·이룸이 설정이 같은 값 하나를 봄 (기본 꺼짐 = 보통)
class ChildSlowReadingOnNotifier extends Notifier<bool> {
  @override
  bool build() {
    try {
      return ref.read(localStorageProvider).isChildSlowReadingOn;
    } catch (e, st) {
      AppLogger.error('ChildSlowReadingOnNotifier.build', e, st);
      return false;
    }
  }

  Future<void> set(bool on) async {
    state = on;
    try {
      await ref.read(localStorageProvider).setChildSlowReadingOn(on);
    } catch (e, st) {
      // 저장이 안 돼도 이번 실행 동안은 바뀐 값을 씀
      AppLogger.error('ChildSlowReadingOnNotifier.set', e, st);
    }
  }
}

final childSlowReadingOnProvider =
    NotifierProvider<ChildSlowReadingOnNotifier, bool>(
      ChildSlowReadingOnNotifier.new,
    );
