import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/credit_repository.dart';
import 'credit_summary_provider.dart';
import '../domain/credit_history.dart';

/// 내 크레딧에 바로 보이는 최근 내역 줄 수
const recentCreditHistoryEntryCount = 3;

/// 내 크레딧 최근 내역: 첫 쪽에서 [recentCreditHistoryEntryCount] 줄만 조회
///
/// 요약을 새로 받을 때(구매·광고 보상·생성 뒤) 함께 다시 받음. 실패는 던짐 (화면이 구역을 숨기고, 전체 내역 줄이 제 실패 화면을 가짐)
final recentCreditHistoryProvider = FutureProvider.autoDispose<List<CreditHistoryEntry>>((ref) async {
  await ref.watch(creditSummaryProvider.future);
  final page = await ref
      .watch(creditRepositoryProvider)
      .getHistory(page: 0, size: recentCreditHistoryEntryCount);
  return page.entries.take(recentCreditHistoryEntryCount).toList();
}, retry: (_, _) => null);
