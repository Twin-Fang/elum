import 'package:flutter/material.dart';

/// 간격·크기 토큰. Figma 393×852 프레임 좌표에서 역산한 값이다.
///
/// 좌표를 그대로 박으라는 뜻이 아니라 "이 간격이 의도된 값"이라는 근거다.
/// 다른 화면 크기 대응은 Flutter 레이아웃 위젯으로 흡수한다.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.screenH,
    required this.titleInsetH,
    required this.buttonH,
    required this.buttonRadius,
    required this.buttonMarginH,
    required this.fieldH,
    required this.fieldRadius,
    required this.cardRadius,
    required this.borderWidth,
    required this.selectedBorderWidth,
    required this.headerTop,
    required this.ctaTop,
    required this.headerToContent,
    required this.checkSize,
    required this.checkRadius,
    required this.iconSm,
    required this.pillRadius,
    required this.cardInset,
    required this.sectionGap,
    required this.sectionLabelGap,
    required this.cardGap,
    required this.mediumButtonH,
    required this.inlineButtonH,
    required this.chipH,
    required this.chipPaddingH,
    required this.innerRadius,
    required this.sheetRadius,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;

  /// 좌우 기본 여백 — 제목·설명·입력필드가 모두 x=24
  final double screenH;

  /// 큰 화면 제목의 좌우 선 (판 바깥선보다 8 안쪽, 소유자 결정 전까지 시안 자리 유지)
  final double titleInsetH;

  /// 글선: 판 안 글 · 구역 제목 · 꼬리말이 서는 선 (16 + 20)
  double get textLineH => screenH + cardInset;

  // 버튼 크기 4단: 주 66 · 보조 52 · 줄 안 44 · 칩 36. 글자 버튼과 칩은 모두 알약 ([buttonRadius])
  final double buttonH;
  final double buttonRadius;
  final double buttonMarginH;

  // 입력 필드 (344×68, r20)
  final double fieldH;
  final double fieldRadius;

  /// 판(카드) 모서리
  final double cardRadius;

  /// 기본 테두리 두께
  final double borderWidth;

  /// 선택 상태 테두리 두께 — 목표 칩·캐릭터 카드 공통 2px
  final double selectedBorderWidth;

  /// 제목 시작 위치. **화면 최상단(y=0) 기준 절대 좌표**다 (Figma y=131).
  ///
  /// Figma 프레임(393×852)은 StatusBar(y=0~59)를 포함하므로 이 값은
  /// 상태바를 뺀 값이 아니다. SafeArea 안에서 그대로 쓰면 상태바 높이만큼
  /// 위로 밀리므로, [ElumScaffold]가 `131 - safeAreaTop`으로 보정해 쓴다.
  final double headerTop;

  /// 하단 CTA 상단 위치 — 화면 최상단 기준 (Figma y=675).
  /// Home Indicator(y=831)와 함께 하단 여백을 역산하는 근거다.
  final double ctaTop;

  /// 헤더 설명 하단(y=227) → 첫 콘텐츠(y=279) 간격.
  /// [xl](32)과 값이 달라 별도 토큰으로 둔다 — 온보딩 전 화면 공통 52다.
  final double headerToContent;

  // --- 선택 표시 ---

  /// 체크박스 한 변. 손가락으로 누르는 최소 크기를 확보한다.
  final double checkSize;

  /// 체크박스 모서리. 값이 xs와 같아도 쓰임이 달라 따로 둔다 —
  /// 간격을 조정한다고 체크 모양까지 바뀌면 안 된다.
  final double checkRadius;

  /// 목록 우측 화살표처럼 글에 곁들이는 작은 아이콘.
  final double iconSm;

  /// 끝이 둥근 알약 모서리 (높이와 무관하게 반원, PRO 배지 · Free 칩 · 할인 띠)
  final double pillRadius;

  // --- 글선 · 구역 리듬 (2026-12-08 소유자 결정: 피클 UI 기준, #1644) ---

  /// 카드 안 글선 = 카드 왼쪽 + 이 값. 구역 제목 · 머리 · 꼬리 글도 같은 선
  final double cardInset;

  /// 제목 붙은 구역의 앞뒤
  final double sectionGap;

  /// 구역 제목 > 카드
  final double sectionLabelGap;

  /// 제목 없는 같은 묶음 카드 사이 (목록 줄 사이는 [xs])
  final double cardGap;

  /// 보조 버튼 · 팝업 버튼 · 카드 안 버튼 높이
  final double mediumButtonH;

  /// 줄 안 버튼 높이 (목록 줄 오른쪽 · 흐르는 글 사이)
  final double inlineButtonH;

  /// 칩 높이 · 좌우 안쪽
  final double chipH;
  final double chipPaddingH;

  // --- 모서리: 판 24 · 판 안의 판 20 · 시트 위 32 · 버튼과 칩은 알약 ---

  final double innerRadius;
  final double sheetRadius;

  /// `const` 자리에서 쓰는 같은 원본
  static const double standardCardRadius = 24;
  static const double standardInnerRadius = 20;
  static const double standardSheetRadius = 32;
  static const double standardPillRadius = 100;

  /// [cardInset] 값. `const` 자리(설정 줄 안쪽 여백)에서 같은 원본을 씀
  static const double standardCardInset = 20;

  static const standard = AppSpacing(
    xs: 8,
    sm: 12,
    md: 16,
    lg: 24,
    xl: 32,
    screenH: 16,
    titleInsetH: 24,
    buttonH: 66,
    buttonRadius: standardPillRadius,
    buttonMarginH: 16,
    fieldH: 68,
    fieldRadius: standardCardRadius,
    cardRadius: standardCardRadius,
    borderWidth: 1,
    selectedBorderWidth: 2,
    // Figma 실측 — 화면 최상단 기준 절대 y좌표
    headerTop: 131,
    ctaTop: 675,
    // 설명 > 내용 32 (#1285: 시안 52 는 온보딩 목록이 한 화면을 넘겨 줄임)
    headerToContent: 32,
    checkSize: 24,
    checkRadius: 8,
    iconSm: 20,
    pillRadius: standardPillRadius,
    cardInset: standardCardInset,
    sectionGap: 32,
    sectionLabelGap: 12,
    cardGap: 12,
    mediumButtonH: 52,
    inlineButtonH: 44,
    chipH: 36,
    chipPaddingH: 14,
    innerRadius: standardInnerRadius,
    sheetRadius: standardSheetRadius,
  );

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? screenH,
    double? titleInsetH,
    double? buttonH,
    double? buttonRadius,
    double? buttonMarginH,
    double? fieldH,
    double? fieldRadius,
    double? cardRadius,
    double? borderWidth,
    double? selectedBorderWidth,
    double? headerTop,
    double? ctaTop,
    double? headerToContent,
    double? checkSize,
    double? checkRadius,
    double? iconSm,
    double? pillRadius,
    double? cardInset,
    double? sectionGap,
    double? sectionLabelGap,
    double? cardGap,
    double? mediumButtonH,
    double? inlineButtonH,
    double? chipH,
    double? chipPaddingH,
    double? innerRadius,
    double? sheetRadius,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      screenH: screenH ?? this.screenH,
      titleInsetH: titleInsetH ?? this.titleInsetH,
      buttonH: buttonH ?? this.buttonH,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      buttonMarginH: buttonMarginH ?? this.buttonMarginH,
      fieldH: fieldH ?? this.fieldH,
      fieldRadius: fieldRadius ?? this.fieldRadius,
      cardRadius: cardRadius ?? this.cardRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      selectedBorderWidth: selectedBorderWidth ?? this.selectedBorderWidth,
      headerTop: headerTop ?? this.headerTop,
      ctaTop: ctaTop ?? this.ctaTop,
      headerToContent: headerToContent ?? this.headerToContent,
      checkSize: checkSize ?? this.checkSize,
      checkRadius: checkRadius ?? this.checkRadius,
      iconSm: iconSm ?? this.iconSm,
      pillRadius: pillRadius ?? this.pillRadius,
      cardInset: cardInset ?? this.cardInset,
      sectionGap: sectionGap ?? this.sectionGap,
      sectionLabelGap: sectionLabelGap ?? this.sectionLabelGap,
      cardGap: cardGap ?? this.cardGap,
      mediumButtonH: mediumButtonH ?? this.mediumButtonH,
      inlineButtonH: inlineButtonH ?? this.inlineButtonH,
      chipH: chipH ?? this.chipH,
      chipPaddingH: chipPaddingH ?? this.chipPaddingH,
      innerRadius: innerRadius ?? this.innerRadius,
      sheetRadius: sheetRadius ?? this.sheetRadius,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t),
      sm: lerpDouble(sm, other.sm, t),
      md: lerpDouble(md, other.md, t),
      lg: lerpDouble(lg, other.lg, t),
      xl: lerpDouble(xl, other.xl, t),
      screenH: lerpDouble(screenH, other.screenH, t),
      titleInsetH: lerpDouble(titleInsetH, other.titleInsetH, t),
      buttonH: lerpDouble(buttonH, other.buttonH, t),
      buttonRadius: lerpDouble(buttonRadius, other.buttonRadius, t),
      buttonMarginH: lerpDouble(buttonMarginH, other.buttonMarginH, t),
      fieldH: lerpDouble(fieldH, other.fieldH, t),
      fieldRadius: lerpDouble(fieldRadius, other.fieldRadius, t),
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t),
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t),
      selectedBorderWidth:
          lerpDouble(selectedBorderWidth, other.selectedBorderWidth, t),
      headerTop: lerpDouble(headerTop, other.headerTop, t),
      ctaTop: lerpDouble(ctaTop, other.ctaTop, t),
      headerToContent: lerpDouble(headerToContent, other.headerToContent, t),
      checkSize: lerpDouble(checkSize, other.checkSize, t),
      checkRadius: lerpDouble(checkRadius, other.checkRadius, t),
      iconSm: lerpDouble(iconSm, other.iconSm, t),
      pillRadius: lerpDouble(pillRadius, other.pillRadius, t),
      cardInset: lerpDouble(cardInset, other.cardInset, t),
      sectionGap: lerpDouble(sectionGap, other.sectionGap, t),
      sectionLabelGap: lerpDouble(sectionLabelGap, other.sectionLabelGap, t),
      cardGap: lerpDouble(cardGap, other.cardGap, t),
      mediumButtonH: lerpDouble(mediumButtonH, other.mediumButtonH, t),
      inlineButtonH: lerpDouble(inlineButtonH, other.inlineButtonH, t),
      chipH: lerpDouble(chipH, other.chipH, t),
      chipPaddingH: lerpDouble(chipPaddingH, other.chipPaddingH, t),
      innerRadius: lerpDouble(innerRadius, other.innerRadius, t),
      sheetRadius: lerpDouble(sheetRadius, other.sheetRadius, t),
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
