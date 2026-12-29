import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/current_l10n.dart';
import '../../../core/sound/child_reading_speed.dart';
import '../data/speech_service.dart';

/// 설정에서 읽기 속도 고르기: 저장 > 읽던 소리 멈춤 > 고른 속도로 견본 한 문장
Future<void> chooseSlowReading(WidgetRef ref, bool isSlow) async {
  final speech = ref.read(speechServiceProvider);
  await ref.read(childSlowReadingOnProvider.notifier).set(isSlow);
  await speech.stop();
  await speech.speak(appL10n.readingSpeedSample, language: appL10n.localeName);
}
