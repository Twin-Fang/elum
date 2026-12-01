package com.chuseok22.elumserver.license.core;

import java.time.LocalDateTime;

/**
 * 회원에게 지금 적용되는 요금제: 요금제, 출처(구독 행 출처 또는 선물·체험), Pro 종료 시각
 * Free 는 출처·종료 시각 없음. Pro 의 종료 시각이 null 이면 무기한
 */
public record AppliedPlan(PlanType plan, SubscriptionSource source, LocalDateTime expiresAt) {

  public static final AppliedPlan FREE = new AppliedPlan(PlanType.FREE, null, null);

  public static AppliedPlan pro(SubscriptionSource source, LocalDateTime expiresAt) {
    return new AppliedPlan(PlanType.PRO, source, expiresAt);
  }

  public boolean isPro() {
    return plan == PlanType.PRO;
  }
}
