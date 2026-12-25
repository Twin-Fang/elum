package com.chuseok22.elumserver.common.infrastructure.config;

import java.util.Arrays;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.flywaydb.core.Flyway;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

/**
 * 시작 때 Flyway 검증 제외 규칙의 적용값 기록 (운영 비밀 설정이 덮었는지 로그로 확인, #1744)
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class FlywayIgnorePatternLogger {

  // 로컬처럼 flyway 를 끄면 빈이 없음
  private final ObjectProvider<Flyway> flyway;

  @EventListener(ApplicationReadyEvent.class)
  public void logIgnorePatterns() {
    flyway.ifAvailable(bean -> log.info("[flyway] ignore migration patterns : {}",
      Arrays.toString(bean.getConfiguration().getIgnoreMigrationPatterns())));
  }
}
