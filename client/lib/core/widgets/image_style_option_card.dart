import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../l10n/l10n_context.dart';
import '../text/keep_words.dart';
import '../theme/app_motion.dart';
import '../theme/theme_context_ext.dart';
import 'credit_cost_label.dart';
import 'elum_check_circle.dart';
import 'elum_label_chip.dart';
import 'pro_badge.dart';
import '../../shared/models/character.dart';
import '../../shared/models/image_style.dart';

/// 그림 방식 선택 카드 한 장 — 온보딩과 보호자 설정이 같이 쓴다.
///
/// Figma `그림방식` 1274:9883(만화 선택)·1274:10129(직접 찍은 사진 선택). 카드는 높이 72,
/// 모서리 20이고 왼쪽에 52×52 예시 판, 오른쪽에 20 체크 원 (시안 94·70 에서 줄임, #1286).
/// 고르면 민트 면 + 진한 민트 2px 테두리 + 채운 체크 (흰 카드와 한눈에 구분, #1541)
///
/// 예시 넷은 같은 바탕 판 위에 같은 여백으로 얹음 (그림마다 바탕이 달라 무게가 갈리지 않게, #1541).
/// 잠긴 Pro 방식은 이름 옆 [ProBadge] + 체크 자리 자물쇠 + 예시 흐림 (잠금 판단은 호출부, #1149 · #1286).
///
/// 세 화면(온보딩·보호자 설정·이룸이 정보 시트)이 같은 카드를 쓰므로 여기서만 고친다.
class ImageStyleOptionCard extends StatelessWidget {
  const ImageStyleOptionCard({
    super.key,
    required this.style,
    required this.isSelected,
    this.character = CardCharacter.cat,
    this.isLocked = false,
    this.isCurrent = false,
    this.costText,
  });

  final ImageStyle style;
  final bool isSelected;

  /// 고른 캐릭터 (지금 예시 그림은 캐릭터와 무관한 만화 아이. 캐릭터별 예시를 다시 열 자리)
  final CardCharacter character;

  /// Free 에게 잠긴 Pro 방식인가: 이름 옆 [ProBadge] · 체크 대신 자물쇠 · 예시 흐림 (누르면 호출부가 요금제 안내)
  final bool isLocked;

  /// 지금 쓰는 방식인가: 이름 옆 `지금 쓰는 방식` 알약 (다른 카드를 골라도 남아 비교됨)
  final bool isCurrent;

  /// 이 방식이 더 쓰는 크레딧 한 줄 (`그림 한 장에 1개`). null 이면 줄 없음
  final String? costText;

  /// 카드 높이 72 · 안쪽 여백 10 · 예시 52×52 r8 · 체크 20 · 체크 오른쪽 16.
  /// (#1286: 시안 94·12·70 에서 줄임 — 온보딩에서 크레딧 띠·안내 + 네 방식 + 다음 버튼이 한 화면에 들어오게)
  static const minHeight = 72.0;
  static const _inset = 10.0;
  static const _exampleSize = 52.0;
  static const _exampleRadius = 8.0;
  static const _checkSize = ElumCheckCircle.defaultSize;
  static const _checkRight = 16.0;

  /// 예시 판 안쪽 여백 (네 방식 같음)
  static const _examplePadding = 6.0;

  /// 설명 > 비용 줄
  static const _bodyToCost = 6.0;

  /// 예시와 글 사이 10, 제목과 설명 사이 8.
  ///
  /// 글과 체크 사이는 시안이 10 이지만 **2 로 둔다.** 앱 글꼴이 시안보다 3% 가량 넓어
  /// 시안의 글 칸(206)에는 `그림은 직접 찍은 사진으로 넣어요.` 가 안 들어가 세 줄이 된다.
  /// 칸을 8 넓혀 시안의 두 줄 끊김이 그대로 나오게 한다. 체크와 겹치지는 않는다 —
  /// 칸 안에서 줄바꿈하므로 넘치면 아래로 꺾인다.
  static const _exampleToText = 10.0;
  static const _titleToBody = 8.0;
  static const _textToCheck = 2.0;

  /// 이름과 Pro 배지 사이 (인쇄 디자인 Pro 배지와 같은 6)
  static const _titleToBadge = 6.0;

  /// 잠긴 방식 예시 그림 불투명도 (고를 수 없다는 신호, 그림은 알아볼 만큼)
  static const _lockedExampleOpacity = 0.55;

  /// 문장이 둘이면 문장 끝에서 줄을 나눈다 (시안 `1274:10078` — `...넣어요.` / `글은 ...`).
  ///
  /// 글자 폭에 맡기면 시안 글꼴과 폭이 조금 달라 `사진으로` 에서 끊겨 줄이 시안과 어긋난다.
  /// 낭독기에는 원문을 주므로 읽는 데는 영향이 없다.
  static String _breakAtSentence(String text) => text.replaceFirst('. ', '.\n');

  /// 화면 낭독기가 읽는 이름: 이름, 설명, (지금 쓰는 방식), (비용)
  /// 이름만 들으면 어떤 그림이 들어가는지 모름
  static String semanticLabel(
    ImageStyle style, {
    String? currentMark,
    String? costText,
  }) => [style.label, style.description, ?currentMark, ?costText].join(', ');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final typo = context.typo;

    // 선택하면 테두리가 두꺼워져 안쪽 내용이 밀리므로
    // 테두리 두께만큼 안쪽 여백을 줄여, 내용은 카드 바깥 끝에서 늘 12 떨어진다.
    final borderWidth = isSelected
        ? space.selectedBorderWidth
        : space.borderWidth;

    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.standard,
      // 글자를 키우면 카드가 늘어난다 — 고정 높이면 설명이 잘린다
      constraints: BoxConstraints(minHeight: minHeight.h),
      padding: EdgeInsets.fromLTRB(
        _inset.w - borderWidth,
        _inset.w - borderWidth,
        _checkRight.w - borderWidth,
        _inset.w - borderWidth,
      ),
      decoration: BoxDecoration(
        color: isSelected ? colors.goalSelectedFill : colors.surface,
        borderRadius: BorderRadius.circular(space.cardRadius.r),
        border: Border.all(
          color: isSelected ? colors.checkDone : colors.border,
          width: borderWidth,
        ),
      ),
      child: Row(
        children: [
          Opacity(
            opacity: isLocked ? _lockedExampleOpacity : 1,
            child: ImageStyleExampleTile(style: style),
          ),
          SizedBox(width: _exampleToText.w),
          Expanded(
            // 글 두 덩어리가 카드 가운데에 선다 (한 줄 설명은 위 27, 두 줄은 위 17).
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: _titleToBadge.w,
                  runSpacing: _titleToBadge.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      style.label,
                      style: typo.imageStyleOptionTitle.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (isLocked) const ProBadge(),
                    if (isCurrent)
                      ElumLabelChip(
                        label: context.l10n.imageStyleCurrentMark,
                        background: colors.checkDone,
                        foreground: colors.surface,
                      ),
                  ],
                ),
                SizedBox(height: _titleToBody.h),
                Text(
                  // Flutter 는 한글을 글자 단위로 끊어 `넣어/요.` 처럼 갈라진다 —
                  // 띄어쓰기에서만 줄바꿈하게 한다. 낭독기에는 원문을 준다.
                  keepWords(
                    _breakAtSentence(style.description),
                    locale: context.appLocale,
                  ),
                  semanticsLabel: style.description,
                  // 색 `#74757D`. 두 줄인 설명만 줄 높이 1.2 다(`1274:10078`).
                  style: typo.imageStyleOptionBody.copyWith(
                    height: style == ImageStyle.symbol ? 1.2 : 1.0,
                    color: colors.routineTileLabel,
                  ),
                ),
                if (costText case final costText?) ...[
                  SizedBox(height: _bodyToCost.h),
                  CreditCostLabel(
                    text: costText,
                    textAlign: TextAlign.start,
                    style: typo.creditCaption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: _textToCheck.w),
          isLocked ? const _LockMark() : ElumCheckCircle(isChecked: isSelected),
        ],
      ),
    );
  }
}

/// 그림 방식 예시 판: 네 방식 같은 바탕 + 같은 여백 위에 그림 (contain)
/// 카드 52×52 r8 여백 6 기준, 다른 크기(바꾸기 요약 26)는 같은 비율로 줄임 (#1541)
class ImageStyleExampleTile extends StatelessWidget {
  const ImageStyleExampleTile({
    super.key,
    required this.style,
    this.size = ImageStyleOptionCard._exampleSize,
  });

  final ImageStyle style;

  /// 판 한 변 (설계 단위, 화면 배율 적용 전)
  final double size;

  @override
  Widget build(BuildContext context) {
    final ratio = size / ImageStyleOptionCard._exampleSize;
    final tileSize = size.w;
    final outerRadius = (ImageStyleOptionCard._exampleRadius * ratio).r;
    final innerRadius = outerRadius / 2;

    // 장식 그림 (카드 이름이 이미 뜻을 말함)
    final Widget picture = switch (style) {
      // 만화 그림: 카드에 실제로 그려지는 만화 인물 (서버 CardImageSubject.CHILD)
      ImageStyle.character => Image.asset(
        AppAssets.imageStyleCartoon,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
      ImageStyle.realistic => Image.asset(
        AppAssets.imageStyleRealistic,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
      ImageStyle.symbol => SvgPicture.asset(
        AppAssets.imageStyleSymbol,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
      ImageStyle.emoji => SvgPicture.asset(
        AppAssets.imageStyleEmoji,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    };

    return Container(
      width: tileSize,
      height: tileSize,
      padding: EdgeInsets.all((ImageStyleOptionCard._examplePadding * ratio).w),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(outerRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: picture,
      ),
    );
  }
}

/// 잠긴 방식의 체크 자리: 체크와 같은 크기의 자물쇠 (회색, 고를 수 없음)
class _LockMark extends StatelessWidget {
  const _LockMark();

  @override
  Widget build(BuildContext context) {
    final size = ImageStyleOptionCard._checkSize.w;
    return SvgPicture.asset(
      AppAssets.iconLock,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(
        context.colors.routineTileLabel,
        BlendMode.srcIn,
      ),
      // 이름 옆 PRO 배지가 이미 잠김을 말한다
      excludeFromSemantics: true,
    );
  }
}
