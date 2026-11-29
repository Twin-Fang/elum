/// 카드 글 한도 (서버 RoutineStepTextLimits 와 같은 값: 제목 100 · 설명 300)
abstract final class CardTextLimits {
  static const titleMaxLength = 100;
  static const descriptionMaxLength = 300;
}
