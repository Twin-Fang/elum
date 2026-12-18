/// 새 카드 그림을 어떻게 넣을지: AI로 그리기 · 사진 넣기 · 나중에
enum CardAddPictureChoice {
  ai,
  photo,
  later;

  /// 서버에 그림 요청을 함께 보낼지 (AI 만)
  bool get shouldGenerateImage => this == CardAddPictureChoice.ai;
}
