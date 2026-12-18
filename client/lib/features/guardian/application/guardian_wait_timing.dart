/// 보호자 화면의 기다림·머무름 시간 (애니메이션이 아닌 시간: 타이머, 재시도, 최소 표시)
/// 움직임(duration·curve)은 AppMotion 이고 여기는 "얼마나 기다리는가"만 둠
abstract final class GuardianWaitTiming {
  /// 홈이 이만큼 맨 앞에 머물러야 코치마크를 시작한다. 공지 팝업이 연달아 뜰 때 앞 팝업이 닫히고
  /// 다음 팝업이 올라오는 찰나에 홈이 잠깐 맨 앞이 된다 — 그때 시작하면 다음 팝업이
  /// 코치마크 위에 겹친다 (실기기에서 확인).
  static const homeCoachSettleDelay = Duration(milliseconds: 1200);

  /// 코치마크를 띄워도 되는 때인지 다시 보는 간격 · 최대 횟수 (0.5초 × 60 = 최대 30초)
  static const coachMarkRetryInterval = Duration(milliseconds: 500);
  static const coachMarkMaxRetryCount = 60;

  /// 일과 만들기 대기 화면: 결과가 온 뒤에도 한 줄을 보여주는 최소 시간.
  ///
  /// 0으로 두면 세 줄이 한 프레임에 스쳐 지나가 무엇을 했는지 읽을 수 없다.
  static const routineLoadingMinVisible = Duration(milliseconds: 300);

  /// 일과 만들기 대기 화면: 대기를 쪼개는 간격. 통째로 기다리면 도중에 결과가 와도 깨어나지 못한다.
  static const routineLoadingPollInterval = Duration(milliseconds: 100);

  /// 보관함 끌기: 칸 사이에 이만큼 머물러야 이웃이 비킨다 (겹쳐 묶으러 가며 지나치는 칸은 그대로)
  static const libraryGapShiftDelay = Duration(milliseconds: 250);
}
