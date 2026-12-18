import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/elum_check_circle.dart';
import '../../../../core/widgets/pro_badge.dart';
import 'print_sheets.dart';

/// 카드 저장 미리 보기 (화면 위 고정 칸): 지면 한 장씩 옆으로 넘김 > 쪽 점 (Pro 미리 보기면 안내 한 줄)
///
/// 보이는 쪽만 만든다 (PageView.builder). 저장 굽기는 원본 해상도 지면을 따로 그림 (`card_export_capture.dart`)
class CardExportPreview extends StatefulWidget {
  const CardExportPreview({
    super.key,
    required this.sheets,
    required this.changeKey,
    required this.excludedCardIds,
    required this.onToggleCard,
    this.proPreviewLine,
  });

  /// 미리 보기 지면 (칸 크기로 푼 그림)
  final List<PrintSheet> sheets;

  /// 모양·디자인 등이 바뀌었는지 가르는 값: 바뀌면 지면이 잠깐 흐려졌다 바뀜
  final Object changeKey;

  /// 카드 한 장씩에서 뺀 카드 (흐리게 + 빈 체크)
  final Set<String> excludedCardIds;
  final ValueChanged<String> onToggleCard;

  /// Free 가 잠긴 값을 고른 Pro 미리 보기면 아래 한 줄 (PRO 배지와 함께, 빼고 넣기 없음)
  final String? proPreviewLine;

  @override
  State<CardExportPreview> createState() => _CardExportPreviewState();
}

class _CardExportPreviewState extends State<CardExportPreview> with SingleTickerProviderStateMixin {
  static const _pagerToFooter = 8.0;
  static const _footerHeight = 24.0;
  static const _badgeInset = 8.0;

  /// 바뀐 것을 알리는 흐림에서 시작하는 불투명도
  static const _changeFadeStartOpacity = 0.35;

  final _pageController = PageController();
  int _pageIndex = 0;

  /// 옵션이 바뀌면 지면이 잠깐 흐려졌다 돌아옴 (PageView 는 그대로라 넘긴 쪽 유지)
  late final _changeFade = AnimationController(vsync: this, value: 1, duration: AppMotion.fast);
  late final _changeOpacity = Tween<double>(begin: _changeFadeStartOpacity, end: 1)
      .animate(CurvedAnimation(parent: _changeFade, curve: AppMotion.entry));

  @override
  void didUpdateWidget(CardExportPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 모양을 바꿔 쪽 수가 바뀌면 첫 쪽으로 (점이 범위를 넘지 않게)
    if (widget.sheets.length != oldWidget.sheets.length) {
      _pageIndex = 0;
      if (_pageController.hasClients) _pageController.jumpToPage(0);
    }
    // 동작 줄이기면 흐림 없이 바로
    if (widget.changeKey != oldWidget.changeKey && !AppMotion.isReducedMotionOf(context)) {
      _changeFade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _changeFade.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isProPreview = widget.proPreviewLine != null;
    final pager = PageView.builder(
      controller: _pageController,
      itemCount: widget.sheets.length,
      onPageChanged: (index) => setState(() => _pageIndex = index),
      itemBuilder: (context, index) {
        final sheet = widget.sheets[index];
        final cardId = sheet.cardId;
        return Center(
          child: _PreviewSheet(
            sheet: sheet,
            isExcluded: cardId != null && widget.excludedCardIds.contains(cardId),
            onToggle: cardId == null || isProPreview ? null : () => widget.onToggleCard(cardId),
          ),
        );
      },
    );
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: FadeTransition(opacity: _changeOpacity, child: pager)),
              if (isProPreview) Positioned(top: _badgeInset.h, left: _badgeInset.w, child: const ProBadge()),
            ],
          ),
        ),
        SizedBox(height: _pagerToFooter.h),
        SizedBox(height: _footerHeight.h, child: Center(child: _footer(context))),
      ],
    );
  }

  // 아래 한 줄: Pro 미리 보기 안내 > 쪽 점 (여러 장일 때)
  Widget _footer(BuildContext context) {
    final caption = context.typo.caption.copyWith(color: context.colors.textSecondary);
    final proPreviewLine = widget.proPreviewLine;
    if (proPreviewLine != null) {
      return Text(proPreviewLine, style: caption, maxLines: 1, overflow: TextOverflow.ellipsis);
    }
    if (widget.sheets.length <= 1) return const SizedBox.shrink();
    return _PageDots(count: widget.sheets.length, index: _pageIndex.clamp(0, widget.sheets.length - 1));
  }
}

/// 미리 보기 한 장: 칸에 맞춰 줄인 지면. 카드 한 장씩이면 카드 안쪽 위 ✓ (눌러서 빼고 넣기)
class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.sheet, required this.isExcluded, this.onToggle});

  final PrintSheet sheet;
  final bool isExcluded;
  final VoidCallback? onToggle;

  /// 뺀 지면 흐림
  static const _excludedOpacity = 0.4;
  static const _checkInset = 10.0;

  @override
  Widget build(BuildContext context) {
    final page = AspectRatio(
      aspectRatio: sheet.size.aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: context.colors.border)),
        child: FittedBox(child: SizedBox.fromSize(size: sheet.size, child: sheet.page)),
      ),
    );
    final onToggle = this.onToggle;
    if (onToggle == null) return page;
    return Semantics(
      button: true,
      selected: !isExcluded,
      child: AppPressable(
        onTap: onToggle,
        scaleDown: AppPressable.scaleCard,
        child: AspectRatio(
          aspectRatio: sheet.size.aspectRatio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Opacity(opacity: isExcluded ? _excludedOpacity : 1, child: page),
              Positioned(top: _checkInset.w, right: _checkInset.w, child: ElumCheckCircle(isChecked: !isExcluded)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 쪽 표시: 밝은 바탕에서 읽히는 진한 점 (지금 쪽만 길쭉). 쪽이 많으면 `3 / 12` 글로
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  /// 점으로 보이는 최대 쪽 수 (넘으면 숫자)
  static const _maxDotCount = 8;
  static const _dotSize = 8.0;
  static const _activeDotWidth = 20.0;
  static const _dotGap = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (count > _maxDotCount) {
      return Text('${index + 1} / $count', style: context.typo.caption.copyWith(color: colors.textPrimary));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var dot = 0; dot < count; dot++)
          AnimatedContainer(
            duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.fast,
            curve: AppMotion.standard,
            margin: EdgeInsets.symmetric(horizontal: (_dotGap / 2).w),
            width: (dot == index ? _activeDotWidth : _dotSize).w,
            height: _dotSize.w,
            decoration: BoxDecoration(
              // 지금 쪽 진한 글자색, 나머지 보조 글자색 (밝은 바탕에서도 보임)
              color: dot == index ? colors.textPrimary : colors.textSecondary,
              borderRadius: BorderRadius.circular(_dotSize.w),
            ),
          ),
      ],
    );
  }
}
