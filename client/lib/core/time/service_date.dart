import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// 서비스 날짜: 서버가 "오늘"을 정하는 달력 = 가족 시간대 (#1741, #1744)
/// 같은 값: `android/.../ElumWidgetState.kt`, `ios/ElumHomeWidget/ElumWidgetModel.swift` (요약의 timeZone)
const defaultFamilyTimeZoneId = 'Asia/Seoul';

// 기본 시간대(서머타임 없음)는 시간대 DB 없이 계산
const _defaultUtcOffset = Duration(hours: 9);

String _familyTimeZoneId = defaultFamilyTimeZoneId;
tz.Location? _familyLocation;

/// 지금 적용 중인 가족 시간대 id
String get familyTimeZoneId => _familyTimeZoneId;

/// 가족 시간대 적용 (null·모르는 값 > 서울)
void useFamilyTimeZone(String? timeZoneId) {
  _familyTimeZoneId = defaultFamilyTimeZoneId;
  _familyLocation = null;
  if (timeZoneId == null || timeZoneId == defaultFamilyTimeZoneId) return;
  if (!tz.timeZoneDatabase.isInitialized) tz_data.initializeTimeZones();
  final location = tz.timeZoneDatabase.locations[timeZoneId];
  if (location == null) return;
  _familyTimeZoneId = timeZoneId;
  _familyLocation = location;
}

/// 시각 > 서비스 날짜 (연·월·일만)
DateTime serviceDateOf(DateTime instant) {
  final location = _familyLocation;
  final serviceTime = location == null
      ? instant.toUtc().add(_defaultUtcOffset)
      : tz.TZDateTime.from(instant, location);
  return DateTime(serviceTime.year, serviceTime.month, serviceTime.day);
}
