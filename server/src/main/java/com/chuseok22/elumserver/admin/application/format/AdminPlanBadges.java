package com.chuseok22.elumserver.admin.application.format;

import com.chuseok22.elumserver.license.core.SubscriptionSource;

/**
 * 요금제 출처 > 배지 색: 스토어 결제 success, 관리자 발급 info, 선물·프로모션(기간 한정 혜택) warning, 그 외 ghost
 * 회원 목록·회원 상세·의견 보낸이 패널이 같은 색을 씀. 글은 SubscriptionSource.label 그대로
 */
public final class AdminPlanBadges {

  private AdminPlanBadges() {
  }

  /// 출처가 없으면(Free) null: 출처 배지 없음
  public static String toneOf(SubscriptionSource source) {
    if (source == null) {
      return null;
    }
    return switch (source) {
      case APPLE_IAP, GOOGLE_IAP -> "success";
      case MANUAL -> "info";
      case PRO_GIFT, PROMO -> "warning";
      case SIGNUP -> "ghost";
    };
  }
}
