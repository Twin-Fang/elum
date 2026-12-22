package com.chuseok22.elumserver.common.infrastructure.alert;

import com.chuseok22.elumserver.common.application.alert.IncidentAlertSender;
import com.chuseok22.elumserver.common.infrastructure.controltower.ControlTowerHttpClient;
import java.util.Map;
import org.springframework.stereotype.Component;

/**
 * 장애 알림 > 관제소 이벤트 입구 (POST /events) > 디스코드 #에러 (#1630)
 * 문구 첫 줄 = 제목, 나머지 = 본문 (IncidentAlertService 문구 형식)
 */
@Component
public class ControlTowerAlertSender implements IncidentAlertSender {

  private static final String PROJECT_ID = "elum";
  // 관제소 이벤트 입구의 길이 상한 (자)
  private static final int TITLE_MAX_LENGTH = 200;
  private static final int BODY_MAX_LENGTH = 2000;

  private final ControlTowerHttpClient client;

  public ControlTowerAlertSender(ControlTowerHttpClient client) {
    this.client = client;
  }

  @Override
  public boolean isConfigured() {
    return client.isConfigured();
  }

  @Override
  public void send(String message) {
    String[] parts = (message == null ? "" : message).split("\n", 2);
    String title = parts[0].replace("**", "").trim();
    client.post("/events", Map.of(
      "project", PROJECT_ID,
      "kind", "error",
      "severity", "warning",
      "title", cut(title.isEmpty() ? "[ELUM 장애]" : title, TITLE_MAX_LENGTH),
      "body", cut(parts.length > 1 ? parts[1] : "", BODY_MAX_LENGTH)));
  }

  private static String cut(String text, int maxLength) {
    return text.length() <= maxLength ? text : text.substring(0, maxLength);
  }
}
