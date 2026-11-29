import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/batchim.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/selectable_group.dart';
import '../application/onboarding_notifier.dart';
import '../domain/onboarding_step.dart';
import 'widgets/onboarding_step_dots.dart';
import '../../../shared/models/character.dart';
import '../../../core/widgets/character_card.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';

/// Figma `온보딩_캐릭터` — 카드 속 주인공이 될 친구를 고른다.
///
/// 여기서 고르는 건 카드 콘텐츠의 주인공
class CharacterScreen extends ConsumerWidget {
  const CharacterScreen({super.key});

  /// 카드 사이 간격. Figma 카드 x=16/201에 폭이 176이므로 201-(16+176)=9다.
  static const _cardGap = 9.0;

  /// 카드 좌우 여백. 이 화면만 x=16이다 (다른 온보딩 화면은 24).
  static const _cardMarginH = 16.0;

  /// 제목·설명은 다른 화면과 같은 x=24다. 본문 여백을 16으로 낮췄으므로
  /// 헤더에만 차액 8을 되돌려준다.
  static const _headerExtraInset = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    final selected = {
      if (profile.cardCharacter != null) profile.cardCharacter!,
    };

    // 2열 배치가 필요해 Column 기본 레이아웃 대신 buildItem으로 직접 배치한다
    final group = SelectableGroup<CardCharacter>(
      items: CardCharacter.values,
      selected: selected,
      // 반드시 하나는 골라야 하므로 해제를 막는다
      allowDeselect: false,
      onChanged: (next) {
        if (next.isNotEmpty) notifier.setCharacter(next.first);
      },
      itemBuilder: (context, character, isSelected) =>
          CharacterCard(character: character, isSelected: isSelected),
      // 카드 안은 그림뿐이라 이름을 준다 — 이름 글자는 카드 밖에 있다
      semanticLabelOf: (character) => character.displayName,
    );

    return ElumScaffold(
      onBack: context.popOrHome,
      headerCenter: const OnboardingStepDots(step: OnboardingStep.character),
      // Figma 카드가 x=16에서 시작한다 — 기본 24를 쓰면 카드가 8씩 좁아진다
      horizontalPadding: _cardMarginH,
      bottomButton: ElumButton(
        label: context.l10n.commonNext,
        onPressed: profile.canProceedFromCharacter
            ? () => context.push(Routes.onboardingImageStyle)
            : null,
      ),
      // 작은 기기에서 카드(202px)가 잘리지 않게 스크롤을 허용한다
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: _headerExtraInset.w),
              child: ElumHeader(
                shouldRevealOnEnter: true,
                title: context.l10n.onboardingCharacterTitle(
                  profile.displayName,
                  batchimOf(profile.displayName),
                ),
                description: context.l10n.onboardingCharacterDescription,
                hasBackButton: true,
              ),
            ),
            // Figma 설명 하단(227) → 카드(279)
            SizedBox(height: context.space.headerToContent),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final character in CardCharacter.values) ...[
                  Expanded(child: group.buildItem(context, character)),
                  // Figma 카드 x=16/201, 폭 176 → 사이 간격 9
                  if (character != CardCharacter.values.last)
                    SizedBox(width: _cardGap.w),
                ],
              ],
            ),
            // 카드 하단(481) → 이름(493)
            SizedBox(height: CharacterCard.nameGap.h),
            // 이름은 **카드 밖**에 있다 (Figma `732:5320` 루루 / `732:5319` 포포).
            // 각 이름이 카드 가운데에 오도록 같은 Row 구조를 그대로 겹친다.
            //
            // **고른 쪽 이름은 그 캐릭터의 선택색이 된다** — 포포 `#EB9B73`,
            // 루루 `#9CADF1` (Figma `204:1121` · `204:1134`). 둘 다 회색으로
            // 두면 무엇을 골랐는지 카드 테두리로만 알 수 있다.
            //
            // 화면 낭독기에서는 뺀다. 이름은 이미 위 카드가 읽는다 — 여기서 한 번
            // 더 읽으면 "루루, 버튼" 뒤에 "루루"가 또 들린다.
            ExcludeSemantics(
              child: Row(
                children: [
                  for (final character in CardCharacter.values) ...[
                    Expanded(
                      child: Text(
                        character.displayName,
                        textAlign: TextAlign.center,
                        style: context.typo.subtitle.copyWith(
                          color: selected.contains(character)
                              ? context.colors
                                    .characterSelected(character)
                                    .border
                              : context.colors.textSecondary,
                        ),
                      ),
                    ),
                    if (character != CardCharacter.values.last)
                      SizedBox(width: _cardGap.w),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
