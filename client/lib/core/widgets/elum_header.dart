import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import '../text/keep_words.dart';
import '../theme/app_motion.dart';
import '../layout/app_text_scale.dart';
import '../theme/theme_context_ext.dart';
import 'app_pop_in.dart';
import 'app_reveal.dart';
import 'elum_back_button.dart';
import 'elum_scaffold.dart';
import 'kept_text.dart';

/// 화면 상단 제목 블록 — 온보딩 6개 화면이 동일한 리듬을 공유한다. (선택) 제목 옆 3D 그림 · 들어올 때 차례로 떠오름
///
/// Figma 실측 (화면 최상단 기준, 전 프레임 공통):
/// - 뒤로가기 y=79, 40×40 → 하단 119 (`976:4549`)
/// - 제목 y=131 (28/w800, 2줄, h=68) → 하단 199
/// - 설명 y=211 (16/w400) → 제목 하단과의 간격 12
/// - 첫 콘텐츠 y=279 → 설명 하단(227)과의 간격 52
///
/// 위 여백은 [ElumScaffold]가 상단 SafeArea를 보정한 뒤 이어받는다.
/// 뒤로가기가 있으면 그 아래(119)부터, 없으면 화면 최상단부터 계산한다.
class ElumHeader extends StatelessWidget {
  const ElumHeader({
    super.key,
    required this.title,
    this.description,
    this.hasBackButton = false,
    this.titleY,
    this.underlinedInDescription,
    this.descriptionColor,
    this.illustrationAsset,
    this.shouldRevealOnEnter = false,
  });

  /// 2줄로 줄바꿈된 제목. 줄바꿈 위치는 디자인이 정한 대로 전달한다.
  final String title;

  final String? description;

  /// 설명 안에서 밑줄을 그을 부분 (이룸이 연결 코드 입력의 `설정 → 이룸이 휴대폰 연결하기`,
  /// 시안 `1274:7909`). 설명에 들어 있지 않으면 밑줄 없이 그대로 그린다.
  final String? underlinedInDescription;

  /// 위에 뒤로가기 버튼이 있는지.
  ///
  /// **[ElumScaffold] 안에서는 넘기지 않아도 된다** — 뼈대가
  /// [ElumScaffoldTopScope]로 직접 알려준다. 이 값은 뼈대 밖에서 쓸 때만 쓰인다.
  final bool hasBackButton;

  /// 제목 y를 시안대로 덮어쓴다. 기본은 온보딩 계열의 131.
  ///
  /// **설정에서 들어오는 화면은 머리가 다르다.** 뒤로가기 줄에 네비게이션 제목이
  /// 함께 서고(뒤로가기 y=67 → 하단 107) 본문은 147에서 시작한다
  /// (`1027:4617` 이룸이휴대폰연결). 기본값 131을 그대로 쓰면 제목이 16 뜬다.
  final double? titleY;

  /// 설명 글자색. 기본은 보조색이다. 비밀암호 변경의 틀림 안내(`1274:9466`)가 붉은색을 쓴다.
  final Color? descriptionColor;

  /// 제목 오른쪽 3D 그림 (온보딩 단계 그림, 톡 튐). null 이면 제목만
  final String? illustrationAsset;

  /// 들어올 때 제목 > 설명이 차례로 떠오름 (온보딩 단계 화면)
  final bool shouldRevealOnEnter;

  /// 제목 옆 3D 그림 한 변 · 제목 > 그림 간격
  static const _illustrationSize = 64.0;
  static const _titleToIllustration = 12.0;

  /// Figma 제목 y좌표 (화면 최상단 기준)
  static const _titleY = 131.0;

  /// 뒤로가기 하단 (y=79 + 40). 뼈대 밖에서 쓸 때의 폴백값이다.
  static const _backBoxBottom = ElumScaffold.backBoxTop + ElumBackButton.boxSize;

  /// 제목 하단(199) → 설명(211)
  static const _titleToDescription = 12.0;

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;

    // 뼈대가 위에서 얼마를 썼는지 직접 읽는다. 뼈대 밖이면 넘겨받은 값을 쓴다.
    final consumedTop =
        ElumScaffoldTopScope.maybeOf(context) ??
        (hasBackButton ? _backBoxBottom : 0.0);

    // 뒤로가기가 있으면 뼈대가 111까지 씀 > 남은 간격 20
    // 없으면 화면 최상단부터이므로 SafeArea를 뺀 만큼 띄운다.
    final y = titleY ?? _titleY;
    final topGap = consumedTop > 0
        ? (y - consumedTop).h
        : (y.h - safeTop).clamp(0.0, y.h);

    // 낱말 중간에서 꺾이지 않게 (`일 / 을`, #1285). 낭독기에는 원문
    final titleText = Text(
      keepWords(title, locale: context.appLocale),
      semanticsLabel: title,
      style: context.typo.title.copyWith(color: context.colors.textPrimary),
    );
    // 큰 글자: 옆 그림이 제목 폭을 빼앗아 한두 낱말씩 꺾임 > 그림을 빼고 제목에 폭 전체
    final illustration = AppTextScale.isLargeTextOf(context) ? null : illustrationAsset;
    final titleRow = illustration == null
        ? titleText
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: titleText),
              SizedBox(width: _titleToIllustration.w),
              AppPopIn(
                delay: AppMotion.staggerStep,
                child: Image.asset(
                  illustration,
                  width: _illustrationSize.w,
                  height: _illustrationSize.w,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          );
    Widget revealed(int index, Widget child) =>
        shouldRevealOnEnter ? AppReveal(index: index, child: child) : child;

    // 제목 선(titleInsetH)까지 뼈대 여백에서 모자란 만큼
    final consumedHorizontal = ElumScaffoldTopScope.horizontalOf(context);
    final sideInset = consumedHorizontal == null
        ? 0.0
        : (context.space.titleInsetH - consumedHorizontal).clamp(0.0, context.space.titleInsetH);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: sideInset.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: topGap),
          revealed(0, titleRow),
          if (description != null) ...[
            SizedBox(height: _titleToDescription.h),
            revealed(1, _description(context)),
          ],
        ],
      ),
    );
  }

  Widget _description(BuildContext context) {
    final marked = underlinedInDescription;
    // 두 줄 설명(`1274:7909`)은 줄 높이가 1.3 이다. 한 줄 설명은 기존 그대로 1.0.
    final style = context.typo.body.copyWith(
      color: descriptionColor ?? context.colors.textSecondary,
      height: marked == null ? null : 1.3,
    );
    final text = description!;
    final at = marked == null ? -1 : text.indexOf(marked);
    if (marked == null || at < 0) return KeptText(text, style: style);

    // 어절 단위 줄바꿈: 조각 경계도 붙어 있으면 한 어절로 본다 (밑줄 앞뒤 조사). 낭독기에는 원문
    final keptParts = keepWordsParts([
      text.substring(0, at),
      marked,
      text.substring(at + marked.length),
    ], locale: context.appLocale);
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: keptParts[0]),
          TextSpan(
            text: keptParts[1],
            // 밑줄도 글자와 같은 연한 회색이다 (시안 1274:7909)
            style: TextStyle(
              decoration: TextDecoration.underline,
              decorationColor: context.colors.textSecondary,
            ),
          ),
          TextSpan(text: keptParts[2]),
        ],
      ),
      semanticsLabel: text,
    );
  }
}
