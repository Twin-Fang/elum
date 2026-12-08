import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/haptics/tap_haptics.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/layout/app_text_scale.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../domain/card_add_picture_choice.dart';
import '../../../../core/theme/app_spacing.dart';

/// 카드 추가하기 시트 맨 위 그림 고르기: 칸 3개 (AI로 그리기 · 사진 넣기 · 나중에), 고른 칸은 목표 고르기와 같은 민트 판 · 테두리
/// AI 그림 방식이 아니면 AI 칸 없이 2개. 글자가 크면 한 줄에 하나씩
class CardAddPicturePicker extends StatelessWidget {
  const CardAddPicturePicker({
    super.key,
    required this.selected,
    required this.canDrawAiPicture,
    required this.onSelected,
  });

  final CardAddPictureChoice selected;

  /// 이룸이 그림 방식이 AI 로 그리는가 (아니면 AI 칸 없음)
  final bool canDrawAiPicture;
  final ValueChanged<CardAddPictureChoice> onSelected;

  static const _tileGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final choices = [
      if (canDrawAiPicture) CardAddPictureChoice.ai,
      CardAddPictureChoice.photo,
      CardAddPictureChoice.later,
    ];
    final tiles = [
      for (final choice in choices)
        _PictureChoiceTile(choice: choice, isSelected: choice == selected, onTap: () => onSelected(choice)),
    ];
    if (AppTextScale.isLargeTextOf(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final tile in tiles) Padding(padding: EdgeInsets.only(bottom: _tileGap.h), child: tile),
        ],
      );
    }
    // 칸 높이를 가장 큰 칸에 맞춤 (시트 스크롤 안이라 높이 한도가 없음)
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < tiles.length; index++) ...[
            if (index > 0) SizedBox(width: _tileGap.w),
            Expanded(child: tiles[index]),
          ],
        ],
      ),
    );
  }
}

class _PictureChoiceTile extends StatelessWidget {
  const _PictureChoiceTile({required this.choice, required this.isSelected, required this.onTap});

  final CardAddPictureChoice choice;
  final bool isSelected;
  final VoidCallback onTap;

  static const _iconSize = 22.0;
  static const _iconToLabel = 6.0;
  static const _paddingV = 14.0;
  static const _paddingH = 6.0;
  static const _radius = AppSpacing.standardInnerRadius;
  static const _selectedBorderWidth = 1.5;

  String _label(BuildContext context) => switch (choice) {
        CardAddPictureChoice.ai => context.l10n.cardAddPictureAi,
        CardAddPictureChoice.photo => context.l10n.cardAddPicturePhoto,
        CardAddPictureChoice.later => context.l10n.cardAddPictureLater,
      };

  String get _iconAsset => switch (choice) {
        CardAddPictureChoice.ai => AppAssets.iconSparkles,
        CardAddPictureChoice.photo => AppAssets.iconCamera,
        CardAddPictureChoice.later => AppAssets.iconTimePast,
      };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      child: AppPressable(
        onTap: withTapHaptic(onTap),
        child: AnimatedContainer(
          duration: AppMotion.instant,
          curve: AppMotion.standard,
          padding: EdgeInsets.symmetric(vertical: _paddingV.h, horizontal: _paddingH.w),
          decoration: BoxDecoration(
            color: isSelected ? colors.goalSelectedFill : colors.surface,
            borderRadius: BorderRadius.circular(_radius.r),
            border: Border.all(
              color: isSelected ? colors.goalSelectedBorder : colors.border,
              width: isSelected ? _selectedBorderWidth : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                _iconAsset,
                width: _iconSize.w,
                height: _iconSize.w,
                excludeFromSemantics: true,
                colorFilter: ColorFilter.mode(
                  colors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(height: _iconToLabel.h),
              Text(
                _label(context),
                textAlign: TextAlign.center,
                style: context.typo.editChipLabel.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
