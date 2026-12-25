import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/dio_provider.dart';
import '../../../core/network/guarded_call.dart';

/// 가족 시간대 API: 기기 시간대를 보내고, 서버가 정한 시간대를 받음 (#1744)
class FamilyTimeZoneRepository {
  FamilyTimeZoneRepository(this._dio);

  final Dio _dio;

  /// 보낸 값 > 이 가족에 적용 중인 시간대 (보호자 값만 반영, 옛 앱 휴대폰이 있으면 서울)
  Future<String?> report(String deviceTimeZoneId) =>
      logged('FamilyTimeZoneRepository', 'report', () async {
        final response = await _dio.put<Map<String, dynamic>>(
          '/api/member/time-zone',
          data: {'timeZone': deviceTimeZoneId},
        );
        return response.data?['timeZone'] as String?;
      });
}

final familyTimeZoneRepositoryProvider = Provider<FamilyTimeZoneRepository>(
  (ref) => FamilyTimeZoneRepository(ref.watch(dioProvider)),
);
