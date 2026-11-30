import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'elum_back_button.dart';

/// 온보딩·보호자 화면의 공통 뼈대.
///
/// 배경색 + 좌우 여백 + 상단 리듬 + 하단 CTA 배치를 한 곳에서 관리한다.
/// 화면마다 이 구조를 반복하면 여백이 조금씩 어긋난다.
///
/// ## Figma 좌표를 SafeArea로 옮기는 방법 ⚠️
///
/// Figma 프레임(393×852)은 **StatusBar(y=0~59)와 Home Indicator(y=831~852)를
/// 포함한 전체 화면**이다. 따라서 제목 y=131은 화면 최상단부터 131이지
/// 상태바를 뺀 값이 아니다.
///
/// `SafeArea`는 상태바를 이미 잘라내므로, 그 안에서 Figma y를 그대로 쓰면
/// 상태바 높이(기기별 47~59)만큼 위로 밀린다. 실제로 이 때문에 온보딩 전
/// 화면의 제목이 40px가량 떠 있었다.
///
/// 그래서 `SafeArea`를 쓰지 않고 `MediaQuery.padding`을 직접 읽어
/// `Figma y - safeAreaTop`으로 보정한다. 보정 결과가 음수면 0으로 막는다
/// (노치가 없는 기기·작은 화면에서 겹침 방지).
///
/// 검증된 공통 리듬 — 온보딩 6개 프레임이 전부 동일하다:
/// 뒤로가기 y=75 / 제목 y=131 / 설명 y=211 / 첫 콘텐츠 y=279 / 아래 버튼은 홈 표시줄 위 22 ([bottomButtonToSafeArea])
class ElumScaffold extends StatelessWidget {
  const ElumScaffold({
    super.key,
    required this.child,
    this.bottomButton,
    this.belowButton,
    this.bottomBanner,
    this.onBack,
    this.isBackEnabled = true,
    this.isBackButtonVisible = true,
    this.title,
    this.headerCenter,
    this.backTop,
    this.horizontalPadding,
    this.isBottomButtonAboveKeyboard = false,
    this.isTopScrollFaded = false,
  }) : assert(
         bottomBanner == null || (bottomButton == null && belowButton == null),
         '하단 고정 버튼과 배너를 함께 쓰면 버튼을 가린다 — 배너는 버튼이 없는 화면에만 둔다',
       );

  /// 하위 화면 머리 (설정 · 약관 · 알림 · 연결 · 크레딧 · 이야기 하위): 뒤로가기 상자 y=[settingsBackTop] + 같은 줄 가운데 제목
  ///
  /// 화면마다 `title` 과 `backTop` 두 값을 따로 맞추지 않게 한 묶음으로 둔다 (시안 1022:4467 계열).
  const ElumScaffold.subPage({
    super.key,
    required String this.title,
    required VoidCallback this.onBack,
    required this.child,
    this.bottomButton,
    this.belowButton,
    this.bottomBanner,
    this.isBackEnabled = true,
    this.horizontalPadding,
    this.isBottomButtonAboveKeyboard = false,
    this.isTopScrollFaded = false,
  }) : isBackButtonVisible = true,
       headerCenter = null,
       backTop = settingsBackTop,
       assert(
         bottomBanner == null || (bottomButton == null && belowButton == null),
         '하단 고정 버튼과 배너를 함께 쓰면 버튼을 가린다 — 배너는 버튼이 없는 화면에만 둔다',
       );

  final Widget child;

  /// 하단에 고정되는 CTA. 없으면 영역 자체가 생기지 않는다.
  final Widget? bottomButton;

  /// CTA **아래**에 붙는 보조 동작 (`나중에 할게요` 등). 없으면 자리도 없다.
  ///
  /// CTA 안에 함께 넣지 않는 이유 — 이건 버튼이 아니라 빠져나가는 길이다.
  /// 같은 무게로 두면 무엇이 주 동작인지 흐려진다 (Figma 732:5709).
  final Widget? belowButton;

  /// 화면 맨 아래 광고 자리. 없으면 자리도 없다.
  ///
  /// [bottomButton]·[belowButton]과 함께 못 쓰게 assert로 막는다 — 광고가 하단 고정
  /// 버튼을 가리면 심사 4.0에서 반려된다. `AdBottomStripSlot`은 광고 계정이면 로드 전부터 높이 고정 (#1168).
  final Widget? bottomBanner;

  /// 뒤로가기. null이면 버튼을 그리지 않는다 (첫 화면).
  final VoidCallback? onBack;

  /// 뒤로가기를 누를 수 있는가. false 면 제목줄은 그대로 두고 누름만 막는다 (서버 요청 중).
  ///
  /// [onBack] 을 null 로 넘기면 제목줄이 통째로 빠져 본문이 위로 튄다.
  final bool isBackEnabled;

  /// 뒤로가기 화살표를 그릴지. false 면 제목 줄은 그대로 두고 화살표만 뺀다
  ///
  /// 보호자 하단 바 칸의 첫 화면(내정보)처럼 돌아갈 곳이 없는 화면. 줄을 지우면 제목 위치가 시안과 어긋난다.
  final bool isBackButtonVisible;

  /// 뒤로가기와 **같은 줄**에 놓이는 가운데 제목 (설정·약관·임시저장).
  ///
  /// 본문 맨 위에 큰 글씨로 두는 [ElumHeader]와 다르다. 시안(`1022:4467`)은
  /// 뒤로가기 상자(중심 y=87)와 제목(중심 y=87)이 한 줄에 선다. 본문 쪽에
  /// 제목을 두면 뒤로가기 **아래**로 내려가 시안과 한 줄이 어긋난다.
  final String? title;

  /// 뒤로가기 줄 가운데에 놓는 위젯 (온보딩 단계 점, #1535). [title] 이 있으면 쓰지 않음
  final Widget? headerCenter;

  /// 뒤로가기 상자의 Figma y. 기본은 79(온보딩 계열).
  ///
  /// 설정 묶음 시안(`1022:4467` 등)은 **67**이다. 기본값을 그대로 쓰면 머리가
  /// 12 내려가 제목과 뒤로가기가 통째로 밀린다 — 줄 위치는 맞는데 머리만
  /// 어긋나 눈으로는 "대충 비슷해" 보인다.
  final double? backTop;

  /// 본문 좌우 여백. 기본은 [AppSpacing.screenH](24).
  ///
  /// 온보딩_캐릭터(204:1029)만 카드가 x=16에서 시작해 16을 넘긴다.
  /// 화면이 직접 Padding을 겹쳐 쓰면 기본 24가 그대로 남아 이중 여백이 된다.
  final double? horizontalPadding;

  /// 키보드가 올라오면 하단 버튼·보조 동작을 키보드 바로 위로 올릴지 (입력 한 칸 화면: 이름 입력)
  ///
  /// 기본(false)은 버튼이 시안 자리에 남아 키보드 뒤로 숨는다. 입력이 끝나도 무엇을 누를지 안 보이는
  /// 화면만 켠다. 본문 높이는 그만큼 줄어드므로 본문이 짧은 화면에만 쓴다
  final bool isBottomButtonAboveKeyboard;

  /// 머리 줄 아래 본문 윗변을 바탕색으로 흐리게 (긴 목록이 머리 줄 밑에서 반쯤 잘린 채 보이지 않게, ux-standard §2)
  ///
  /// 첫 내용이 윗변에서 [topFadeHeight] 이상 떨어진 스크롤 화면만 켠다 (가만히 있을 때 첫 줄이 흐려지지 않게)
  final bool isTopScrollFaded;

  /// Figma 뒤로가기 컴포넌트(`976:4549`) — **40×40 상자가 x=16, y=79** 에 놓인다.
  ///
  /// 상자 안에서 24×24 아이콘이 가운데에 오므로 획은 (24, 87)에서 시작한다.
  /// 아이콘을 (24, 75)에 두고 누름 영역만 40으로 덮으면 **획이 12 위로 뜬다**.
  /// 상자를 시안대로 두고 아이콘을 가운데 놓으면 둘 다 맞는다.
  static const _backBoxLeft = 16.0;
  static const _backBoxY = 79.0;

  /// 설정 묶음 시안(`1022:4467` 등)의 뒤로가기 상자 y. 설정·약관·알림·연결 등 하위 화면이 [backTop] 으로 씀
  static const settingsBackTop = 67.0;
  static const _backBoxSize = ElumBackButton.boxSize;

  /// 화면 아래 주 버튼 띠 표준 (앱 모든 화면, design-language §4-9): 본문이 띠 위 [bottomFadeHeight] 그라데이션 밑으로 흐려지며
  /// 지나가고, 마지막 버튼 아래는 홈 표시줄 위 [bottomButtonToSafeArea] (시안 1870:9443 바닥 56 - 홈 표시줄 34, 시트 바닥 22 와 같음)
  static const bottomFadeHeight = 16.0;

  /// 머리 줄 아래 흐림 높이 ([isTopScrollFaded]): 설정 계열 첫 내용까지 거리(뒤로가기 줄 아래 24)와 같음
  static const topFadeHeight = 24.0;
  static const bottomButtonToSafeArea = 22.0;

  /// 주 버튼 ↔ 보조 버튼 간격 (보조 버튼 판 48 과 한 묶음으로 12)
  static const _belowGap = 12.0;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final safeTop = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // 키보드 높이 (홈 인디케이터 포함). 버튼을 올리지 않는 화면은 0
    final keyboardHeight = isBottomButtonAboveKeyboard
        ? MediaQuery.viewInsetsOf(context).bottom
        : 0.0;
    final isKeyboardVisible = keyboardHeight > safeBottom;

    // Figma 절대 y를 SafeArea 기준으로 옮긴다. 음수면 0으로 막는다.
    double fromTop(double figmaY) => (figmaY.h - safeTop).clamp(0.0, figmaY.h);

    // 마지막 버튼 > 홈 표시줄 위 (홈 표시줄 높이는 아래 칸 Padding 이 비움)
    final buttonBottom = bottomButtonToSafeArea.h;
    final hasBottomBar = bottomButton != null || belowButton != null;
    final hasBottomArea = hasBottomBar || bottomBanner != null;
    // 화면 맨 아래 비움: 키보드 위로 올리면 키보드 높이, 아니면 홈 표시줄
    final bottomAreaInset = isKeyboardVisible ? keyboardHeight : safeBottom;

    return Scaffold(
      backgroundColor: context.colors.background,
      // 키보드가 올라와도 본문 높이를 줄이지 않는다.
      //
      // 이 뼈대는 Figma 좌표를 고정 높이로 재현한다 — 헤더·입력필드·CTA가 모두
      // 고정이라 압축할 여지가 없다. 기본값(true)이면 키보드 높이만큼 강제로
      // 줄어들어 RenderFlex 오버플로가 난다 (이름·PIN 화면에서 실제 발생).
      // RoutineFlowScaffold도 같은 이유로 false다.
      resizeToAvoidBottomInset: false,
      // 빈 곳을 누르면 키보드가 내려간다.
      //
      // Flutter는 이 동작을 기본 제공하지 않는다. 없으면 키보드를 내릴 방법이
      // 완료 키뿐이라 사용자가 갇힌 느낌을 받는다.
      //
      // - opaque: 배경처럼 아무것도 없는 영역의 탭도 받는다
      // - unfocus: 입력 위젯 자신의 탭은 가로채지 않으므로 커서 이동은 그대로 된다
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        // 화면 낭독기에는 드러내지 않는다. 드러내면 본문 전체가 하나의
        // "누를 수 있는 것"이 되어, 흩어진 글자(설정 제목·버전)가 그 이름으로
        // 뭉쳐 읽히고 글자가 없는 화면에서는 이름 없는 버튼으로 잡힌다.
        // 키보드를 내리는 건 눈으로 보는 사용자를 위한 편의라 탭은 그대로 둔다.
        excludeFromSemantics: true,
        // SafeArea를 쓰지 않는다 — Figma y가 화면 최상단 기준이라
        // 직접 보정해야 한다 (클래스 주석 참조).
        child: Padding(
          padding: EdgeInsets.only(
            top: safeTop,
            // 아래 칸이 있으면 그 칸이 홈 표시줄·키보드 높이를 맡는다
            bottom: hasBottomArea ? 0 : bottomAreaInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onBack != null) ...[
                SizedBox(height: fromTop(backTop ?? _backBoxY)),
                // 제목은 뒤로가기 **위에 겹쳐** 가운데에 둔다. Row 로 나란히 두면
                // 제목이 뒤로가기 폭만큼 오른쪽으로 밀려 화면 중앙에서 벗어난다.
                Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    if (title != null)
                      SizedBox(
                        width: double.infinity,
                        height: _backBoxSize.w,
                        child: Padding(
                          // 좌우 같은 값이라 가운데는 그대로다. 뒤로가기(16~56)를
                          // 침범하지 않게 폭만 좁힌다 — 약관 상세처럼 문서 이름이
                          // 그대로 제목이 되는 화면은 길이를 앱이 정하지 못한다.
                          padding: EdgeInsets.symmetric(horizontal: 64.w),
                          child: Center(
                            child: Text(
                              title!,
                              maxLines: 1,
                              // 넘치면 40 높이를 뚫고 두 줄이 된다. 자르고 만다 —
                              // 제목 때문에 화면이 깨지지는 않게 한다.
                              overflow: TextOverflow.ellipsis,
                              style: context.typo.navTitle.copyWith(
                                color: context.colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (title == null && headerCenter != null)
                      SizedBox(
                        width: double.infinity,
                        height: _backBoxSize.w,
                        child: Center(child: headerCenter),
                      ),
                    if (isBackButtonVisible)
                      Padding(
                        padding: EdgeInsets.only(left: _backBoxLeft.w),
                        // 상자 자체가 40×40이라 누름 영역과 자리가 한 값으로 맞는다
                        child: ElumBackButton(
                          onTap: isBackEnabled ? onBack : null,
                        ),
                      ),
                  ],
                ),
              ],
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: (horizontalPadding ?? space.screenH).w,
                  ),
                  // 뼈대가 위에서 얼마를 썼는지 본문에 알린다 — 헤더가 제목
                  // y를 이어서 계산한다.
                  child: ElumScaffoldTopScope(
                    consumedTop: onBack != null
                        ? (backTop ?? _backBoxY) + _backBoxSize
                        : 0,
                    // 본문은 늘 같은 Stack 안에 둠 (버튼이 나타나고 사라질 때 위젯 종류가 바뀌면 안쪽 입력칸이 다시 만들어져 키보드 연결이 끊김)
                    child: Stack(
                            children: [
                              Positioned.fill(child: child),
                              // 머리 줄 아래: 올라간 본문이 바탕색으로 흐려지며 사라짐 (누름은 본문으로 통과)
                              if (isTopScrollFaded)
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 0,
                                  height: topFadeHeight.h,
                                  child: IgnorePointer(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            context.colors.background,
                                            context.colors.background.withValues(alpha: 0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              // 버튼 띠 위: 본문이 바탕색으로 흐려지며 버튼 밑으로 지나감 (누름은 본문으로 통과)
                              if (hasBottomBar)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                height: bottomFadeHeight.h,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          context.colors.background.withValues(
                                            alpha: 0,
                                          ),
                                          context.colors.background,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // 하단 버튼 띠·배너는 Scaffold 아래 칸에 둔다: 토스트(떠 있는 SnackBar)가 이 칸 위로 비켜 뜸 (#1566)
      bottomNavigationBar: hasBottomArea
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              excludeFromSemantics: true,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomAreaInset),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (bottomButton != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          space.buttonMarginH.w,
                          0,
                          space.buttonMarginH.w,
                          // 아래에 보조 동작이 붙으면 그쪽이 하단 여백을 맡는다.
                          belowButton != null
                              ? _belowGap.h
                              : isKeyboardVisible
                              ? space.sm.h
                              : buttonBottom,
                        ),
                        child: bottomButton,
                      ),
                    if (belowButton != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          space.buttonMarginH.w,
                          0,
                          space.buttonMarginH.w,
                          isKeyboardVisible ? space.sm.h : buttonBottom,
                        ),
                        child: belowButton,
                      ),
                    ?bottomBanner,
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

/// 뼈대가 **상단에서 이미 써 버린 높이**를 본문에 알린다.
///
/// [ElumHeader]가 제목 y(131)를 계산하려면 이 값이 필요하다. 화면이
/// `hasBackButton: true`를 손으로 넘기면 **빠뜨려도 아무 표시가 없어** 제목이 40씩
/// 어긋난다. 뼈대가 직접 알려주면 빠뜨릴 수가 없다.
class ElumScaffoldTopScope extends InheritedWidget {
  const ElumScaffoldTopScope({
    super.key,
    required this.consumedTop,
    required super.child,
  });

  /// 화면 최상단부터 본문이 시작하는 자리까지의 Figma y.
  final double consumedTop;

  /// 뼈대 밖에서 쓰이면 null — 그때는 헤더가 직접 넘겨받은 값을 쓴다.
  static double? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ElumScaffoldTopScope>()
      ?.consumedTop;

  @override
  bool updateShouldNotify(ElumScaffoldTopScope oldWidget) =>
      oldWidget.consumedTop != consumedTop;
}
