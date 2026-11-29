import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/haptics/child_haptics.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import 'widgets/child_night_sky_backdrop.dart';
import '../../../core/widgets/elum_button.dart';
import '../../onboarding/application/onboarding_notifier.dart';
import '../../../shared/models/reward_character.dart';
import 'widgets/reward_banner.dart';
import 'widgets/reward_star.dart';
import '../../../core/router/pop_or_home.dart';
import '../../member/application/member_providers.dart';
import 'child_reward_extra.dart';
import '../../../core/l10n/content_locale.dart';

/// Figma `아이_보상_루미`(309:4055) / `_포포`(334:4320) / `_루루`(343:4434).
///
/// 세 화면은 배경·별이 같고 **캐릭터와 문구만 다르다.** 매번 무작위로 고른다.
///
/// 어두운 배경을 쓰는 유일한 화면이다. 별이 빛나 보이려면 주변이 어두워야 한다.
/// 그래서 `AppColors`를 쓰지 않고 이 화면 전용 색을 둔다.
///
/// **강한 인터랙션을 허용하는 자리다.** 토스 원칙상 화려한 모션은 브랜드 핵심
/// 순간에만 쓰는데, 아이가 할 일을 해낸 순간이 바로 그것이다 (docs/motion.md).
class RewardScreen extends ConsumerStatefulWidget {
  const RewardScreen({super.key, this.character, this.reward});

  /// 보여줄 캐릭터. 비우면 **무작위로 뽑는다**(실제 동작).
  ///
  /// 테스트에서만 고정한다 — 골든이 실행마다 달라지면 회귀를 못 잡는다.
  final RewardCharacter? character;

  /// 보호자가 정한 보상. 비면 그리지 않는다 — 건너뛸 수 있다.
  ///
  /// 별(⭐) 연출과 **함께** 보여준다. 별은 "해냈다"이고 보상은 "이제 받는다"라
  /// 서로를 대신하지 못한다.
  final ChildRewardExtra? reward;

  @override
  ConsumerState<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends ConsumerState<RewardScreen> {
  /// 화면이 다시 그려져도 캐릭터가 바뀌지 않게 한 번만 뽑는다.
  late final RewardCharacter _character =
      widget.character ?? RewardCharacter.pick();

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    // 문구에 아이 이름이 들어간다 (Figma 309:4055 · 343:4434).
    // 서버 닉네임이 우선이고, 없으면 온보딩에서 받은 이름을 쓴다.
    final localName = ref.watch(onboardingProvider).displayName;
    final childName = ref
        .watch(memberProvider)
        .maybeWhen(
          data: (member) => member?.nickname ?? localName,
          orElse: () => localName,
        );

    return Scaffold(
      // Figma linear-gradient(180deg, #0C0D1A → #242634)
      body: ChildNightSkyBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              // **`Spacer`가 아니다.** 남는 공간을 나누면 화면 높이에 따라 별이
              // 오르내려 시안과 어긋난다. 실제로 별이 44, 글자가 26 아래에
              // 있었다. 시안 좌표에서 뽑은 값을 그대로 둔다.
              SizedBox(height: _RewardLayout.topToStar),
              _RewardHero(character: _character),
              SizedBox(height: _RewardLayout.starToTitle),
              _FadeSlideIn(
                delay: AppMotion.normal,
                child: Text(
                  _character.title,
                  style: context.typo.cardHeadline.copyWith(
                    color: colors.surface,
                  ),
                ),
              ),
              SizedBox(height: _RewardLayout.titleToBody),
              // 좌우 여백 안에서 줄바꿈 (상한 전 저장된 긴 이름도 화면 끝에 붙지 않게 #1129)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: space.screenH),
                child: _FadeSlideIn(
                  delay: AppMotion.slow,
                  child: Text(
                    _character.messageFor(childName),
                    textAlign: TextAlign.center,
                    style: context.typo.cardDescription.copyWith(
                      color: colors.surface,
                    ),
                  ),
                ),
              ),
              // 보호자가 정한 보상 — 이제 받을 차례다.
              // 시안: 문구(y548) 아래 32 → 칩(y580, 333×48). 어두운 배경 위 반투명 칩.
              if (widget.reward != null) ...[
                SizedBox(height: 32.h),
                _FadeSlideIn(
                  delay: AppMotion.slow,
                  // 보상 글은 보호자가 일과 언어로 쓴 글
                  child: ContentLocale(
                    language: widget.reward!.language,
                    child: RewardBanner(
                      emoji: widget.reward!.emoji,
                      text: widget.reward!.text,
                      onDark: true,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  space.buttonMarginH,
                  0,
                  space.buttonMarginH,
                  _RewardLayout.buttonBottom,
                ),
                child: _FadeSlideIn(
                  delay: AppMotion.slow,
                  child: ElumButton(
                    label: _character.buttonLabel,
                    backgroundColor: colors.rewardButton,
                    labelColor: colors.textPrimary,
                    // 이룸이 진동 스위치를 따르는 진동만 울린다
                    hasTapHaptic: false,
                    onPressed: () {
                      playChildHaptic(context, ChildHapticKind.tap);
                      context.popOrHome();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 큰 별 + 별에 앉은 캐릭터 + 바닥 그림자.
///
/// Figma에서 큰 별(Group 46)은 (62,125) 269×269인데 코드의 별은 209라,
/// 캐릭터·그림자의 Figma 절대좌표를 별 박스 기준 상대좌표로 옮긴 뒤
/// 같은 비율로 줄여 별 하단 중앙에 정확히 겹치게 한다.
/// 시안(309:4055)에서 뽑은 세로 값.
///
/// 이 화면은 위아래를 `Spacer`로 나눠 두었는데, 그러면 남는 공간이 화면마다
/// 달라 **별과 글자가 함께 오르내린다.** 시안은 절대 좌표로 그려져 있으므로
/// 위를 고정하고 아래만 남는 자리를 쓰게 한다.
class _RewardLayout {
  /// 안전영역 아래부터 별 에셋 윗변까지. 시안(`1197:6942`)이 별 묶음을 29 올렸다.
  static double get topToStar => 52.4.h;

  /// 별 묶음 → `축하해요!` — 시안 454.
  static double get starToTitle => 49.h;

  /// 제목 → 문구 — 시안 500.
  static double get titleToBody => 16.h;

  /// 버튼 아래 — 시안 버튼이 675~741 이고 안전영역 안에서 90 이 남는다.
  static double get buttonBottom => 90.h;
}

class _RewardHero extends StatelessWidget {
  const _RewardHero({required this.character});

  final RewardCharacter character;

  /// Figma 큰 별 박스 한 변(269). 코드 별(209)과의 비례 환산 기준.
  static const _figmaStarSize = 269.0;
  static const _scale = RewardStar.mainSize / _figmaStarSize;

  /// Figma 절대좌표(393×852)에서의 별 박스 원점.
  static const _starOriginY = 125.0;

  /// 별 그림(PNG) 상자가 **화면에서 차지하는 자리** — 시안 프레임 좌표로 잰 값.
  ///
  /// PNG는 Figma 별 상자(269)와 안쪽 여백이 달라, 상자 크기로 뽑은 `_scale`이
  /// 별에는 맞아도 캐릭터·그림자에는 맞지 않는다. 실제로 포포가 117이어야 할
  /// 것이 100으로 줄고 아홉 오른쪽·여덟 아래에 놓여 있었다.
  /// 그래서 캐릭터와 그림자는 **시안 절대좌표에서 이 원점만 빼서** 놓는다.
  static double get _heroLeftInFrame => (393 - RewardStar.mainSize) / 2;
  static const _heroTopInFrame = 133.75;

  /// 바닥 그림자 (Figma `Ellipse 23` — x162, 65×16). 시안(`1197:6942`)에서 별과 캐릭터가
  /// 서로 가까워져 y 가 430 → 420 이다 (시안 PNG 실측).
  static const _shadowFrame = (x: 162.0, y: 420.0, w: 65.0, h: 16.0);

  /// 별만 위로 끌어올리는 양. Figma는 별 하단이 캐릭터 머리에 거의 닿아
  /// 겹쳐 보인다. 별만 이만큼 올려 간격을 확보한다 — 캐릭터는 그대로다.
  /// blur 후광까지 감안한 실측값이다.
  static const _starLift = 28.0;

  /// 캐릭터 실측 배치 (시안 PNG 실측 — 별에 가까워져 y 가 올라간 값).
  /// 포포는 레이아웃 박스(131.06, 321) 122.65×118의 중앙에 실측 117×104가 들어간다.
  ({double x, double y, double w, double h}) get _charFrame =>
      switch (character) {
        RewardCharacter.lumi => (x: 131.06, y: 316, w: 124.7, h: 114),
        RewardCharacter.popo => (x: 133.89, y: 324, w: 117, h: 104),
        RewardCharacter.ruru => (x: 131.06, y: 332.44, w: 122.7, h: 97.6),
      };

  @override
  Widget build(BuildContext context) {
    final char = _charFrame;
    // Figma 절대좌표 → 별 박스 상대좌표 → 코드 별 크기로 비례 환산.
    // 높이를 잡는 데만 쓴다 — 자리는 `_heroLeftInFrame`/`_heroTopInFrame`으로 잡는다.
    double sy(double v) => (v - _starOriginY) * _scale;

    // 그림자 하단이 별 박스보다 아래로 나온 만큼 높이를 늘린다.
    // 여기에 별을 위로 올린 만큼(_starLift)을 더해 위 공간을 확보한다 —
    // 별은 Stack 최상단(top:0)에 두고, 그림자·캐릭터를 _starLift만큼 내려
    // 화면상 제자리에 두면 결과적으로 별만 위로 올라간다.
    final height = (sy(_shadowFrame.y) + _shadowFrame.h * _scale + _starLift)
        .clamp(RewardStar.mainSize + _starLift, double.infinity);

    // 캐릭터가 별 위에 앉은 구도라 세로도 .w로 통일한다 —
    // .h를 섞으면 화면비가 다른 기기에서 캐릭터가 별에서 떨어진다
    return SizedBox(
      width: RewardStar.mainSize.w,
      height: height.w,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // z순서는 Figma 레이어 순서 그대로 — 그림자 → 별 → 캐릭터.
          // 그림자·캐릭터는 별을 올린 만큼(_starLift) 내려 화면상 제자리를 지킨다.
          Positioned(
            left: (_shadowFrame.x - _heroLeftInFrame).w,
            top: (_shadowFrame.y - _heroTopInFrame).w,
            child: _FadeSlideIn(
              delay: AppMotion.normal,
              child: ClipOval(
                child: SizedBox(
                  width: _shadowFrame.w.w,
                  height: _shadowFrame.h.w,
                  child: ColoredBox(color: context.colors.rewardGroundShadow),
                ),
              ),
            ),
          ),
          const Positioned(top: 0, left: 0, child: RewardStar()),
          Positioned(
            left: (char.x - _heroLeftInFrame).w,
            top: (char.y - _heroTopInFrame).w,
            child: _FadeSlideIn(
              delay: AppMotion.normal,
              child: SvgPicture.asset(
                AppAssets.rewardCharacter(character),
                // **비례 환산을 걸지 않는다.** 별 그림(PNG)은 Figma 별 상자와
                // 안쪽 여백이 달라 `_scale`이 별에는 맞아도 캐릭터에는 안 맞는다.
                // 걸어 두니 포포가 117이어야 할 것이 100으로 줄어 있었다.
                width: char.w.w,
                height: char.h.w,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 지연 후 나타나며 살짝 올라온다.
///
/// 별이 먼저 터지고 문구가 뒤따라야 시선이 자연스럽게 흐른다.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({required this.child, required this.delay});

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    // 접근성 — 동작 줄이기를 켰으면 즉시 보여준다
    if (AppMotion.isReducedMotionOf(context)) return child;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.slow,
      curve: Interval(
        // 전체 구간 중 delay만큼 지난 뒤부터 움직인다
        (delay.inMilliseconds / (AppMotion.slow.inMilliseconds * 2)).clamp(
          0.0,
          0.9,
        ),
        1,
        curve: AppMotion.entry,
      ),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 16),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
