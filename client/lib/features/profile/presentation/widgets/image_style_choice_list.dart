import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/credit_cost_label.dart';
import '../../../../core/widgets/image_style_option_card.dart';
import '../../../../core/widgets/selectable_group.dart';
import '../../../../shared/models/character.dart';
import '../../../../shared/models/image_style.dart';
import '../../../credit/application/credit_costs.dart';
import '../../../member/application/image_style_choice.dart';
import '../../../member/application/plan_access.dart';

/// 그림 방식 고르기 목록 단일 부품 (#1541): 이룸이 정보·일과 만들기 시트, 보호자 설정, 온보딩 공통
/// 비용 한 문장 > 카드 넷 (잠금 · Pro 안내 · 지금 쓰는 표시 · 그림 방식만 비용 줄). 저장 시점은 부르는 쪽
class ImageStyleChoiceList extends ConsumerWidget {
  const ImageStyleChoiceList({
    super.key,
    required this.selected,
    required this.character,
    required this.onChosen,
    this.current,
    this.cardGap = defaultCardGap,
    this.isEnabled = true,
  });

  /// 체크가 찬 방식
  final ImageStyle selected;

  /// 지금 쓰는 방식 (`지금 쓰는 방식` 알약). null 이면 표시 없음 (온보딩: 아직 저장 전)
  final ImageStyle? current;

  /// 캐릭터 예시에 그릴 이룸이 캐릭터
  final CardCharacter character;

  /// Pro 확인을 거친 뒤 고른 방식 (잠긴 방식을 결제 없이 닫으면 안 부름)
  final ValueChanged<ImageStyle> onChosen;

  /// 카드 사이 (시안 16, 온보딩은 한 화면에 넣으려 8)
  final double cardGap;

  /// 저장 중이면 false (고른 값이 바뀌지 않게)
  final bool isEnabled;

  static const defaultCardGap = 16.0;

  /// 비용 문장 > 첫 카드
  static const _noteToCards = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final costs = ref.watch(routineCreateCreditCostsProvider);
    final planAccess = ref.watch(planAccessProvider);

    // 일과 글 비용은 방식과 무관 > 목록 위 한 문장, 그림 비용은 그리는 방식 카드에만
    final routineNote = costs == null
        ? null
        : costs.routine == 0
        ? l10n.imageStyleCostNoteFree
        : l10n.imageStyleCostNote(costs.routine);
    String? costTextOf(ImageStyle style) =>
        costs != null && style.drawsCardImages
        ? l10n.imageStyleCreditImage(costs.image)
        : null;
    String? currentMarkOf(ImageStyle style) =>
        style == current ? l10n.imageStyleCurrentMark : null;

    final group = SelectableGroup<ImageStyle>(
      items: ImageStyle.values,
      selected: {selected},
      // 늘 하나가 골라져 있음 (해제 없음)
      allowDeselect: false,
      gap: cardGap.h,
      asRadio: true,
      // Pro 방식은 권한이 없으면 Pro 기능 설명 > 사면 그 방식 (#1149)
      onChanged: (next) async {
        if (!isEnabled || next.isEmpty) return;
        final chosen = await chooseImageStyle(context, ref, next.first);
        if (chosen != null) onChosen(chosen);
      },
      itemBuilder: (context, style, isSelected) => ImageStyleOptionCard(
        style: style,
        isSelected: isSelected,
        character: character,
        isLocked: isImageStyleLocked(style, planAccess),
        isCurrent: style == current,
        costText: costTextOf(style),
      ),
      semanticLabelOf: (style) => ImageStyleOptionCard.semanticLabel(
        style,
        currentMark: currentMarkOf(style),
        costText: costTextOf(style),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (routineNote != null) ...[
          Padding(
            // 판 위 곁말은 글선
            padding: EdgeInsets.symmetric(horizontal: context.space.cardInset.w),
            child: Align(
              alignment: Alignment.centerLeft,
              child: CreditCostLabel(
              text: routineNote,
              textAlign: TextAlign.start,
              style: context.typo.creditCaption.copyWith(
                color: context.colors.textSecondary,
              ),
              ),
            ),
          ),
          SizedBox(height: _noteToCards.h),
        ],
        group,
      ],
    );
  }
}
