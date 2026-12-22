package com.chuseok22.elumserver.common.infrastructure.properties;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 관제소로 보내기 설정: 관제 API 기준 주소, 프로젝트 이벤트 토큰 (#1630)
 * 토큰이 비면 알림·확인할 일 보내기 모두 꺼짐 (서버 기동은 막지 않음)
 */
@ConfigurationProperties(prefix = "elum.control-tower.push")
public record ControlTowerPushProperties(String baseUrl, String token) {

  public ControlTowerPushProperties {
    baseUrl = baseUrl == null ? "" : BaseUrls.withoutTrailingSlash(baseUrl.trim());
    token = token == null ? "" : token.trim();
  }

  public boolean isUsable() {
    return baseUrl.startsWith("https://") && !token.isEmpty();
  }
}
