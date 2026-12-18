import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_choice_chip.dart';
import '../../../../core/widgets/pro_upsell_button.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/settings_switch_tile.dart';
import '../../../../core/widgets/settings_tile.dart';
import '../../domain/card_export_options.dart';
import 'card_export_format_tiles.dart';

/// Free 가 잠긴 값을 고름 > 그 값으로 바꾼 설정 (Pro 미리 보기로만 그림, 저장 설정은 그대로)
typedef CardExportLockedPick = void Function(CardExportOptions previewOptions, CardExportLock lock);

/// 잠긴 값의 종류: 모양·배치(`cardExportAllLayouts`) · 디자인(`cardExportAllThemes`)
enum CardExportLock { layout, theme }

/// 카드 저장 옵션 (미리 보기 아래 스크롤 칸): (안내) > 모양 타일 > 디자인 · 용지 방향 · 한 장에 · 카드 문장 > (Free) Pro 안내
///
/// 줄 이름은 모두 같은 크기·진하기 (묶음 제목 없음). 누르면 바로 바뀜. Free 는 잠긴 값을 PRO 배지와 함께 보이고 고르면 Pro 미리 보기
class CardExportOptionsPanel extends StatelessWidget {
  const CardExportOptionsPanel({
    super.key,
    required this.options,
    required this.onChanged,
    required this.canUseAllLayouts,
    required this.canUseAllThemes,
    required this.shouldShowProLayouts,
    required this.shouldShowProThemes,
    required this.onLockedPick,
    this.notices = const [],
    this.onUpsellTap,
  });

  /// 지금 보이는 설정 (Pro 미리 보기 중이면 그 값)
  final CardExportOptions options;
  final ValueChanged<CardExportOptions> onChanged;

  /// 모양·배치를 모두 고를 수 있는가 (`cardExportAllLayouts`)
  final bool canUseAllLayouts;

  /// 디자인을 모두 고를 수 있는가 (`cardExportAllThemes`)
  final bool canUseAllThemes;

  /// 잠긴 모양을 PRO 배지와 함께 보이는가 (살 수 없으면 숨김)
  final bool shouldShowProLayouts;

  /// 잠긴 디자인을 PRO 배지와 함께 보이는가 (살 수 없으면 숨김)
  final bool shouldShowProThemes;

  final CardExportLockedPick onLockedPick;

  /// 맨 위 안내 줄 (그림 일부 실패 · 그림 없는 카드)
  final List<Widget> notices;

  /// 맨 아래 Pro 안내의 버튼 (null 이면 안내를 그리지 않음)
  final VoidCallback? onUpsellTap;

  static const _blockGap = 20.0;
  static const _labelToContent = 10.0;
  static const _labelInsetH = 4.0;
  static const _noticeGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final upsellTap = onUpsellTap;
    final themeChoices = [
      for (final theme in CardDesignTheme.values)
        if (!_isThemeLocked(theme) || shouldShowProThemes) theme,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final notice in notices) ...[notice, SizedBox(height: _noticeGap.h)],
        if (notices.isNotEmpty) SizedBox(height: (_blockGap - _noticeGap).h),
        // 모양 (살 수 없는 Free 는 카드 한 장씩만 남아 줄째 생략)
        if (canUseAllLayouts || shouldShowProLayouts) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: _labelInsetH.w),
            child: Text(l10n.cardExportFormatSection, style: _rowLabelStyle(context)),
          ),
          SizedBox(height: _labelToContent.h),
          CardExportFormatTiles(selected: options.format, isLocked: _isFormatLocked, onSelected: _onFormatSelected),
          SizedBox(height: _blockGap.h),
        ],
        SettingsGroup(
          children: [
            // 디자인: 고를 값이 둘 이상일 때만
            if (themeChoices.length > 1)
              _ChipRow<CardDesignTheme>(
                label: l10n.cardExportThemeSection,
                values: themeChoices,
                selected: options.theme,
                labelOf: (theme) => themeLabelOf(context, theme),
                isLocked: _isThemeLocked,
                onSelected: _onThemeSelected,
              ),
            // 용지 방향: A4 모양일 때만 (카드 한 장씩은 카드 크기 그대로)
            if (options.format.hasPaperLayout)
              _ChipRow<PaperOrientation>(
                label: l10n.cardExportOrientationRow,
                values: PaperOrientation.values,
                selected: options.orientation,
                labelOf: (orientation) => _orientationLabel(context, orientation),
                onSelected: (orientation) => onChanged(options.copyWith(orientation: orientation)),
              ),
            if (options.format == CardExportFormat.cutCards)
              _ChipRow<CardsPerPage>(
                label: l10n.cardExportPerPageRow,
                values: CardsPerPage.values,
                selected: options.cardsPerPage,
                labelOf: (perPage) => l10n.cardExportPerPage(perPage.count),
                onSelected: (perPage) => onChanged(options.copyWith(cardsPerPage: perPage)),
              ),
            SettingsSwitchTile(
              label: l10n.cardExportIncludeText,
              value: options.shouldIncludeText,
              onChanged: (value) => onChanged(options.copyWith(shouldIncludeText: value)),
            ),
          ],
        ),
        if (upsellTap != null) ...[
          SizedBox(height: _blockGap.h),
          _UpsellCard(onTap: upsellTap),
        ],
      ],
    );
  }

  /// 옵션 줄 이름 글자 (모양 · 묶음 안 줄 공통, 위계 하나)
  static TextStyle _rowLabelStyle(BuildContext context) =>
      context.typo.settingsTileLabel.copyWith(color: context.colors.textPrimary);

  // 모양 고름: 잠긴 모양이면 Pro 미리 보기, 아니면 설정 변경
  void _onFormatSelected(CardExportFormat format) {
    if (format == options.format) return;
    final next = options.copyWith(format: format);
    _isFormatLocked(format) ? onLockedPick(next, CardExportLock.layout) : onChanged(next);
  }

  void _onThemeSelected(CardDesignTheme theme) {
    if (theme == options.theme) return;
    final next = options.copyWith(theme: theme);
    _isThemeLocked(theme) ? onLockedPick(next, CardExportLock.theme) : onChanged(next);
  }

  bool _isFormatLocked(CardExportFormat format) => !canUseAllLayouts && format != CardExportFormat.cardImages;

  bool _isThemeLocked(CardDesignTheme theme) => theme.isProOnly && !canUseAllThemes;

  /// 디자인 > 이름
  static String themeLabelOf(BuildContext context, CardDesignTheme theme) {
    final l10n = context.l10n;
    return switch (theme) {
      CardDesignTheme.basic => l10n.cardExportThemeBasic,
      CardDesignTheme.monochrome => l10n.cardExportThemeMonochrome,
      CardDesignTheme.largeText => l10n.cardExportThemeLargeText,
    };
  }

  static String _orientationLabel(BuildContext context, PaperOrientation orientation) => switch (orientation) {
    PaperOrientation.portrait => context.l10n.cardExportOrientationPortrait,
    PaperOrientation.landscape => context.l10n.cardExportOrientationLandscape,
  };
}

/// 묶음 안 한 줄: 이름 > 칩 (넘치면 다음 줄로, 옆으로 밀어 가장자리에서 잘리지 않게). 잠긴 값은 PRO 배지
class _ChipRow<T> extends StatelessWidget {
  const _ChipRow({
    required this.label,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.isLocked,
  });

  final String label;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  /// 이 값이 잠겼는가 (null 이면 잠긴 값 없음)
  final bool Function(T value)? isLocked;

  /// 좌우: 같은 묶음의 켜고 끄기 줄 글자와 왼쪽을 맞춤
  static const _paddingH = SettingsTile.cardPadLeft;
  static const _paddingV = 14.0;
  static const _labelToChips = 10.0;
  static const _chipGap = 6.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _paddingH.w, vertical: _paddingV.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: CardExportOptionsPanel._rowLabelStyle(context)),
          SizedBox(height: _labelToChips.h),
          Wrap(
            spacing: _chipGap.w,
            runSpacing: _chipGap.h,
            children: [
              for (final choice in values)
                ElumChoiceChip(
                  label: labelOf(choice),
                  isSelected: choice == selected,
                  shouldShowProBadge: isLocked?.call(choice) ?? false,
                  onTap: () => onSelected(choice),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Free 맨 아래 Pro 안내: 제목 > 한 줄 > 민트 테두리 버튼 (주 버튼은 아래 다운로드 하나)
class _UpsellCard extends StatelessWidget {
  const _UpsellCard({required this.onTap});

  final VoidCallback onTap;

  static const _padding = 20.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(_padding.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.space.cardRadius.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.cardExportUpsellTitle, style: CardExportOptionsPanel._rowLabelStyle(context)),
          SizedBox(height: context.space.xs.h / 2),
          Text(l10n.cardExportUpsellBody, style: context.typo.caption.copyWith(color: colors.textSecondary)),
          SizedBox(height: context.space.md.h),
          ProUpsellButton(style: ProUpsellStyle.outlined, onTap: onTap),
        ],
      ),
    );
  }
}
