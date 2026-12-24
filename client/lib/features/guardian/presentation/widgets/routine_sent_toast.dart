import 'package:flutter/material.dart';

import '../../../../core/haptics/tap_haptics.dart';
import '../../../../core/widgets/elum_state_icon.dart';
import '../../../../core/widgets/elum_toast.dart';

/// 두 번째부터의 보내기 알림: 연한 민트 판 체크가 톡 튀는 토스트 + 가벼운 햅틱 (첫 보내기는 축하 화면)
/// 화면을 옮기기 전에 잡아 둔 [messenger] 로 띄움
void showRoutineSentToastOn(ScaffoldMessengerState? messenger, String message) {
  playSuccessHaptic();
  showElumToastOn(messenger, message, state: ElumStateKind.success);
}
