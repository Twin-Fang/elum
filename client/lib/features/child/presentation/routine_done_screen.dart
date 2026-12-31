import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/child_touch_target.dart';
import '../../../core/haptics/child_haptics.dart';
import '../../../core/l10n/batchim.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import 'widgets/child_night_sky_backdrop.dart';
import 'widgets/reward_star.dart';
import '../../../core/widgets/app_reveal.dart';
import '../../../core/widgets/elum_centered_headline.dart';
import '../../../core/widgets/faded_scroll_view.dart';
import '../../../core/widgets/kept_text.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/router/routes.dart';
import '../application/elumi_display_name.dart';
import 'widgets/routine_done_lumi_motion.dart';
import 'widgets/routine_done_reward_reveal.dart';
import 'child_reward_extra.dart';
import '../../../core/l10n/content_locale.dart';

/// 이룸이가 일과를 **다 끝냈을 때** 한 번 뜨는 화면 (Figma `일과완료` 1274:9831).
///
/// 카드 하나를 끝낼 때마다 뜨는 별 화면([RewardScreen])과 다르다. 마지막 카드는 별 화면 없이
/// 큰 별을 합친 이 화면 하나만 뜨고, 닫으면 이룸이 홈으로 돌아간다 (#1871).
///
/// 보호자가 정한 보상은 여기서 선물 상자 칸([RoutineDoneRewardReveal])으로 보여 준다. **보상이 없으면 칸을 그리지 않는다** —
/// 제목과 버튼 자리는 시안 좌표에 고정이라 칸이 빠져도 나머지는 움직이지 않는다.
class RoutineDoneScreen extends ConsumerWidget {
  const RoutineDoneScreen({
    super.key,
    this.reward,
    this.isMotionEnabled = true,
  });

  /// 보호자가 정한 보상. 비면 보상 칸을 그리지 않는다.
  final ChildRewardExtra? reward;

  /// false 면 등장·대기 움직임을 모두 끄고 정지 모양만 그린다 (시험용. 시스템 동작 줄이기도 같게 처리).
  final bool isMotionEnabled;

  /// 시안 프레임에서 안전영역 윗변(상태바 아래)의 y. 시안 좌표에서 이 값을 빼서 놓는다.
  static const _safeTop = 59.0;

  /// 받은 큰 별의 윗변 (시안 좌표). 아래쪽이 루미와 겹침
  static const _earnedStarTop = 68.0;

  /// 시안 프레임 좌표(x, y) → 안전영역 안 좌표. 그림은 가로세로를 같이 줄이려 `.w`로 통일한다.
  static double _x(double v) => v.w;
  static double _y(double v) => (v - _safeTop).w;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;
    final colors = context.colors;
    final reward = this.reward;
    final isMotionOn =
        isMotionEnabled && !AppMotion.isReducedMotionOf(context);

    // 안내 문구의 호칭: 홈과 같은 이름, 비면 `이룸이`
    final displayName = ref.watch(elumiDisplayNameProvider).trim();
    final childName = displayName.isEmpty
        ? context.l10n.commonElumiName
        : displayName;

    return Scaffold(
      // Figma linear-gradient(180deg, #0C0D1A 7% → #574D2B 100%)
      body: ChildNightSkyBackdrop(
        sky: ChildNightSky.routineDone,
        child: SafeArea(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 이번에 받은 큰 별: 루미 뒤에 둠 (#1871)
              Positioned(
                left: _x((393 - RewardStar.mainSize) / 2),
                top: _y(_earnedStarTop),
                child: const ExcludeSemantics(child: RewardStar()),
              ),
              // 장식 — 별 다섯 개와 루미. 시안 절대좌표 그대로다.
              RoutineDoneLumiMotion(
                isMotionEnabled: isMotionEnabled,
                toDesignX: _x,
                toDesignY: _y,
              ),
              Column(
                children: [
                  // 큰 글자에서 글이 길어지면 위쪽만 스크롤 (버튼은 아래 고정, 가장자리가 흐려져 더 있음을 알림, 끝까지 내리면 버튼 위에서 끝남)
                  Expanded(
                    child: FadedScrollView(
                      shouldFadeTop: true,
                      shouldFadeBottom: true,
                      hasBottomPadding: true,
                      child: Column(
                        children: [
                  // **`Spacer`가 아니다.** 남는 자리를 나누면 화면 높이에 따라 글자가
                  // 오르내려 시안과 어긋난다 (보상 화면과 같은 이유).
                  SizedBox(height: _y(395)),
                  _FadeIn(
                    isMotionOn: isMotionOn,
                    delay: AppMotion.emphasis,
                    child: ElumCenteredHeadline(
                      title: context.l10n.routineDoneTitle,
                      titleStyle: context.typo.cardHeadline.copyWith(
                        color: colors.surface,
                      ),
                    ),
                  ),
                  // 제목(y395, 높이 30) → 안내(y441)
                  SizedBox(height: 16.h),
                  // 좌우 여백 안에서 줄바꿈 (긴 이름이 화면 끝에 붙지 않게 #1129)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: space.screenH),
                    child: _FadeIn(
                      isMotionOn: isMotionOn,
                      delay: AppMotion.emphasis + AppMotion.sceneStagger,
                      // 보상이 있으면 `○○을 위해 준비했어요`, 없으면 `○○이 정말 멋져요` (조사는 받침에 맞춤)
                      child: KeptText(
                        reward == null
                            ? context.l10n.routineDoneMessageNoReward(
                                childName,
                                batchimOf(childName),
                              )
                            : context.l10n.routineDoneMessage(
                                childName,
                                batchimOf(childName),
                              ),
                        textAlign: TextAlign.center,
                        style: context.typo.cardDescription.copyWith(
                          color: colors.surface,
                        ),
                      ),
                    ),
                  ),
                  if (reward != null) ...[
                    // 안내(y441, 높이 48) → 칩(y513)
                    SizedBox(height: 24.h),
                    _FadeIn(
                      isMotionOn: isMotionOn,
                      delay: AppMotion.emphasis + AppMotion.sceneStagger * 2,
                      // 보상 글은 보호자가 일과 언어로 쓴 글
                      child: ContentLocale(
                        language: reward.language,
                        child: RoutineDoneRewardReveal(
                        rewardText: reward.emoji.isEmpty
                            ? reward.text
                            : '${reward.emoji} ${reward.text}',
                        isMotionOn: isMotionOn,
                        // 칸이 다 나타난 뒤 선물 상자가 튀어 오름
                        delay: AppMotion.emphasis +
                            AppMotion.sceneStagger * 2 +
                            AppMotion.slow,
                        ),
                      ),
                    ),
                  ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      space.buttonMarginH,
                      0,
                      space.buttonMarginH,
                      // 버튼이 y675~741 이고 홈 인디케이터 21 을 빼면 90 이 남는다 (보상 화면과 같다).
                      90.h,
                    ),
                    child: _FadeIn(
                      isMotionOn: isMotionOn,
                      delay: AppMotion.emphasis + AppMotion.sceneStagger * 3,
                      child: ConstrainedBox(
                        // 낮은 화면에서도 아이가 누르는 높이를 지킴 (#1867)
                        constraints: const BoxConstraints(
                          minHeight: ChildTouchTarget.action,
                        ),
                        child: ElumButton(
                          label: context.l10n.routineDoneButton,
                          backgroundColor: colors.rewardButton,
                          labelColor: colors.textPrimary,
                          // 이룸이 진동 스위치를 따르는 진동만 울린다
                          hasTapHaptic: false,
                          // 일과를 다 끝냈으니 상세로 돌아갈 곳이 없다 — 홈으로 간다.
                          onPressed: () {
                            playChildHaptic(context, ChildHapticKind.tap);
                            context.go(Routes.child);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 지연 후 나타나며 살짝 올라온다 (공통 AppReveal, slow). 시험용 정지면 바로 보여 준다
class _FadeIn extends StatelessWidget {
  const _FadeIn({
    required this.child,
    required this.delay,
    required this.isMotionOn,
  });

  final Widget child;
  final Duration delay;
  final bool isMotionOn;

  @override
  Widget build(BuildContext context) {
    if (!isMotionOn) return child;
    return AppReveal(delay: delay, duration: AppMotion.slow, child: child);
  }
}
