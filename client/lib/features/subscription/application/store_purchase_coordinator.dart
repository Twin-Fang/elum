import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/logger/app_logger.dart';
import '../../member/application/member_providers.dart';
import '../data/store_billing_client.dart';
import '../domain/plan_catalog.dart';
import '../domain/plan_error_code.dart';
import '../domain/plan_purchase_state.dart';
import '../domain/store_purchase_update.dart';
import '../domain/store_verification.dart';
import 'credit_purchase_coordinator.dart';
import 'plan_purchase_notifier.dart';
import 'plan_store_catalog.dart';
import 'store_purchase_verifier.dart';

/// 구매 복원 결과 4개: 되찾음, 아직 확인 중, 되찾을 것 없음, 실패
enum PlanRestoreResult { restored, stillChecking, nothingToRestore, failed }

/// 구매 복원 결과 + 실패 원인
class PlanRestoreOutcome {
  const PlanRestoreOutcome(this.result, {this.failure});

  final PlanRestoreResult result;
  final Object? failure;
}

/// 이 상품 id 가 구독인가 (아니면 크레딧 꾸러미 소모성 상품으로 봄)
bool isSubscriptionProduct(String productId) =>
    productId == AppConfig.iapProductMonthly || productId == AppConfig.iapProductYearly;

/// 스토어 구매 > 서버 확인 > 거래 마무리를 맡는 한 곳 (결제·복원·앱 시작 때 남은 거래)
///
/// 돈 규칙 4개
/// - Pro 는 서버만 켬. 앱은 서버 200 결과를 화면에 옮길 뿐
/// - Apple finish 는 서버가 처리 끝냄(ACTIVE·INACTIVE) 뒤에만. PENDING·실패면 남겨 둠 > 스토어가 다음 실행에 다시 보냄
/// - Google acknowledge 는 서버가 함. 앱은 ACTIVE 를 받은 뒤 남은 경우만 한 번 더 (서버 재시도 전 3일 자동 환불 방지)
/// - 같은 증빙은 동시에 한 번만 확인 (스토어가 같은 거래를 겹쳐 보내도 요청 1번)
///
/// 구매 한 건 서버 확인·거래 마무리는 [StorePurchaseVerifier]
class StorePurchaseCoordinator {
  StorePurchaseCoordinator(this._ref) : _verifier = StorePurchaseVerifier(_ref);

  final Ref _ref;
  final StorePurchaseVerifier _verifier;

  StreamSubscription<List<StorePurchaseUpdate>>? _purchaseSubscription;

  /// 복원 요청 뒤 스토어가 복원 소식을 다 보낼 때까지 기다리는 시간
  static const _restoreSettleDelay = Duration(seconds: 2);

  /// StoreKit 2: 같은 상품에 끝나지 않은 거래가 있어 새 결제를 막음 (in_app_purchase_storekit)
  static const _duplicateTransactionCode = 'storekit_duplicate_product_object';

  StoreBillingClient get _store => _ref.read(storeBillingClientProvider);
  PlanPurchaseNotifier get _flow => _ref.read(planPurchaseStateProvider.notifier);

  /// 구매 소식 듣기 시작(1번) + Android 미확인 구매 다시 확인(부를 때마다: 앱 시작 · 로그인 뒤 · 요금제 화면 열 때)
  ///
  /// 보호자 기기 + 스토어 연동일 때만 (서버 판매 스위치와 무관 — 기존 구독 갱신·미확인 결제 처리 유지). 이룸이 기기는 스토어를 건드리지 않음
  Future<void> start() async {
    if (!_ref.read(isPlanStoreConnectedProvider)) return;
    _purchaseSubscription ??= _store.purchaseUpdates.listen(
      (updates) => unawaited(_onPurchaseUpdates(updates)),
      onError: (Object error, StackTrace stack) =>
          AppLogger.error('[plan purchase] stream failed', error, stack),
    );
    await _recheckUnsettledPurchases();
  }

  /// 결제: 흐름 시작 > 회원 id 확인 > 결제창 (결과는 구매 소식으로). PIN 확인은 부르는 쪽이 끝냄
  Future<void> buy(PlanOffer offer) async {
    if (!_flow.apply(const PlanPurchaseEvent.purchaseRequested())) return;
    await start();
    await _verifier.waitForVerifications();
    // 남은 구매 재확인으로 Pro 가 켜졌거나 확인 중이면 결제창을 열지 않음 (월간 + 연간 이중 결제 방지)
    if (_ref.read(planPurchaseStateProvider).phase != PlanPurchasePhase.purchasing) return;
    final memberId = await _readMemberId();
    if (!isPurchaseAccountToken(memberId)) {
      AppLogger.info('[plan purchase] rejected : member id is not a uuid');
      _flow.apply(
        const PlanPurchaseEvent.storeFailed(null, failureCode: PlanErrorCode.account),
      );
      return;
    }
    try {
      final isLaunched = await _store.buy(
        productId: offer.productId,
        accountToken: memberId!,
      );
      if (!isLaunched) {
        _flow.apply(const PlanPurchaseEvent.storeFailed(null));
      }
    } on PlatformException catch (error, stack) {
      if (error.code == _duplicateTransactionCode) {
        // 이전 결제가 확인을 기다림 > 다시 결제시키지 않고 그 거래를 다시 확인
        AppLogger.info('[plan purchase] unfinished transaction exists : recheck');
        await retryVerification();
        return;
      }
      AppLogger.error('[plan purchase] buy failed', error, stack, {'code': error.code});
      _flow.apply(PlanPurchaseEvent.storeFailed(error));
    } catch (error, stack) {
      AppLogger.error('[plan purchase] buy failed', error, stack);
      _flow.apply(PlanPurchaseEvent.storeFailed(error));
    }
  }

  /// `다시 확인`: 남은 구매를 다시 보냄. 기억한 구매가 없으면(앱을 다시 켬 등) 스토어 복원으로 찾아 확인
  Future<void> retryVerification() async {
    final unsettled = _verifier.lastUnsettledPurchase;
    if (unsettled != null) {
      await _verifier.verify(unsettled);
      return;
    }
    _flow.apply(const PlanPurchaseEvent.verificationStarted());
    final outcome = await restore();
    switch (outcome.result) {
      case PlanRestoreResult.restored:
        _flow.apply(const PlanPurchaseEvent.verificationFinished(StoreVerification.active));
      case PlanRestoreResult.stillChecking:
      case PlanRestoreResult.nothingToRestore:
        _flow.apply(const PlanPurchaseEvent.verificationFinished(StoreVerification.pending));
      case PlanRestoreResult.failed:
        _flow.apply(
          PlanPurchaseEvent.verificationFailed(
            outcome.failure,
            isRetryable: StorePurchaseVerifier.isRetryable(outcome.failure),
          ),
        );
    }
  }

  /// 구매 복원: 스토어 복원 > 복원 소식 서버 확인 대기 > 스토어 구독이 있을 때만 성공 (체험·선물 Pro 는 되찾은 것 아님)
  Future<PlanRestoreOutcome> restore() async {
    await start();
    _verifier.beginRestore();
    try {
      await _store.restore();
      await Future<void>.delayed(_restoreSettleDelay);
      await _verifier.waitForVerifications();
      final failure = _verifier.restoreFailure;
      _ref.invalidate(memberProvider);
      final member = await _ref.read(memberProvider.future);
      // 이번에 확인됐거나, 서버가 이미 아는 스토어 구독 (스토어 소식이 늦어도 구독자는 성공)
      final hasStoreSubscription =
          member?.entitlements.isPro == true && member?.subscription?.isStorePurchase == true;
      if (_verifier.hasRestoredActive || hasStoreSubscription) {
        return const PlanRestoreOutcome(PlanRestoreResult.restored);
      }
      if (failure != null) {
        return PlanRestoreOutcome(PlanRestoreResult.failed, failure: failure);
      }
      if (_verifier.isRestoreStillChecking) {
        return const PlanRestoreOutcome(PlanRestoreResult.stillChecking);
      }
      return const PlanRestoreOutcome(PlanRestoreResult.nothingToRestore);
    } catch (error, stack) {
      AppLogger.error('[plan restore] failed', error, stack);
      return PlanRestoreOutcome(PlanRestoreResult.failed, failure: error);
    } finally {
      _verifier.endRestore();
    }
  }

  /// 구매 소식 처리 (순서대로 한 건씩)
  Future<void> _onPurchaseUpdates(List<StorePurchaseUpdate> updates) async {
    for (final update in updates) {
      AppLogger.info(
        '[plan purchase] store update : ${update.platform.name} ${update.status.name}',
      );
      // Android 는 결제창 닫기·거절을 상품 id 없는 소식으로 보냄 > 어느 결제인지 몰라 두 흐름에 모두 알림 (#1808)
      if (update.productId.isEmpty) {
        await _onResultWithoutProduct(update);
        continue;
      }
      // 크레딧 꾸러미는 구독과 같은 구매 소식을 나눠 받음 > 상품 id 로 갈라 크레딧 쪽에 넘김
      if (!isSubscriptionProduct(update.productId)) {
        await _ref.read(creditPurchaseCoordinatorProvider).onStoreUpdate(update);
        continue;
      }
      switch (update.status) {
        case StorePurchaseStatus.pending:
          _flow.apply(const PlanPurchaseEvent.storePending());
        case StorePurchaseStatus.canceled:
          _flow.apply(const PlanPurchaseEvent.storeCanceled());
        case StorePurchaseStatus.error:
          _flow.apply(PlanPurchaseEvent.storeFailed(update.errorCode));
        case StorePurchaseStatus.purchased:
        case StorePurchaseStatus.restored:
          await _verifier.verify(update);
      }
    }
  }

  /// 상품 id 없는 결과: 진행 중인 흐름만 끝냄 (흐름이 없으면 두 쪽 다 무시)
  /// 취소 말고는 결제가 됐을 수 있음 > 스토어에 남은 구매를 다시 확인 (돈 낸 사람을 실패로 두지 않게)
  Future<void> _onResultWithoutProduct(StorePurchaseUpdate update) async {
    switch (update.status) {
      case StorePurchaseStatus.canceled:
        _flow.apply(const PlanPurchaseEvent.storeCanceled());
        await _ref.read(creditPurchaseCoordinatorProvider).onStoreUpdate(update);
      case StorePurchaseStatus.error:
      case StorePurchaseStatus.pending:
      case StorePurchaseStatus.purchased:
      case StorePurchaseStatus.restored:
        final isStoreError = update.status == StorePurchaseStatus.error;
        final credit = _ref.read(creditPurchaseCoordinatorProvider)..beginResultRecheck();
        final hasQueriedStore = await _recheckUnsettledPurchases();
        // 되찾은 구매가 있으면 흐름이 확인 단계로 넘어가 아래 결과는 무시됨. 스토어에 못 물어봤으면 확인 중
        if (isStoreError) {
          _flow.apply(hasQueriedStore
              ? PlanPurchaseEvent.storeFailed(update.errorCode)
              : const PlanPurchaseEvent.verificationFailed(null, isRetryable: true));
        }
        credit.finishAfterRecheck(
          hasQueriedStore: hasQueriedStore,
          storeError: update.errorCode,
          isStoreError: isStoreError,
        );
    }
  }

  /// Android: acknowledge 안 된 지난 구매를 조용히 다시 확인 (서버 확인이 끊긴 결제)
  /// 반환: 스토어에 남은 구매를 물어봤는지
  Future<bool> _recheckUnsettledPurchases() async {
    if (!_verifier.canCallServer) return false;
    try {
      final purchases = await _store.unsettledPastPurchases();
      for (final purchase in purchases) {
        if (!isSubscriptionProduct(purchase.productId)) {
          await _ref.read(creditPurchaseCoordinatorProvider).recheckSilently(purchase);
        } else if (purchase.status == StorePurchaseStatus.purchased) {
          await _verifier.verify(purchase, isAutomaticRecheck: true);
        }
      }
      return true;
    } catch (error, stack) {
      AppLogger.error('[plan purchase] past purchases failed', error, stack);
      return false;
    }
  }

  /// 로그인 뒤: 앞 계정의 `다시 확인` 대상을 버리고 남은 결제를 이 계정으로 확인
  Future<void> recheckAfterSignIn() async {
    _verifier.forgetUnsettled();
    _ref.read(creditPurchaseCoordinatorProvider).forgetUnsettled();
    await start();
  }

  Future<String?> _readMemberId() async {
    final cached = _ref.read(memberProvider).value?.id;
    if (cached != null) return cached;
    try {
      return (await _ref.read(memberProvider.future))?.id;
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    unawaited(_purchaseSubscription?.cancel());
    _purchaseSubscription = null;
  }
}

final storePurchaseCoordinatorProvider = Provider<StorePurchaseCoordinator>((ref) {
  final coordinator = StorePurchaseCoordinator(ref);
  ref.onDispose(coordinator.dispose);
  return coordinator;
});
