import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../l10n/l10n_context.dart';
import '../layout/app_text_scale.dart';
import '../text/keep_words.dart';
import '../theme/app_spacing.dart';
import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'elum_spinner.dart';
import 'pro_badge.dart';

/// 설정 목록의 한 줄. 항목이 늘어도 이 위젯만 반복하면 된다.
///
/// 보호자 설정 화면에서만 쓰다가 약관 목록 화면이 같은 모양을 필요로 해서
/// 공통으로 올렸다. 두 화면이 각자 줄을 그리면 여백과 화살표가
/// 조금씩 달라진다.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.valueText,
    this.showChevronWithValue = false,
    this.shouldShowChevron = true,
    this.loading = false,
    this.isInCard = true,
    this.shouldShowProBadge = false,
    this.valueChip,
    this.leadingIllustrationAsset,
    this.shouldReserveLeadingSlot = false,
    this.subtitle,
  });

  final String label;
  final VoidCallback? onTap;

  /// 오른쪽에 보여줄 값 (예: 앱 버전). **값이 있으면 화살표 대신 이 글자를 그린다.**
  ///
  /// 값을 보여주는 줄은 누를 곳이 아니다 — 화살표를 함께 두면 들어갈 화면이
  /// 있는 것처럼 읽힌다.
  final String? valueText;

  /// 값을 보여주면서 **들어갈 화면도 있는** 줄이면 true — 값 옆에 화살표를 함께 그린다.
  /// (`그림 방식  만화 ›`) 기본 false 라 앱 정보처럼 값만 보여주는 기존 줄은 그대로다.
  final bool showChevronWithValue;

  /// 값이 없을 때 `>` 를 그리는가. 누르면 화면이 넘어가지 않고 팝업만 뜨는 줄(`보상 없애기`)은 false
  final bool shouldShowChevron;

  /// 되돌릴 수 없는 항목. 색으로 구분해 실수로 누르는 것을 줄인다.
  final bool destructive;

  /// 이 줄이 부른 작업(로그아웃 등)을 기다리는 중. 오른쪽에 스피너가 돌고 누를 수 없다.
  final bool loading;

  /// 흰 묶음 카드 안의 줄이다 (Figma `1532:7501`: 높이 56, 안쪽 여백 왼쪽 20·오른쪽 16, 검정 글자, 얇은 화살표).
  /// false 는 옛 평면 줄(`1022:4467`, 높이 60)이다. 화살표는 둘 다 시안 `fi-br-angle-small` 이다.
  /// 새 화면은 [SettingsGroup] 안에 기본값(true)으로 쓴다.
  final bool isInCard;

  /// 이름 뒤 [ProBadge]: Free 라 들어가면 Pro 미리 보기인 Pro 줄 (#1170)
  final bool shouldShowProBadge;

  /// 오른쪽 값 자리에 글자 대신 그릴 칩 (내 요금제 `Free` · `PRO`, #1189). 있으면 [valueText] 대신 그림
  final Widget? valueChip;

  /// 이름 왼쪽 작은 3D 그림 (AppAssets.featureIcon* 등, 주요 줄만). null 이면 없음
  final String? leadingIllustrationAsset;

  /// 그림은 없지만 같은 묶음의 그림 줄과 글 시작을 맞추려고 그림 자리만 비움
  final bool shouldReserveLeadingSlot;

  /// 이름 아래 회색 한 줄 (누르면 무슨 일이 생기는지 등). null 이면 자리 없음
  final String? subtitle;

  /// 이름 > 아래 한 줄 간격
  static const subtitleGap = 4.0;

  /// 왼쪽 3D 그림 28 · 그림 > 이름 12
  static const leadingIllustrationSize = 28.0;
  static const leadingIllustrationGap = 12.0;

  /// 시안(`1022:4467`) 실측 — 줄 높이 60, 좌우 안쪽 여백 16.
  static const _height = 60.0;
  static const _padH = 16.0;

  /// 묶음 카드 줄 (Figma `1532:7501`)
  static const cardHeight = 56.0;
  static const cardPadLeft = AppSpacing.standardCardInset;
  static const cardPadRight = 16.0;

  /// 묶음 카드 줄의 화살표 (24×24 상자)와 값·화살표 사이
  static const cardChevronSize = 24.0;
  static const cardValueGap = 12.0;

  /// 글자가 커져 줄이 늘어났을 때 위아래가 붙지 않게 하는 여백. 기본 크기에서는 최소 높이 안에 들어간다.
  static const _padV = 8.0;

  /// 같은 줄 모양을 따르는 다른 목록(함께하는 사람)이 쓴다 — 두 곳이 따로 적으면 어긋난다.
  static const height = _height;
  static const padH = _padH;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = valueText;
    const chevron = SettingsCardChevron();
    final labelColor = destructive
        ? colors.settingsDestructive
        : (isInCard ? colors.settingsCardLabel : colors.textPrimary);

    final isValueBelowLabel = valueChip == null && value != null && value.isNotEmpty && !loading && AppTextScale.isLargeTextOf(context);
    final labelText = Text(
      label,
      style: context.typo.settingsTileLabel.copyWith(
        // 흐리게 하면 "못 누르는 항목"으로 읽힌다. 누를 수 있다는 것과
        // 위험하다는 것을 동시에 전해야 한다.
        color: labelColor,
        // 평면 시안은 회원탈퇴만 굵다. 묶음 카드 시안은 모두 같은 굵기다.
        fontWeight: destructive && !isInCard ? FontWeight.w500 : null,
      ),
    );
    final labelWithBadge = LabelWithProBadge(
      label: labelText,
      shouldShowProBadge: shouldShowProBadge,
    );
    Widget buildValueText(TextAlign align) => Text(
          value ?? '',
          textAlign: align,
          style: context.typo.settingsTileLabel.copyWith(
            color: isInCard ? colors.settingsCardValue : colors.textPlaceholder,
          ),
        );

    // 시안 높이는 최소값이다. 글자가 커져 줄이 늘어나면 다음 줄을 밀어낸다.
    final row = ConstrainedBox(
      // 최소 높이를 Row 에 직접 걸어 기본 크기에서는 고정 높이와 같은 세로 가운데 배치가 된다.
      constraints: BoxConstraints(
        minHeight: (isInCard ? cardHeight : _height).h,
      ),
      // **구분선을 긋지 않는다.** 시안은 줄 사이가 배경 그대로다 — 렌더의
      // 경계 픽셀을 재 보면 배경색이 끊기지 않고 이어진다.
      child: Padding(
        padding: isInCard
            ? EdgeInsets.only(left: cardPadLeft.w, right: cardPadRight.w)
            : EdgeInsets.symmetric(horizontal: _padH.w),
        child: Row(
          children: [
            if (leadingIllustrationAsset != null || shouldReserveLeadingSlot) ...[
              SettingsLeadingIllustration(asset: leadingIllustrationAsset),
              SizedBox(width: leadingIllustrationGap.w),
            ],
            Expanded(
              // 줄이 늘어날 때 위아래가 붙지 않게 글에만 여백을 둔다(기본 크기에서는 최소 높이 안).
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: _padV.h),
                // 이름 > (큰 글자면 값) > (있으면) 아래 한 줄. 큰 글자 값은 옆 140 칸에서 세 줄로 꺾이지 않게 이름 아래로
                child: !isValueBelowLabel && subtitle == null
                    ? labelWithBadge
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          labelWithBadge,
                          if (isValueBelowLabel) buildValueText(TextAlign.left),
                          if (subtitle case final subtitleText?) ...[
                            SizedBox(height: subtitleGap.h),
                            Text(
                              keepWords(subtitleText, locale: context.appLocale),
                              semanticsLabel: subtitleText,
                              style: context.typo.settingsGroupLabel.copyWith(color: colors.settingsGroupLabel),
                            ),
                          ],
                        ],
                      ),
              ),
            ),
            if (loading)
              ElumSpinner(size: 20.w, color: colors.settingsChevron)
            else if (valueChip case final chip?) ...[
              chip,
              if (showChevronWithValue) ...[SizedBox(width: cardValueGap.w), chevron],
            ] else ...[
              if (value != null && !isValueBelowLabel)
                // 값이 길어도 제목을 0 폭으로 밀어내지 않게 폭 상한을 둔다.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 140.w),
                  child: buildValueText(TextAlign.right),
                ),
              if (shouldShowChevron && (value == null || showChevronWithValue)) ...[
                if (value != null && !isValueBelowLabel)
                  SizedBox(width: (isInCard ? cardValueGap : 4).w),
                chevron,
              ],
            ],
          ],
        ),
      ),
    );

    // 값만 보여주는 줄은 눌림 반응을 주지 않는다. 눌러도 아무 일이 없는데
    // 줄어드는 반응이 오면 고장 난 것처럼 보인다.
    if (value != null && onTap == null) {
      // 읽기 프로그램이 "앱 정보, v1.24.1" 한 덩어리로 읽게 묶는다.
      return MergeSemantics(child: row);
    }
    return AppPressable(onTap: loading ? null : onTap, scaleDown: AppPressable.scaleCard, child: row);
  }
}

/// 설정 줄 왼쪽 3D 그림 자리 28 (그림이 없거나 못 읽으면 같은 크기 빈칸). 이름 줄·스위치 줄·앱 정보 줄 공통
class SettingsLeadingIllustration extends StatelessWidget {
  const SettingsLeadingIllustration({super.key, required this.asset});

  final String? asset;

  @override
  Widget build(BuildContext context) {
    final asset = this.asset;
    final size = SettingsTile.leadingIllustrationSize.w;
    final emptySlot = SizedBox(width: size, height: size);
    if (asset == null) return emptySlot;
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      // 그림을 못 읽어도 줄은 그대로 (글 시작선 유지)
      errorBuilder: (_, _, _) => emptySlot,
    );
  }
}

/// 묶음 카드 줄의 `>` (24×24, 시안 1532:7501 · 1736:8780). 설정 줄 모양을 따르는 다른 카드(내 정보 이룸이)도 쓴다
class SettingsCardChevron extends StatelessWidget {
  const SettingsCardChevron({super.key});

  @override
  Widget build(BuildContext context) {
    // 시안과 같은 SVG: 원본이 아래를 보므로 반시계 90°를 돌려 `>` 로 쓴다
    return Transform.rotate(
      angle: -math.pi / 2,
      child: SvgPicture.asset(
        AppAssets.iconAngleSmall,
        width: SettingsTile.cardChevronSize.w,
        height: SettingsTile.cardChevronSize.w,
        colorFilter: ColorFilter.mode(
          context.colors.settingsChevron,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
