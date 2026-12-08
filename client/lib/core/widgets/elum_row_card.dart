import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../layout/app_text_scale.dart';
import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';

/// 줄 카드 바탕: 흰 판 · 1px 테두리 · 모서리 20 (시트 입력칸과 같은 모양). 녹음 칸 · 보호자 홈 안내 카드가 함께 씀
/// 높이는 [minHeight] 부터 글 높이만큼 자람 (글자 배율이 커져도 넘치지 않게)
class ElumRowCardFrame extends StatelessWidget {
  const ElumRowCardFrame({super.key, required this.minHeight, required this.child});

  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.space.cardRadius.r),
        border: Border.all(color: colors.border),
      ),
      // 낭독기가 카드 내용이 바뀔 때마다 바로 읽는다
      child: Semantics(liveRegion: true, child: child),
    );
  }
}

/// 왼쪽 글자 (제목 · 설명) + 오른쪽 버튼들
/// 한 줄 배치: 버튼 1개이거나 설명이 없을 때. 그 외(설명 + 버튼 2개 이상, 글자 배율 큼) > 글 아래 버튼 줄
class ElumRowCardRow extends StatelessWidget {
  const ElumRowCardRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  bool _shouldStackActions(BuildContext context) {
    if (actions.isEmpty) return false;
    if (AppTextScale.isLargeTextOf(context)) return true;
    return subtitle != null && actions.length >= 2;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Row(
      children: [
        if (leading != null) ...[leading!, SizedBox(width: 8.w)],
        Expanded(child: _texts(context)),
      ],
    );
    if (_shouldStackActions(context)) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            texts,
            SizedBox(height: 4.h),
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(alignment: WrapAlignment.end, spacing: 4.w, children: actions),
            ),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(child: texts),
        for (final action in actions) ...[SizedBox(width: 4.w), action],
      ],
    );
  }

  Widget _texts(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: typo.editChipLabel.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: 2.h),
          Text(
            subtitle!,
            style: typo.bodySmall.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// 줄 카드 버튼: 아이콘 + 글자 알약. 보이는 알약은 작아도 누름 영역은 48 이상
class ElumRowCardChip extends StatelessWidget {
  const ElumRowCardChip({super.key, required this.label, required this.onTap, this.iconAsset});

  final String label;
  final String? iconAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Align(
          widthFactor: 1,
          child: Container(
            constraints: BoxConstraints(minHeight: context.space.chipH.h),
            padding: EdgeInsets.symmetric(horizontal: context.space.chipPaddingH.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: colors.editChipBg,
              borderRadius: BorderRadius.circular(context.space.pillRadius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconAsset != null) ...[ElumRowCardIcon(asset: iconAsset!), SizedBox(width: 4.w)],
                Text(
                  label,
                  style: context.typo.editChipLabel.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `fi-br` 16 아이콘 (남색)
class ElumRowCardIcon extends StatelessWidget {
  const ElumRowCardIcon({super.key, required this.asset});

  final String asset;

  static const _size = 16.0;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: _size.w,
      height: _size.w,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(context.colors.textPrimary, BlendMode.srcIn),
    );
  }
}
