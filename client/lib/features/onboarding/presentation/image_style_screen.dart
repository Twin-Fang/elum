import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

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
import '../../../shared/models/image_style.dart';
import '../../../core/widgets/image_style_credit_bar.dart';
import '../../../core/widgets/image_style_option_card.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';
import '../../credit/application/credit_costs.dart';
import '../../member/application/image_style_choice.dart';
import '../../member/application/plan_access.dart';

/// 온보딩의 `그림 방식` 단계 — 캐릭터 다음, 비밀암호 앞.
///
/// Figma `그림방식` 1274:9883 · 1274:10129. 제목·설명은 다른 온보딩과 같은 x=24 이고
/// 카드 넷은 높이 72, 사이 8 (시안 94·16 에서 줄임 — 네 방식과 다음 버튼이 한 화면에, #1286).
///
/// 원칙 ④ — 되돌릴 수 있다고 먼저 말한다(`나중에 설정에서 바꿀 수 있어요`).
/// 이모지 그림이 처음부터 골라져 있어 `다음`만 누르면 되므로 건너뛰기는 두지 않는다.
/// 목록 위 크레딧 띠가 고른 방식이 쓰는 크레딧을 보인다(설정 화면과 같다).
///
/// 선택은 여기서 저장하지 않는다. 온보딩이 끝날 때 [OnboardingNotifier.complete]가
/// 호칭·목표·캐릭터와 함께 한꺼번에 남긴다 — 뒤로가기로 돌아와도 고른 값이 살아 있다.
///
/// **서비스 원칙 1(진단명·장애 유형 수집 금지)과 무관하다.** 이룸이가 어떤 사람인지가
/// 아니라 카드 그림을 어떤 방식으로 만들지를 묻는다.
class ImageStyleScreen extends ConsumerWidget {
  const ImageStyleScreen({super.key});

  /// 카드 사이 8 (#1286: 크레딧 띠 + 네 방식 + 다음 버튼이 한 화면에 들어오게 시안 16 에서 줄임)
  static const _cardGap = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    final space = context.space;

    final character = profile.cardCharacter ?? CardCharacter.cat;
    final planAccess = ref.watch(planAccessProvider);
    final creditCosts = ref.watch(routineCreateCreditCostsProvider);

    // 잠긴 방식이 골라져 있으면(저장값이 Pro 방식인 Free) Free 기본값으로 되돌림 (#1286)
    final isPickedLocked = isImageStyleLocked(profile.imageStyle, planAccess);
    if (isPickedLocked) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => notifier.setImageStyle(ImageStyle.onboardingDefault),
      );
    }
    final pickedStyle = isPickedLocked ? ImageStyle.onboardingDefault : profile.imageStyle;

    final group = SelectableGroup<ImageStyle>(
      items: ImageStyle.values,
      selected: {pickedStyle},
      // 늘 하나가 골라져 있어야 한다 — 해제를 막는다
      allowDeselect: false,
      gap: _cardGap.h,
      asRadio: true,
      // Pro 방식은 권한이 없으면 요금제 화면 > 사면 그 방식 (#1149)
      onChanged: (next) async {
        if (next.isEmpty) return;
        final chosen = await chooseImageStyle(context, ref, next.first);
        if (chosen != null) notifier.setImageStyle(chosen);
      },
      itemBuilder: (context, style, isSelected) => ImageStyleOptionCard(
        style: style,
        isSelected: isSelected,
        character: character,
        isLocked: isImageStyleLocked(style, planAccess),
      ),
      semanticLabelOf: ImageStyleOptionCard.semanticLabel,
    );

    return ElumScaffold(
      onBack: context.popOrHome,
      headerCenter: const OnboardingStepDots(step: OnboardingStep.imageStyle),
      // 하나가 늘 골라져 있어 다음은 늘 열려 있다
      bottomButton: ElumButton(
        label: context.l10n.commonNext,
        onPressed: () => context.push(Routes.onboardingPin),
      ),
      // 글자를 키우면 제목 두 줄과 카드 넷이 한 화면을 넘는다 — 스크롤로 끝까지 본다
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElumHeader(
              shouldRevealOnEnter: true,
              title: context.l10n.onboardingImageStyleTitle,
              description: context.l10n.onboardingImageStyleDescription,
              hasBackButton: true,
            ),
            SizedBox(height: space.headerToContent),
            ImageStyleCreditBar(
              style: pickedStyle,
              costs: creditCosts,
            ),
            // 크레딧이 처음 나오는 자리: 얼마나 받고 어디에 쓰는지 한 줄 (크레딧이 꺼지면 띠와 함께 숨김)
            if (creditCosts != null) ...[
              SizedBox(height: space.xs.h),
              Text(
                ref.watch(creditPeriodUnitProvider).creditIntro(context.l10n, ref.watch(creditGrantPerPeriodProvider)),
                style: context.typo.creditCaption.copyWith(color: context.colors.textSecondary),
              ),
            ],
            SizedBox(height: _cardGap.h),
            group,
            SizedBox(height: space.md.h),
          ],
        ),
      ),
    );
  }
}
