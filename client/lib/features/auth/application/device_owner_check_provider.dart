import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/device_owner_check.dart';

/// 화면이 data 계층을 직접 모르게 두는 휴대폰 주인 확인 주입 지점
final deviceOwnerCheckProvider = Provider<DeviceOwnerCheck>((ref) => DeviceOwnerCheck());
