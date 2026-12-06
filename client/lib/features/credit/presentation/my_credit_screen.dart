import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_reveal.dart';
import '../../../core/widgets/elum_empty_state.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_state_body.dart';
import '../../../core/widgets/pro_badge.dart';
import '../../subscription/application/plan_status_providers.dart';
import '../../member/application/plan_access.dart';
import '../../subscription/application/credit_pack_catalog.dart';
import '../../subscription/application/credit_purchase_notifier.dart';
import '../application/credit_summary_provider.dart';
import '../domain/credit_purchase.dart';
import '../domain/credit_summary.dart';
import 'credit_purchase_actions.dart';
import 'widgets/my_credit_balance_card.dart';
import 'widgets/my_credit_menu_group.dart';
import 'widgets/my_credit_pack_section.dart';
import 'widgets/my_credit_recent_usage.dart';
import 'widgets/my_credit_subscribe_card.dart';

/// 내 크레딧: 위 카드 하나(잔액 · 막대 · 채워지는 때 · 종류 · 다시 그리기) > 꾸러미 > (Free) 구독 카드 > 최근 사용 3줄 > 보조 동작 묶음(사용 내역 · 쓰는 법 · 프로모션 코드 · 구매 복원)
/// 상태 4개: 불러오는 중 · 실패(다시 시도 + 코드) · 꺼짐(빈 상태 한 줄) · 정상 (꾸러미 실패와 무관하게 잔액은 보임)
class MyCreditScreen extends ConsumerWidget {
  const MyCreditScreen({super.key});

  static const _headerTopGap = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 받음 > 축하 창, 되돌릴 수 없는 실패 > 팝업 (한 번씩)
    ref.listen(creditPurchaseStateProvider, (previous, next) {
      if (next.phase == previous?.phase) return;
      if (next.phase == CreditPurchasePhase.granted || next.phase == CreditPurchasePhase.failed) {
        showCreditPurchaseOutcome(context, ref, next);
      }
    });
    final async = ref.watch(creditSummaryProvider);
    final isBusy = ref.watch(creditPurchaseStateProvider.select((state) => state.isBusy));
    return ElumScaffold(
      onBack: context.popOrHome,
      isBackEnabled: !isBusy,
      title: context.l10n.myCreditTitle,
      backTop: ElumScaffold.settingsBackTop,
      horizontalPadding: 16,
      child: Padding(
        padding: EdgeInsets.only(top: _headerTopGap.h),
        child: switch (async) {
          AsyncData(value: final summary) when !summary.enabled => ElumStateBody(
            child: ElumEmptyState(
              illustrationAsset: AppAssets.creditTicketStack,
              title: context.l10n.myCreditDisabledTitle,
            ),
          ),
          AsyncData(value: final summary) => _Body(summary: summary),
          AsyncError(:final error) => ElumStateBody(
            child: ElumErrorView.failure(
              error,
              fallback: context.l10n.creditCardLoadFailed,
              fallbackCode: 'E-CREDIT-MINE',
              onRetry: () => ref.invalidate(creditSummaryProvider),
            ),
          ),
          _ => const ElumStateBody.loading(),
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.summary});

  final CreditSummary summary;

  static const _sectionGap = 24.0;
  static const _bottomGap = 24.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final access = ref.watch(planAccessProvider);
    // 꾸러미 판매 꺼짐(빈 목록)이면 구역과 간격을 함께 뺌
    final hasPackSection = !(ref.watch(creditPackOffersProvider).value?.isEmpty ?? false);
    // 묶음이 위에서부터 차례로 떠오름 (동작 줄이기면 바로 보임)
    Widget stagger(int order, Widget child) => AppReveal(delay: AppMotion.sectionStagger * order, child: child);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 제목은 가운데 제목 줄, 요금제 배지만 오른쪽 위
          Align(
            alignment: Alignment.centerRight,
            // 홈 · 내 정보와 같은 요금제 칩 하나
            child: PlanTierChip(tier: planTierOf(ref.watch(planStatusProvider))),
          ),
          SizedBox(height: context.space.xs.h),
          stagger(0, MyCreditBalanceCard(summary: summary)),
          if (hasPackSection) ...[
            SizedBox(height: _sectionGap.h),
            stagger(1, const MyCreditPackSection()),
          ],
          if (access.shouldShowProTeaser) ...[
            SizedBox(height: _sectionGap.h),
            stagger(2, Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: context.space.xs.w, bottom: context.space.xs.h),
                  child: Text(context.l10n.myCreditSubscribeLabel, style: context.typo.settingsGroupLabel.copyWith(color: colors.settingsGroupLabel)),
                ),
                const MyCreditSubscribeCard(),
              ],
            )),
          ],
          // 간격은 구역 안에 있어 내역이 없으면 자리째 사라짐
          stagger(3, const MyCreditRecentUsage()),
          SizedBox(height: _sectionGap.h),
          stagger(4, MyCreditMenuGroup(summary: summary)),
          SizedBox(height: _bottomGap.h),
        ],
      ),
    );
  }
}
