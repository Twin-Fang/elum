import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

import '../../../core/logger/app_logger.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/time/service_date.dart';
import '../../auth/application/auth_session_controller.dart';
import '../data/family_time_zone_repository.dart';

/// 가족 시간대 맞춤: 저장값 적용 > 기기 시간대 보고 > 서버 값 저장·적용 (#1744)
class FamilyTimeZoneSync {
  FamilyTimeZoneSync(this._ref);

  final Ref _ref;

  /// 시간대가 바뀌었으면 true (실패는 저장값 유지)
  Future<bool> sync() async {
    final previous = familyTimeZoneId;
    try {
      final storage = _ref.read(localStorageProvider);
      useFamilyTimeZone(storage.familyTimeZoneId);
      if (!_ref.read(authSessionControllerProvider).hasSession) return familyTimeZoneId != previous;
      final device = await FlutterTimezone.getLocalTimezone();
      final zoneId = await _ref.read(familyTimeZoneRepositoryProvider).report(device.identifier);
      if (zoneId != null) {
        await storage.setFamilyTimeZoneId(zoneId);
        useFamilyTimeZone(zoneId);
      }
    } catch (e, st) {
      AppLogger.error('time zone', e, st, {'step': 'sync'});
    }
    return familyTimeZoneId != previous;
  }
}

final familyTimeZoneSyncProvider = Provider<FamilyTimeZoneSync>(FamilyTimeZoneSync.new);
