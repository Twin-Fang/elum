import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pop_in.dart';
import '../../../../core/theme/app_spacing.dart';

/// 보상 줄이기 흐름 칸 (시트 바탕 위 흰 판): 머리 한 줄 > 3칸 `보상 > 칭찬 > 스스로` (그림 + 이름 + 언제), 왼쪽부터 차례로 톡 (#1550)
/// 목표가 보상 없이 스스로 하는 것임을 그림 순서로 보여 줌 (ABA 보상 줄이기)
class RewardFadingJourney extends StatelessWidget {
  const RewardFadingJourney({super.key});

  /// 칸 모서리 · 안쪽 여백
  static const _radius = AppSpacing.standardInnerRadius;
  static const _padding = 12.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final space = context.space;
    final title = l10n.rewardWhyJourneyTitle;
    final stops = [
      _JourneyStop(asset: AppAssets.rewardGift, name: l10n.rewardWhyJourneyReward, when: l10n.rewardWhyJourneyRewardWhen),
      _JourneyStop(asset: AppAssets.rewardWhyPraise, name: l10n.rewardWhyJourneyPraise, when: l10n.rewardWhyJourneyPraiseWhen),
      _JourneyStop(asset: AppAssets.routineDoneLumi, name: l10n.rewardWhyJourneySelf, when: l10n.rewardWhyJourneySelfWhen),
    ];
    return Container(
      padding: EdgeInsets.all(_padding.w),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(_radius.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            keepWords(title, locale: context.appLocale),
            semanticsLabel: title,
            textAlign: TextAlign.center,
            style: context.typo.creditTitle.copyWith(color: colors.textPrimary),
          ),
          SizedBox(height: space.sm.h),
          // 칸 3개 사이 화살표 (칸은 같은 폭, 화살표는 그림 높이 가운데)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, stop) in stops.indexed) ...[
                if (index > 0) const _JourneyArrow(),
                Expanded(
                  child: AppPopIn(delay: AppMotion.sceneStagger * (index + 1), child: stop),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// 흐름 한 칸: 그림 > 이름(굵은 글) > 언제(보통 굵기)
class _JourneyStop extends StatelessWidget {
  const _JourneyStop({required this.asset, required this.name, required this.when});

  final String asset;
  final String name;
  final String when;

  /// 그림 높이 (세 칸 같음)
  static const pictureExtent = 56.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Column(
        children: [
          Image.asset(asset, height: pictureExtent.w, fit: BoxFit.contain, excludeFromSemantics: true),
          SizedBox(height: context.space.xs.h),
          Text(
            name,
            textAlign: TextAlign.center,
            style: context.typo.creditTitle.copyWith(color: colors.textPrimary),
          ),
          Text(
            keepWords(when, locale: context.appLocale),
            semanticsLabel: when,
            textAlign: TextAlign.center,
            style: context.typo.creditBody.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

/// 칸 사이 민트 화살표 (뒤로 아이콘을 좌우로 뒤집어 씀, 그림 높이 가운데)
class _JourneyArrow extends StatelessWidget {
  const _JourneyArrow();

  static const _iconSize = 16.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: ((_JourneyStop.pictureExtent - _iconSize) / 2).w),
    child: ExcludeSemantics(
      child: Transform.flip(
        flipX: true,
        child: SvgPicture.asset(
          AppAssets.iconBack,
          width: _iconSize.w,
          height: _iconSize.w,
          colorFilter: ColorFilter.mode(context.colors.checkDone, BlendMode.srcIn),
        ),
      ),
    ),
  );
}
