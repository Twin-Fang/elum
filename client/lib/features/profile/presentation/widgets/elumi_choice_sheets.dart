import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/character_card.dart';
import '../../../../core/widgets/elum_bottom_sheet.dart';
import '../../../../core/widgets/elum_sheet_frame.dart';
import '../../../../core/widgets/selectable_group.dart';
import '../../../../shared/models/character.dart';
import '../../../../shared/models/image_style.dart';
import 'image_style_change_summary.dart';
import 'image_style_choice_list.dart';

/// 캐릭터 바꾸기 시트: 카드 2장 중 하나를 누르면 바로 닫히며 고른 캐릭터를 돌려줌 (#660, #1541)
/// 바로 적용: 크레딧이 들지 않고 카드 그림 결과도 바뀌지 않는 가벼운 설정 (client/docs/ux-standard.md 고르기 규칙)
Future<CardCharacter?> showElumiCharacterSheet(
  BuildContext context, {
  required CardCharacter current,
}) {
  return showElumSheet<CardCharacter>(
    context: context,
    barrierColor: context.colors.sheetScrim,
    builder: (_) => _ChoiceSheet<CardCharacter>(
      title: context.l10n.elumiInfoCharacterSheetTitle,
      current: current,
      bodyBuilder: (context, picked, onPicked) =>
          _CharacterChoices(picked: picked, onPicked: onPicked),
    ),
  );
}

/// 그림 방식 바꾸기 시트: 고르기 > 아래 요약(지금 > 바꿀 것, 비용, 남은 크레딧) > `이 방식으로 바꾸기` 로 닫히며 고른 방식을 돌려줌
/// 누르자마자 바꾸지 않음 (카드 그림 비용이 달라지는 고르기, #1541). 닫거나 지금 값이면 null
Future<ImageStyle?> showElumiImageStyleSheet(
  BuildContext context, {
  required ImageStyle current,
  required CardCharacter character,
}) {
  return showElumSheet<ImageStyle>(
    context: context,
    barrierColor: context.colors.sheetScrim,
    builder: (_) => _ImageStyleSheet(current: current, character: character),
  );
}

/// 그림 방식 시트 본문: 목록은 고르기만, 저장은 요약의 확인 버튼 (저장·실패 처리는 부르는 쪽)
class _ImageStyleSheet extends StatefulWidget {
  const _ImageStyleSheet({required this.current, required this.character});

  final ImageStyle current;
  final CardCharacter character;

  @override
  State<_ImageStyleSheet> createState() => _ImageStyleSheetState();
}

class _ImageStyleSheetState extends State<_ImageStyleSheet> {
  late ImageStyle _picked = widget.current;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return ElumSheetFrame(
      title: context.l10n.elumiInfoImageStyleSheetTitle,
      footer: ImageStyleChangeSummary(
        current: widget.current,
        selected: _picked,
        onConfirm: () => navigator.pop(_picked),
        onClose: navigator.pop,
      ),
      child: ImageStyleChoiceList(
        selected: _picked,
        current: widget.current,
        character: widget.character,
        onChosen: (style) => setState(() => _picked = style),
      ),
    );
  }
}

/// 하나 고르기 시트 (캐릭터): 제목 > 고르기 영역. 다른 값을 누르면 체크가 차는 걸 잠깐 보인 뒤 그 값으로 닫힘
/// 저장 버튼 없음 (비용 없는 가벼운 설정, 저장·실패 처리는 부르는 쪽, #1541)
class _ChoiceSheet<T> extends StatefulWidget {
  const _ChoiceSheet({
    required this.title,
    required this.current,
    required this.bodyBuilder,
  });

  final String title;
  final T current;
  final Widget Function(
    BuildContext context,
    T picked,
    ValueChanged<T> onPicked,
  )
  bodyBuilder;

  @override
  State<_ChoiceSheet<T>> createState() => _ChoiceSheetState<T>();
}

class _ChoiceSheetState<T> extends State<_ChoiceSheet<T>> {
  late T _picked = widget.current;

  /// 닫히는 중 (연타로 두 번 닫지 않게)
  bool _isClosing = false;

  /// 누름 > 체크 표시 > 잠깐 뒤 그 값으로 닫기 (지금 값이면 그대로 둠)
  Future<void> _pick(T next) async {
    if (_isClosing || next == widget.current) return;
    setState(() {
      _picked = next;
      _isClosing = true;
    });
    await Future<void>.delayed(AppMotion.fast);
    if (mounted) Navigator.of(context).pop(next);
  }

  @override
  Widget build(BuildContext context) {
    // 공통 시트 틀 (제목 700/20 x=24 · 키보드 · 넘치면 스크롤)
    return ElumSheetFrame(
      title: widget.title,
      child: widget.bodyBuilder(context, _picked, _pick),
    );
  }
}

/// 캐릭터 카드 2열 (온보딩 캐릭터 카드 재사용)
class _CharacterChoices extends StatelessWidget {
  const _CharacterChoices({required this.picked, required this.onPicked});

  final CardCharacter picked;
  final ValueChanged<CardCharacter> onPicked;

  @override
  Widget build(BuildContext context) {
    final group = SelectableGroup<CardCharacter>(
      items: CardCharacter.values,
      selected: {picked},
      // 늘 하나는 골라져 있어야 함
      allowDeselect: false,
      onChanged: (next) {
        if (next.isNotEmpty) onPicked(next.first);
      },
      itemBuilder: (context, character, isSelected) =>
          CharacterCard(character: character, isSelected: isSelected),
      semanticLabelOf: (character) => character.displayName,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final character in CardCharacter.values) ...[
          Expanded(child: group.buildItem(context, character)),
          if (character != CardCharacter.values.last)
            SizedBox(width: context.space.sm.w),
        ],
      ],
    );
  }
}
