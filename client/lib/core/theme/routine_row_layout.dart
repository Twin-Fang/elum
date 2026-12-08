/// 일과 한 줄(그림 + 제목 + 보조 줄) 공통 치수 (시안 홈 일과 줄 361×68, `.w` 적용 전 값)
/// 일과 줄 · 임시저장 줄 · 묶기 고르기 줄 · 예약 줄 · 이야기 올릴 일과 줄이 함께 씀
abstract final class RoutineRowLayout {
  /// 줄 최소 높이 (글자가 커지면 내용만큼 늘어남)
  static const minHeight = 68.0;

  /// 첫 카드 그림 한 변 · 모서리
  static const thumbnailSize = 52.0;
  static const thumbnailRadius = 12.0;

  /// 그림 둘레 여백 (줄 왼쪽 · 위 · 아래)
  static const thumbnailInset = 8.0;

  /// 그림 > 글
  static const thumbnailToText = 8.0;

  /// 제목 > 보조 줄 (보상 · 카드 수 · 반복 시각)
  static const titleToMeta = 8.0;
}
