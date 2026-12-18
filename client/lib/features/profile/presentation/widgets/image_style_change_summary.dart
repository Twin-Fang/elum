import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/credit_cost_label.dart';
import '../../../../core/widgets/elum_button.dart';
import '../../../../core/widgets/elum_secondary_button.dart';
import '../../../../core/widgets/image_style_option_card.dart';
import '../../../../shared/models/image_style.dart';
import '../../../credit/application/credit_costs.dart';
import '../../../member/application/plan_access.dart';

/// 그림 방식 바꾸기 아래 고정 요약 (#1541, 시안 summary A): 지금 > 바꿀 것 · 비용 · 남은 크레딧 > 확인 버튼
/// 고른 값이 지금 값이면 `지금 쓰는 방식이에요` + [onClose] 보조 버튼(없으면 버튼 없음). 꺼진 주 버튼은 두지 않음
class ImageStyleChangeSummary extends ConsumerWidget {
  const ImageStyleChangeSummary({
    super.key,
    required this.current,
    required this.selected,
    required this.onConfirm,
    this.onClose,
    this.isSaving = false,
  });

  /// 지금 저장된 방식
  final ImageStyle current;

  /// 목록에서 고른 방식 (아직 저장 전)
  final ImageStyle selected;

  /// `이 방식으로 바꾸기`: 고른 방식 저장
  final VoidCallback onConfirm;

  /// 고른 값이 지금 값일 때 `닫기` (시트). null 이면 버튼 없음 (설정 화면: 뒤로가기가 있음)
  final VoidCallback? onClose;

  /// 저장 중: 주 버튼 자리에 로딩
  final bool isSaving;

  /// 요약 칸 안쪽 여백 · 줄 사이 · 칸 > 버튼 · 예시 판 크기
  static const _panelPaddingH = 16.0;
  static const _panelPaddingV = 14.0;
  static const _lineGap = 8.0;
  static const _panelToButton = 12.0;
  static const _exampleSize = 26.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSameAsCurrent = selected == current;
    final onClose = this.onClose;
    final Widget? button = !isSameAsCurrent
        ? ElumButton(
            label: context.l10n.imageStyleChangeConfirm,
            loading: isSaving,
            onPressed: onConfirm,
          )
        : onClose == null
        ? null
        : ElumSecondaryButton(label: context.l10n.commonClose, onTap: onClose);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(context, ref, isSameAsCurrent: isSameAsCurrent),
        if (button != null) ...[SizedBox(height: _panelToButton.h), button],
      ],
    );
  }

  /// 흰 요약 칸: 방식 줄 > 비용 줄 (크레딧 꺼짐이면 방식 줄만)
  Widget _panel(
    BuildContext context,
    WidgetRef ref, {
    required bool isSameAsCurrent,
  }) {
    final colors = context.colors;
    final costLines = _costLines(context, ref);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: _panelPaddingH.w,
        vertical: _panelPaddingV.h,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.space.cardRadius.r),
      ),
      // 고른 방식이 바뀌면 요약이 살짝 바뀌는 모습으로
      child: AnimatedSwitcher(
        duration: AppMotion.fast,
        // 기본(가운데 정렬) 대신 왼쪽 위 정렬 (칸 폭을 다 씀)
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.topLeft,
          children: [...previousChildren, ?currentChild],
        ),
        child: Column(
          key: ValueKey(selected),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            isSameAsCurrent ? _keepRow(context) : _changeRow(context),
            for (final line in costLines) ...[
              SizedBox(height: _lineGap.h),
              Align(
                alignment: Alignment.centerLeft,
                child: CreditCostLabel(
                  text: line,
                  textAlign: TextAlign.start,
                  style: context.typo.creditCaption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 비용 줄 2개: 고른 방식의 그림 비용 · 지금 남은 크레딧 (모르는 값은 줄 생략)
  List<String> _costLines(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final costs = ref.watch(routineCreateCreditCostsProvider);
    if (costs == null) return const [];
    final available = ref.watch(availableCreditsProvider);
    final maxCards = ref.watch(maxCardsPerRoutineProvider);
    // AI 그림 권한이 없으면 서버가 그림 기호로 대신 그려 그림 비용 없음 (creditCostPreviewProvider 와 같은 판정)
    final canUseAiPictures = ref.watch(
      planAccessProvider.select((access) => access.canUseAiPictures),
    );
    final isDrawingAiPictures = selected.drawsCardImages && canUseAiPictures;
    return [
      isDrawingAiPictures
          ? l10n.imageStyleSummaryImageCost(costs.image, costs.image * maxCards)
          : l10n.imageStyleSummaryImageFree,
      if (available != null) l10n.imageStyleSummaryAvailable(available),
    ];
  }

  /// `[예시] 만화 그림 > [예시] 사진 같은 그림`
  Widget _changeRow(BuildContext context) {
    final colors = context.colors;
    final titleStyle = context.typo.imageStyleOptionTitle.copyWith(
      color: colors.textPrimary,
    );
    final gap = SizedBox(width: context.space.sm.w);
    return Semantics(
      container: true,
      label: context.l10n.imageStyleSummaryChangeSemantics(
        current.label,
        selected.label,
      ),
      child: ExcludeSemantics(
        // 큰 글자: 줄이 넘치면 다음 줄로 꺾임
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: context.space.xs.h,
          children: [
            _styleChip(current, titleStyle),
            gap,
            Text('>', style: titleStyle.copyWith(color: colors.textSecondary)),
            gap,
            _styleChip(selected, titleStyle),
          ],
        ),
      ),
    );
  }

  /// `[예시] 만화 그림 · 지금 쓰는 방식이에요`
  Widget _keepRow(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: context.space.sm.w,
      runSpacing: context.space.xs.h,
      children: [
        _styleChip(
          current,
          context.typo.imageStyleOptionTitle.copyWith(
            color: colors.textPrimary,
          ),
        ),
        Text(
          context.l10n.imageStyleSummaryKeepCurrent,
          style: context.typo.creditCaption.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// 작은 예시 판 + 방식 이름
  Widget _styleChip(ImageStyle style, TextStyle titleStyle) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ImageStyleExampleTile(style: style, size: _exampleSize),
      SizedBox(width: _lineGap.w),
      Flexible(child: Text(style.label, style: titleStyle)),
    ],
  );
}
