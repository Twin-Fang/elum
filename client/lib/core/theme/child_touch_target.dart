import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 이룸이 화면의 누르는 영역 최소 크기 (#1867)
/// 시안(393 폭)보다 좁은 화면에서 `.w` 로 줄어도 이 값 아래로 내려가지 않음
abstract final class ChildTouchTarget {
  /// 아이가 하는 행동 (체크, 순서 칸, 축하 버튼)
  static const action = 64.0;

  /// 위쪽 도구 (뒤로, 설정, 별). 행동 버튼보다 작게 두어 잘못 눌러 빠져나가지 않게 함
  static const tool = 48.0;

  /// 화면 크기: 비례 값과 하한 중 큰 값
  static double atLeast(double floor, double scaled) => math.max(floor, scaled);

  /// `.w` 를 안에서 곱하는 부품에 넘길 시안 값 (곱한 뒤에도 하한 이상)
  static double designValue(double floor) => floor / math.min(1, 1.w);
}
