import 'package:flutter/widgets.dart';

/// 모션 토큰 — duration·curve의 단일 출처.
///
/// **화면에서 `Duration(milliseconds: 250)` 같은 숫자를 직접 쓰지 않는다.**
/// 값이 흩어지면 나중에 톤을 바꿀 때 grep으로도 못 찾는다.
/// 상세 근거는 docs/motion.md 참조.
///
/// ⚠️ Timer·debounce처럼 **애니메이션이 아닌 Duration**은 여기 두지 않는다.
/// (예: SetupDoneScreen.holdDuration — 화면 체류 시간이지 모션이 아니다)
abstract final class AppMotion {
  /// 이룸이 체크를 풀 때 누르고 있어야 하는 시간 (#1869)
  static const holdToUndo = Duration(seconds: 1);

  // --- Duration ---
  // 업계 기준(Material·NN/g)은 100~300ms, 복잡한 것도 500ms를 넘기지 않는다.
  // "눈에 잡힐 만큼 길되, 흐름을 방해하지 않을 만큼 짧게."

  /// 누르는 즉시 바뀌는 작은 상태 (스위치 손잡이 · 줄 눌림 바탕 · 머리 그림자)
  ///
  /// [fast](200)보다 짧다. 손가락을 떼기 전에 끝나야 "눌러서 바뀌었다"로 읽힌다.
  static const instant = Duration(milliseconds: 150);

  /// 기본 UI 전환·선택 상태 변경
  static const fast = Duration(milliseconds: 200);

  /// 카드·리스트 등장, 상태 변경
  static const normal = Duration(milliseconds: 300);

  /// 페이지 전환, 모달 등장
  static const slow = Duration(milliseconds: 400);

  /// 온보딩·특수 진입
  static const emphasis = Duration(milliseconds: 500);

  /// 배경 색이 다음 화면 색으로 번지는 시간 (일과 만들기 오로라).
  ///
  /// **[emphasis](500)를 넘기는 유일한 전환이다.** 500 상한은 "넘으면 기다리게
  /// 된다"는 이유인데, 배경은 아무것도 막지 않는다 — 글자와 버튼은 페이지 전환
  /// ([slow] 400)에 맞춰 이미 자리를 잡고 눌린다. 그 뒤 300ms 동안 색만 뒤따라
  /// 가라앉는다. 400에 맞춰 끝내면 화면 전체가 한 번에 바뀌어 "툭" 바뀐 것으로 읽힌다.
  /// 더 길면(1초 이상) 다음 화면에서 앞 화면 색이 남아 무엇이 바뀌었는지 흐려진다.
  static const ambient = Duration(milliseconds: 700);

  /// 입력이 틀렸을 때 한 번 흔들어 멎기까지의 시간.
  ///
  /// 오류를 색이나 아이콘 대신 움직임으로 알린다 — 이 서비스는 경고색을 쓰지
  /// 않는다. 2.5주기가 이 시간에 들어가므로 한 왕복이 약 175ms다. 더 짧으면
  /// 신경질적으로, 더 길면 늘어지게 보인다.
  static const shake = Duration(milliseconds: 440);

  /// 감쇠 흔들림의 기준 진폭(논리 픽셀).
  ///
  /// 지수 감쇠를 거치므로 실제로 보이는 첫 스윙은 7px대다. 이 값을 그대로
  /// 움직이지 않는다 — 계산식은 [AppShake] 문서 참조.
  static const shakeAmplitude = 10.0;

  /// 은은하게 떠다니는(floating) 반복 연출 한 주기.
  /// 등장 연출과 겹치지 않도록 충분히 느리게 잡는다.
  static const float = Duration(milliseconds: 2400);

  /// 일과 완료 화면 캐릭터가 아래에서 튀어 올라 자리 잡는 시간.
  ///
  /// [emphasis](500)를 넘긴다. 탄성 곡선은 마지막 20%가 잔진동이라 500에 맞추면
  /// 첫 오버슛만 보이고 멎는다. 브랜드 핵심 순간(일과 전체 완료)에만 쓴다.
  static const celebrationEntrance = Duration(milliseconds: 700);

  /// 일과 완료 화면 대기 연출(숨쉬기·별 반짝임)의 한 바퀴.
  ///
  /// 모든 요소의 주기가 이 값의 약수라서 반복 이음매에서 튀지 않는다.
  static const celebrationAmbientLoop = Duration(seconds: 12);

  /// 코치마크 시범 연출(탭·꾹 누르기·끌어서 묶기)의 한 주기.
  ///
  /// 안내를 읽는 동안 되풀이되는 장면이라 조작 하나(누름 > 결과)가 보일 만큼 느리다.
  /// 눌러서 기다리게 하는 전환이 아니므로 [emphasis](500) 상한 밖에 둔다.
  static const coachDemoLoop = Duration(seconds: 4);

  /// 코치마크 화살표가 대상 쪽으로 한 번 오가는 시간 (반복, 동작 줄이기면 멈춤)
  ///
  /// 눌러서 기다리게 하는 전환이 아니라 [emphasis](500) 상한 밖. 더 빠르면 재촉하는 것처럼 보인다.
  static const coachArrowLoop = Duration(milliseconds: 900);

  /// 보호자 칸 아이콘 고름 동작 한 번 (홈 튐 · 일과 관리 체크 · 말풍선 흔들 · 고개 쏙).
  ///
  /// [emphasis](500)를 넘긴다. 일과 관리 체크가 그려진 뒤 잠깐 머물러야 읽힌다. 칸 전환은
  /// 누르는 순간 끝나 아무것도 막지 않는다. 나머지 아이콘은 앞쪽 0.66 안에서 멎는다.
  static const tabIconSelect = Duration(milliseconds: 1000);

  /// 기다림 화면의 루미가 나왔다 > 흔들고 > 들어간 뒤 쉬는 한 바퀴 (LumiPeek, 반복).
  ///
  /// [emphasis](500)를 넘긴다. 네 구간(나옴 · 흔들기 · 들어감 · 쉼)이 한 호흡으로 읽혀야 하고,
  /// 기다리는 화면에서 아무것도 막지 않는다. 동작 줄이기면 반복하지 않는다.
  static const lumiPeekCycle = Duration(milliseconds: 5200);

  /// 로그인 장면이 아주 느리게 상하로 떠다니는 한 주기 (반복, 동작 줄이기면 멈춤).
  ///
  /// [float](2400)보다 느리다. 장면 전체가 움직여서 빠르면 어지럽고, 정지 화면이 아니게만 보이면 된다.
  /// [emphasis](500) 상한 밖: 아무것도 막지 않는 배경 반복이다.
  static const loginSceneFloat = Duration(milliseconds: 3600);

  /// 카드 순서 변경에서 이웃 사이 틈이 벌어지고 닫히는 시간 ([decelerate] 와 함께)
  static const reorderGap = Duration(milliseconds: 220);

  /// 보관함 정리 모드에서 칸이 한 번 기울어지는 시간 (왕복의 절반, 반복, 동작 줄이기면 멈춤)
  static const arrangeJiggleHalfPeriod = Duration(milliseconds: 260);

  // --- Curve ---

  /// 일반 상태 변화
  static const standard = Curves.easeInOut;

  /// 등장·진입
  static const entry = Curves.easeOut;

  /// 감속
  static const decelerate = Curves.easeOutCubic;

  /// 버튼 눌림 복귀 (살짝 튕긴다)
  static const springOut = ElasticOutCurve(0.5);

  /// 톡 튀어나오는 등장 (AppPopIn · 축하 그림): 끝을 살짝 넘었다가 제자리
  ///
  /// [springOut] 은 잔진동이 길어 등장에 쓰면 흔들려 보인다. 이 곡선은 한 번만 넘는다.
  static const springPop = Cubic(0.34, 1.56, 0.64, 1);

  /// 끝을 살짝 넘었다 돌아오는 등장 (코치 시범의 묶음 칸 · 루미가 나올 때)
  static const overshootOut = Curves.easeOutBack;

  /// 점점 빨라지며 빠져나감 (루미가 들어갈 때)
  static const accelerate = Curves.easeInCubic;

  /// 사라짐 (바뀌는 안내 문구가 빠질 때)
  static const exit = Curves.easeIn;

  // --- stagger ---

  /// 리스트 아이템이 순차 등장하는 간격.
  /// 동시에 팍 뜨지 않게 `index * staggerDelayMs`로 지연을 준다.
  static const staggerDelayMs = 30;

  /// [staggerDelayMs] 의 Duration 형 (칸 수를 곱해 씀: `AppMotion.listStagger * 2`)
  static const listStagger = Duration(milliseconds: staggerDelayMs);

  /// 장면 연출(시작 화면 등)에서 요소 그룹이 순차 등장하는 간격.
  ///
  /// 리스트용 [staggerDelayMs](30ms)와 단위가 다르다 — 그룹 단위 안무는
  /// 한 덩어리씩 "얹히는" 호흡이 필요해 간격이 더 길다.
  static const sceneStagger = Duration(milliseconds: 120);

  /// 한 화면의 카드 묶음이 위에서부터 차례로 얹히는 간격 (내 정보 등).
  ///
  /// 리스트 [staggerDelayMs](30)는 카드 단위로는 한 번에 뜬 것처럼 보이고,
  /// [sceneStagger](120)는 카드 4장이면 마지막이 늦게 떠 기다리게 된다.
  static const sectionStagger = Duration(milliseconds: 70);

  /// 숫자·막대가 이전 값에서 새 값으로 움직이는 시간 (크레딧 잔액).
  ///
  /// [emphasis](500)를 넘긴다. 숫자를 세며 줄어드는 것이 눈에 읽혀야 하는데
  /// 500 안에서는 숫자가 건너뛰어 "바뀌었다"만 보이고 "얼마나 줄었다"가 안 보인다.
  /// 아무것도 막지 않는 연출이라 기다림이 생기지 않는다.
  static const valueChange = Duration(milliseconds: 800);

  /// 세며 올라가는 숫자 (AppCountUp): [valueChange] 와 같은 호흡
  static const countUp = valueChange;

  // --- 순차 등장 · 눌림 · 축하 (#1407) ---

  /// 순차 등장(AppReveal) 한 칸 간격 (index × 50ms)
  ///
  /// [staggerDelayMs](30)는 카드 단위로는 한꺼번에 뜬 것처럼 보이고, [sceneStagger](120)는 길다.
  static const staggerStep = Duration(milliseconds: 50);

  /// 순차 등장 index 상한 (긴 목록도 마지막 칸이 400ms 안에 출발)
  static const maxStaggerIndex = 8;

  /// 순차 등장 아래에서 올라오는 거리 (논리 px)
  static const revealSlideDistance = 16.0;

  /// 톡 튀어나오는 등장 시작 크기 (AppPopIn: 0.7 > 1)
  static const popInStartScale = 0.7;

  /// 누름 축소 비율: 버튼 · 판(카드·줄) · 원형 아이콘. AppPressable.scale* 원본
  static const pressScale = 0.96;
  static const pressScaleCard = 0.98;
  static const pressScaleIcon = 0.88;

  /// 동작 줄이기일 때 누른 동안의 투명도 (크기 대신 밝기로만 반응)
  static const pressedOpacityWhenReducedMotion = 0.7;

  /// 바닥 시트가 올라오는 시간
  static const sheet = Duration(milliseconds: 350);

  /// 가운데 팝업이 커지며 나타나는 시작 크기 (0.94 > 1, [springPop])
  static const dialogStartScale = 0.94;

  /// 보상 축하(AppCelebration) 전체: 그림 튐 > 빛 쓸기 > 이유 한 줄 > 게이지 차오름
  ///
  /// [emphasis](500)를 넘긴다. 네 단계가 차례로 읽혀야 하는 브랜드 핵심 순간이고, 아무것도 막지 않는다
  /// (확인 버튼은 처음부터 눌림).
  static const celebrationSequence = Duration(milliseconds: 1800);

  /// Pro 회원 카드 위로 빛 띠가 한 번 지나가는 시간 (ProMemberCardSurface)
  ///
  /// [emphasis](500)를 넘긴다. 띠가 판 끝에서 끝까지 가는 것이 눈에 잡혀야 하고, 아무것도 막지 않는다.
  static const shineSweep = Duration(milliseconds: 700);

  /// 순차 등장 지연 (index 상한 적용)
  static Duration staggerDelayOf(int index) =>
      staggerStep * index.clamp(0, maxStaggerIndex);

  /// 기기 "동작 줄이기" 켜짐 여부 (켜지면 연출 없이 끝 모습)
  static bool isReducedMotionOf(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
