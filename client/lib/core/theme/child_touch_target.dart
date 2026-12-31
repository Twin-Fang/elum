/// 이룸이 화면의 누르는 영역 최소 크기 (#1867)
/// 393 폭 시안 기준값, 화면에서는 `.w` 로 폭에 비례함
abstract final class ChildTouchTarget {
  /// 아이가 하는 행동 (체크, 순서 칸, 축하 버튼)
  static const action = 64.0;

  /// 위쪽 도구 (뒤로, 설정, 별). 행동 버튼보다 작게 두어 잘못 눌러 빠져나가지 않게 함
  static const tool = 48.0;
}
