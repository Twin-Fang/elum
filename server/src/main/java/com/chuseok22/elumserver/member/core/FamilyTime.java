package com.chuseok22.elumserver.member.core;

import java.time.Clock;
import java.time.DateTimeException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;

/**
 * 가족 시간대 계산: 시간대 확인, 그 가족의 오늘·지금, 서버 시각 > 가족 날짜 (#1744)
 * 일과의 scheduledAt 은 가족 벽시계 시각, completedAt 처럼 서버가 찍는 시각은 서버 시간대(운영 Asia/Seoul)
 */
public final class FamilyTime {

  // 시간대를 보내지 않은 옛 앱·기존 행 (Profile 열 기본값, V81 과 같은 값)
  public static final String DEFAULT_ZONE_ID = "Asia/Seoul";

  private FamilyTime() {
  }

  /** 지역 이름("America/Los_Angeles")만 허용: 고정 오프셋("+09:00")은 서머타임을 몰라 거절 */
  public static boolean isSupportedZoneId(String zoneId) {
    return zoneId != null && ZoneId.getAvailableZoneIds().contains(zoneId);
  }

  /** 비었거나 읽을 수 없으면 기본 시간대 */
  public static ZoneId zoneOf(String zoneId) {
    try {
      return ZoneId.of(isSupportedZoneId(zoneId) ? zoneId : DEFAULT_ZONE_ID);
    } catch (DateTimeException exception) {
      return ZoneId.of(DEFAULT_ZONE_ID);
    }
  }

  public static LocalDate today(String zoneId) {
    return LocalDate.now(zoneOf(zoneId));
  }

  public static LocalDate today(String zoneId, Clock clock) {
    return LocalDate.now(clock.withZone(zoneOf(zoneId)));
  }

  public static LocalDateTime now(String zoneId) {
    return LocalDateTime.now(zoneOf(zoneId));
  }

  public static LocalDateTime now(String zoneId, Clock clock) {
    return LocalDateTime.now(clock.withZone(zoneOf(zoneId)));
  }

  /** 서버가 찍은 시각(completedAt) > 가족이 있는 곳의 날짜 */
  public static LocalDate dateOf(LocalDateTime serverTime, String zoneId) {
    return serverTime.atZone(ZoneId.systemDefault()).withZoneSameInstant(zoneOf(zoneId)).toLocalDate();
  }
}
