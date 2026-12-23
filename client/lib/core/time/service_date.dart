/// 서비스 날짜: 서버가 "오늘"을 정하는 달력 (Asia/Seoul, 서머타임 없음) (#1741)
/// 같은 값: `android/.../ElumWidgetState.kt`, `ios/ElumHomeWidget/ElumWidgetModel.swift`
const serviceUtcOffset = Duration(hours: 9);

/// 시각 > 서비스 날짜 (연·월·일만)
DateTime serviceDateOf(DateTime instant) {
  final serviceTime = instant.toUtc().add(serviceUtcOffset);
  return DateTime(serviceTime.year, serviceTime.month, serviceTime.day);
}
