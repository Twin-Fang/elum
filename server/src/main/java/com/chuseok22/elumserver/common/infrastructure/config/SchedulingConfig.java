package com.chuseok22.elumserver.common.infrastructure.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.concurrent.ThreadPoolTaskScheduler;

/**
 * 정해진 때에 도는 작업을 켠다.
 *
 * <p>이게 없으면 {@code @Scheduled} 를 붙여도 컴파일·테스트·기동이 전부 통과한 채 한 번도 돌지 않는다.
 * 탈퇴 계정이 방침에 적은 보관 기간을 넘겨 끝없이 남게 된다.
 */
@Configuration
@EnableScheduling
public class SchedulingConfig {

  public static final String ROUTINE_TICK_SCHEDULER = "routineTickScheduler";

  /** 스레드 1개. 작업끼리 겹치면 안 되는 정리 작업들은 지금처럼 차례로 돈다 */
  @Bean
  public ThreadPoolTaskScheduler taskScheduler() {
    return scheduler("scheduling-");
  }

  /** 일과 알림 1분 작업 전용. 다른 작업이 오래 걸리면 밀린 알림은 다시 조회되지 않는다 */
  @Bean(ROUTINE_TICK_SCHEDULER)
  public ThreadPoolTaskScheduler routineTickScheduler() {
    return scheduler("routine-tick-");
  }

  private static ThreadPoolTaskScheduler scheduler(String threadNamePrefix) {
    ThreadPoolTaskScheduler scheduler = new ThreadPoolTaskScheduler();
    scheduler.setPoolSize(1);
    scheduler.setThreadNamePrefix(threadNamePrefix);
    return scheduler;
  }
}
