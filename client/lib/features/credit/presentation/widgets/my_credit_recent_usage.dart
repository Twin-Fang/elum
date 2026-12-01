import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../application/recent_credit_history_provider.dart';
import '../../domain/credit_history.dart';
import 'credit_history_day_card.dart';

/// 내 크레딧 최근 사용: `최근 사용` 라벨 > 날짜별 흰 카드 (최대 3줄, 사용 내역 화면과 같은 줄)
///
/// 불러오는 중, 실패, 0건이면 간격까지 통째로 숨김 (아래 `크레딧 사용 내역` 줄이 전체 보기와 실패 안내를 맡음)
class MyCreditRecentUsage extends ConsumerWidget {
  const MyCreditRecentUsage({super.key});

  /// 앞 구역과의 간격 · 라벨 > 카드 · 날짜 묶음 사이
  static const _sectionGap = 24.0;
  static const _labelToCards = 12.0;
  static const _dayGap = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(recentCreditHistoryProvider).value ?? const <CreditHistoryEntry>[];
    // 나타날 때 아래 줄이 튀지 않게 높이 변화를 부드럽게 (동작 줄이기면 바로)
    return AnimatedSize(
      duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.fast,
      curve: AppMotion.standard,
      alignment: Alignment.topCenter,
      child: entries.isEmpty ? const SizedBox.shrink() : _section(context, entries),
    );
  }

  Widget _section(BuildContext context, List<CreditHistoryEntry> entries) {
    final colors = context.colors;
    final days = groupCreditHistoryByDay(entries);
    return Padding(
      padding: EdgeInsets.only(top: _sectionGap.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(left: context.space.xs.w),
            child: Text(
              context.l10n.myCreditRecentLabel,
              style: context.typo.settingsGroupLabel.copyWith(color: colors.settingsGroupLabel),
            ),
          ),
          SizedBox(height: _labelToCards.h),
          for (final (index, day) in days.indexed) ...[
            if (index > 0) SizedBox(height: _dayGap.h),
            CreditHistoryDayCard(day: day),
          ],
        ],
      ),
    );
  }
}
