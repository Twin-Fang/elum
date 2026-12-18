import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/credit_repository.dart';
import '../domain/credit_summary.dart';

/// 설정 카드·직전 안내가 보는 요약. 화면을 떠나면 버린다 — 다음에 열 때 새로 받는다.
///
/// 생성이 끝나거나 실패하면 흐름이 invalidate 한다. 잔액이 바뀐 뒤 이전 숫자를 보여주면
/// 방금 쓴 크레딧이 안 줄어든 것처럼 보인다.
///
/// 저절로 다시 시도하지 않는다(`retry`). 실패는 화면이 `다시 하기`로 보여 주는데,
/// 뒤에서 몰래 재시도하면 실패 화면이 로딩으로 깜빡이고 요청이 쌓인다.
final creditSummaryProvider = FutureProvider.autoDispose<CreditSummary>(
  (ref) => ref.watch(creditRepositoryProvider).getMine(),
  retry: (_, _) => null,
);
