package com.chuseok22.elumserver.admin.application.service;

import com.chuseok22.elumserver.admin.application.dto.response.ControlTowerAttentionItem;
import com.chuseok22.elumserver.admin.application.dto.response.ControlTowerAttentionResponse;
import com.chuseok22.elumserver.common.infrastructure.controltower.ControlTowerHttpClient;
import com.chuseok22.elumserver.systemconfig.application.service.MigrationLock;
import java.util.ArrayList;
import java.util.List;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Profile;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * 확인할 일 + AI 비용 스냅샷 > 관제소 push 입구, 5분마다 (#1630)
 * 운영 프로필에서만, 토큰 없으면 아무것도 하지 않음. 실패는 로그만 (다음 주기에 다시 보냄)
 */
@Slf4j
@Component
@Profile("prod")
public class ControlTowerAttentionPusher {

  private static final String SOURCE_PATH = "/attention/elum/api";
  private static final long INTERVAL_MILLISECONDS = 300_000;
  private static final long INITIAL_DELAY_MILLISECONDS = 60_000;

  private final ControlTowerAttentionService attentionService;
  private final ControlTowerAiUsageItems aiUsageItems;
  private final ControlTowerHttpClient client;
  private final MigrationLock migrationLock;

  public ControlTowerAttentionPusher(ControlTowerAttentionService attentionService,
    ControlTowerAiUsageItems aiUsageItems, ControlTowerHttpClient client, MigrationLock migrationLock) {
    this.attentionService = attentionService;
    this.aiUsageItems = aiUsageItems;
    this.client = client;
    this.migrationLock = migrationLock;
  }

  @Scheduled(fixedDelay = INTERVAL_MILLISECONDS, initialDelay = INITIAL_DELAY_MILLISECONDS)
  public void push() {
    if (migrationLock.isBlockingScheduledJob("ControlTowerAttentionPusher") || !client.isConfigured()) {
      return;
    }
    try {
      ControlTowerAttentionResponse snapshot = attentionService.buildSnapshot();
      List<ControlTowerAttentionItem> items = new ArrayList<>(snapshot.items());
      items.addAll(aiUsageItems.items());
      client.post(SOURCE_PATH, new ControlTowerAttentionResponse(
        snapshot.schema(), snapshot.version(), snapshot.source(), snapshot.generatedAt(), items));
    } catch (RuntimeException e) {
      log.warn("[control tower] snapshot failed : error={}", e.getClass().getSimpleName());
    }
  }
}
