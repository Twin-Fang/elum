package com.chuseok22.elumserver.admin.application.service;

import com.chuseok22.elumserver.admin.application.dto.response.ControlTowerAttentionItem;
import com.chuseok22.elumserver.admin.application.dto.response.ControlTowerAttentionLevel;
import com.chuseok22.elumserver.ai.application.service.AiCallStatsService;
import com.chuseok22.elumserver.ai.application.service.AiCallStatsService.AiUsageSummary;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import org.springframework.stereotype.Component;

/**
 * AI 호출 기록 > 관제소 AI 항목 5개: 오늘·이번 달 추정 비용, 오늘 호출 수, 실패율, 비용 급증 (#1630)
 * 개인정보 없음 (합계만). 급증 상한 = max(지난 7일 하루 평균의 3배, 1달러)
 */
@Component
public class ControlTowerAiUsageItems {

  private static final int SPIKE_BASE_DAYS = 7;
  private static final double SPIKE_MULTIPLE = 3.0;
  private static final double SPIKE_FLOOR_USD = 1.0;
  private static final String UNIT_USD = "USD";

  private final AiCallStatsService aiCallStatsService;
  private final Clock clock = Clock.systemDefaultZone();

  public ControlTowerAiUsageItems(AiCallStatsService aiCallStatsService) {
    this.aiCallStatsService = aiCallStatsService;
  }

  public List<ControlTowerAttentionItem> items() {
    LocalDate today = LocalDate.now(clock);
    AiUsageSummary todayStats = aiCallStatsService.summarizeSince(today.atStartOfDay());
    double costToday = todayStats.costUsd();
    double costMonth = aiCallStatsService.summarizeSince(today.withDayOfMonth(1).atStartOfDay()).costUsd();
    double costSinceBaseStart =
      aiCallStatsService.summarizeSince(today.minusDays(SPIKE_BASE_DAYS).atStartOfDay()).costUsd();
    double dailyAverage = Math.max(0, costSinceBaseStart - costToday) / SPIKE_BASE_DAYS;
    double spikeLimit = Math.max(dailyAverage * SPIKE_MULTIPLE, SPIKE_FLOOR_USD);
    long calls = todayStats.totalCount();
    double failureRate = calls == 0 ? 0 : (calls - todayStats.successCount()) * 100.0 / calls;

    return List.of(
      gauge("ai.cost_today", "AI 오늘 비용", costToday, null, UNIT_USD),
      gauge("ai.cost_month", "AI 이번 달 비용", costMonth, null, UNIT_USD),
      gauge("ai.calls_today", "AI 오늘 호출", calls, null, "회"),
      gauge("ai.failure_rate", "AI 오늘 실패율", failureRate, null, "%"),
      ControlTowerAttentionItem.gauge("ai.cost_spike", "AI 비용 급증", costToday, spikeLimit, UNIT_USD,
        costToday > spikeLimit ? ControlTowerAttentionLevel.WARNING : ControlTowerAttentionLevel.OK, null));
  }

  private static ControlTowerAttentionItem gauge(String key, String label, double value, Double limit, String unit) {
    return ControlTowerAttentionItem.gauge(key, label, value, limit, unit, ControlTowerAttentionLevel.OK, null);
  }
}
