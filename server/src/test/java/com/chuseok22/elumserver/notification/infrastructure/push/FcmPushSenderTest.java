package com.chuseok22.elumserver.notification.infrastructure.push;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;

import java.util.HashMap;
import java.util.Map;
import com.google.firebase.messaging.MessagingErrorCode;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class FcmPushSenderTest {

  @Test
  @DisplayName("다른 Firebase 프로젝트 토큰(SENDER_ID_MISMATCH)도 무효로 본다: 아니면 같은 토큰으로 매번 실패를 되풀이한다")
  void senderMismatch_isInvalidToken_butTransientErrorsAreNot() {
    assertThat(FcmPushSender.isInvalidTokenError(MessagingErrorCode.SENDER_ID_MISMATCH)).isTrue();
    assertThat(FcmPushSender.isInvalidTokenError(MessagingErrorCode.UNREGISTERED)).isTrue();
    assertThat(FcmPushSender.isInvalidTokenError(MessagingErrorCode.INVALID_ARGUMENT)).isTrue();
    // 일시 장애는 토큰을 지우면 안 됨
    assertThat(FcmPushSender.isInvalidTokenError(MessagingErrorCode.UNAVAILABLE)).isFalse();
    assertThat(FcmPushSender.isInvalidTokenError(MessagingErrorCode.QUOTA_EXCEEDED)).isFalse();
    assertThat(FcmPushSender.isInvalidTokenError(MessagingErrorCode.INTERNAL)).isFalse();
    assertThat(FcmPushSender.isInvalidTokenError(null)).isFalse();
  }

  @Test
  @DisplayName("data 의 null·빈 값 항목은 FCM 에 넘기기 전에 뺀다")
  void nonBlankEntries_dropsNullAndBlankValues() {
    Map<String, String> data = new HashMap<>();
    data.put("type", "CO_GUARDIAN_JOINED");
    data.put("profileId", null);
    data.put("targetId", " ");

    assertThat(FcmPushSender.nonBlankEntries(data)).containsOnlyKeys("type");
  }

  @Test
  @DisplayName("모든 알림 모양(id 전부·id 없음·긴 묶음 키)에서 FCM 메시지가 조립된다")
  void toFcmMessage_buildsForEveryNotificationShape() {
    FcmPushSender sender = new FcmPushSender(null);
    PushMessage routineCompleted = new PushMessage("token-1", "ELUM", "done",
      Map.of("type", "ROUTINE_COMPLETED", "notificationId", "n1", "profileId", "p1", "targetId", "r1"),
      "ROUTINE_COMPLETED:" + "x".repeat(72));
    PushMessage coGuardianJoined = new PushMessage("token-1", "ELUM", "joined",
      Map.of("type", "CO_GUARDIAN_JOINED", "notificationId", "n2"), "CO_GUARDIAN_JOINED:p1:m2");

    assertThatCode(() -> sender.toFcmMessage(routineCompleted)).doesNotThrowAnyException();
    assertThatCode(() -> sender.toFcmMessage(coGuardianJoined)).doesNotThrowAnyException();
    // 이룸이 기기 알림: 앱 기본 채널이 아닌 이룸이 채널
    PushMessage elumiRoutineArrived = new PushMessage("token-2", "ELUM", "arrived",
      Map.of("type", "ELUMI_ROUTINE_ARRIVED", "routineId", "r1"), "elumi-routine-r1", "elumi_routines");
    assertThatCode(() -> sender.toFcmMessage(elumiRoutineArrived)).doesNotThrowAnyException();
  }
}
