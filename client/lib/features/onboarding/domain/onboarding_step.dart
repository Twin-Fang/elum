/// 보호자 온보딩 설정 단계 6개: 이름 > 예시 분류 > 캐릭터 > 그림 방식 > 비밀암호 > 기기 고르기 (#1535)
/// 단계 점(OnboardingStepDots)이 순번과 전체 수를 여기서 읽음. ABA 소개는 단계 앞 안내라 넣지 않음
enum OnboardingStep {
  name,
  exampleCategories,
  character,
  imageStyle,
  pin,
  linkDevice;

  /// 화면에 보이는 순번 (1부터)
  int get number => index + 1;

  /// 전체 단계 수
  static int get count => values.length;
}
