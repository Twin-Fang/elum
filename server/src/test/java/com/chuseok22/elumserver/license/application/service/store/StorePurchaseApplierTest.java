package com.chuseok22.elumserver.license.application.service.store;

import static com.chuseok22.elumserver.license.application.service.store.StoreSubscriptionTestStore.NOW;
import static org.assertj.core.api.Assertions.assertThat;

import com.chuseok22.elumserver.license.application.service.store.StorePurchaseApplier.StoreApplyOutcome;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.license.core.StoreEnvironment;
import com.chuseok22.elumserver.license.core.StorePurchaseEventResult;
import com.chuseok22.elumserver.license.core.StorePurchaseState;
import com.chuseok22.elumserver.license.core.StorePurchaseTrigger;
import com.chuseok22.elumserver.license.core.SubscriptionHistoryAction;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.license.infrastructure.entity.Subscription;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import java.time.LocalDateTime;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * 스토어 반영: 같은 거래 두 번(멱등), 다른 회원 구매 재사용 거부, 탈퇴 주인 구매 복원, 오래된 영수증, 알림만으로 연결, 환불
 */
class StorePurchaseApplierTest {

  private static final String MEMBER_A = "aaaaaaaa-0000-4000-8000-000000000001";
  private static final String MEMBER_B = "bbbbbbbb-0000-4000-8000-000000000002";
  private static final String ORIGINAL_TRANSACTION_ID = "1000000000000001";
  private static final String VERIFY = StorePurchaseApplier.VERIFY_EVENT_TYPE;

  private StoreSubscriptionTestStore store;

  @BeforeEach
  void setUp() {
    store = new StoreSubscriptionTestStore();
    store.addMember(MEMBER_A, MemberStatus.ACTIVE);
    store.addMember(MEMBER_B, MemberStatus.ACTIVE);
  }

  @Test
  @DisplayName("같은 거래를 두 번 보내도 Pro 기간·이력·거래 이력이 한 번만 바뀐다")
  void sameTransactionTwice_changesNothingSecondTime() {
    StoreSubscriptionSnapshot snapshot = activeSnapshot(null, NOW.plusDays(30), NOW.minusMinutes(1));

    StoreApplyOutcome first = verify(snapshot, MEMBER_A);
    StoreApplyOutcome second = verify(snapshot, MEMBER_A);

    assertThat(first.result()).isEqualTo(StorePurchaseEventResult.APPLIED);
    assertThat(second.result()).isEqualTo(StorePurchaseEventResult.UNCHANGED);
    assertThat(second.isChanged()).isFalse();
    Subscription subscription = store.subscriptionsByMemberId.get(MEMBER_A);
    assertThat(subscription.effectivePlan(NOW)).isEqualTo(PlanType.PRO);
    assertThat(subscription.getSource()).isEqualTo(SubscriptionSource.APPLE_IAP);
    assertThat(subscription.getExpiresAt()).isEqualTo(NOW.plusDays(30));
    assertThat(store.histories).hasSize(1);
    assertThat(store.events).hasSize(1);
  }

  @Test
  @DisplayName("다른 활성 회원에 묶인 구독을 다른 계정이 복원하면 거부하고 아무것도 넘기지 않는다")
  void purchaseBoundToOtherMember_isRejected() {
    verify(activeSnapshot(null, NOW.plusDays(30), NOW.minusMinutes(2)), MEMBER_A);

    StoreApplyOutcome outcome = verify(activeSnapshot(null, NOW.plusDays(30), NOW.minusMinutes(1)), MEMBER_B);

    assertThat(outcome.isRejected()).isTrue();
    assertThat(store.purchase(SubscriptionSource.APPLE_IAP, ORIGINAL_TRANSACTION_ID).getMemberId()).isEqualTo(MEMBER_A);
    assertThat(store.subscriptionsByMemberId).doesNotContainKey(MEMBER_B);
    assertThat(store.events).last().satisfies(event -> {
      assertThat(event.getResult()).isEqualTo(StorePurchaseEventResult.REJECTED);
      assertThat(event.getReason()).isEqualTo("OWNED_BY_OTHER_MEMBER");
    });
  }

  @Test
  @DisplayName("환불 뒤 늦게 온 환불 전 영수증은 상태를 덮지 않아 Pro 가 다시 켜지지 않는다")
  void staleReceiptAfterRefund_doesNotRegrant() {
    verify(activeSnapshot(null, NOW.plusDays(30), NOW.minusHours(2)), MEMBER_A);
    StoreSubscriptionSnapshot refunded = activeSnapshot(null, NOW.plusDays(30), NOW.minusHours(1)).withRevoked(NOW.minusHours(1));
    store.applier.apply(refunded, null, StorePurchaseTrigger.STORE_NOTIFICATION, "REFUND", "n-refund");

    StoreApplyOutcome replay = verify(activeSnapshot(null, NOW.plusDays(30), NOW.minusHours(2)), MEMBER_A);

    assertThat(replay.result()).isEqualTo(StorePurchaseEventResult.STALE);
    assertThat(store.purchase(SubscriptionSource.APPLE_IAP, ORIGINAL_TRANSACTION_ID).getState()).isEqualTo(StorePurchaseState.REVOKED);
    assertThat(store.subscriptionsByMemberId.get(MEMBER_A).effectivePlan(NOW)).isEqualTo(PlanType.FREE);
    assertThat(store.histories).extracting(history -> history.getAction())
      .containsExactly(SubscriptionHistoryAction.STORE_SYNC, SubscriptionHistoryAction.STORE_END);
  }

  private StoreApplyOutcome verify(StoreSubscriptionSnapshot snapshot, String memberId) {
    return store.applier.apply(snapshot, memberId, StorePurchaseTrigger.CLIENT_VERIFY, VERIFY, null);
  }

  private static StoreSubscriptionSnapshot activeSnapshot(String appAccountId, LocalDateTime expiresAt, LocalDateTime signedAt) {
    return new StoreSubscriptionSnapshot(SubscriptionSource.APPLE_IAP, ORIGINAL_TRANSACTION_ID, null, "elum_pro_monthly",
      StoreEnvironment.PRODUCTION, "2000000000000001", appAccountId, expiresAt, null, true,
      StorePurchaseState.ACTIVE, null, signedAt, false);
  }
}
