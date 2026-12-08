/// 온보딩 화면의 기다림·머무름 시간 (애니메이션이 아닌 시간)
abstract final class OnboardingWaitTiming {
  /// 시작 화면: 연출이 자리를 잡을 만큼만 기다린다. 더 길면 기다리는 화면이 된다.
  static const splashAutoAdvanceDelay = Duration(milliseconds: 1700);
}
