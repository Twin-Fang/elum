import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 검토 화면을 열자마자 고칠 카드 id (한 번 쓰고 비움). 주간 리포트의 `카드 고치기`가 넣음
final cardReviewFocusStepIdProvider = NotifierProvider<CardReviewFocusStepIdNotifier, String?>(
  CardReviewFocusStepIdNotifier.new,
);

class CardReviewFocusStepIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void request(String? stepId) => state = stepId;

  /// 꺼내면서 비움 (다음에 검토 화면을 열 때 다시 열리지 않게)
  String? take() {
    final stepId = state;
    state = null;
    return stepId;
  }
}
