package com.chuseok22.elumserver.member.infrastructure.scheduler;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import ch.qos.logback.classic.Level;
import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.core.read.ListAppender;
import com.chuseok22.elumserver.member.application.service.WithdrawnMemberService;
import java.io.IOException;
import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.stream.Stream;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;

@ExtendWith(MockitoExtension.class)
class WithdrawnMemberPurgeSchedulerTest {

  @Mock
  private WithdrawnMemberService withdrawnMemberService;

  @InjectMocks
  private WithdrawnMemberPurgeScheduler scheduler;

  private final ListAppender<ILoggingEvent> logs = new ListAppender<>();
  private final Logger logger = (Logger) LoggerFactory.getLogger(WithdrawnMemberPurgeScheduler.class);

  @BeforeEach
  void attachLogs() {
    logs.start();
    logger.addAppender(logs);
  }

  @AfterEach
  void detachLogs() {
    logger.detachAppender(logs);
  }

  @Test
  @DisplayName("S7 한 계정을 지우다 실패해도 나머지는 지우고, 실패를 회원 ID 와 함께 로그로 남긴다")
  void purgeExpired_oneFailure_continuesAndLogs() {
    when(withdrawnMemberService.findExpiredIds()).thenReturn(List.of("m1", "m2", "m3"));
    // 엄격한 스텁은 다른 인자(m1·m3)로 불리면 그 자체로 예외를 던진다 — 스케줄러가 그것까지 실패로 센다.
    lenient().doThrow(new IllegalStateException("외래키 위반")).when(withdrawnMemberService).purge("m2");

    WithdrawnMemberPurgeScheduler.PurgeResult result = scheduler.purgeExpired();

    // 한 줄 실패로 전체가 멈추면 나머지 계정이 보관 기간을 넘겨 남는다.
    verify(withdrawnMemberService).purge("m1");
    verify(withdrawnMemberService).purge("m3");
    assertThat(result.purged()).isEqualTo(2);
    assertThat(result.failed()).isEqualTo(1);
    // 조용히 삼키면 약속한 기간을 넘겨 남아 있어도 아무도 모른다.
    assertThat(logs.list)
      .anySatisfy(event -> {
        assertThat(event.getLevel()).isEqualTo(Level.ERROR);
        assertThat(event.getFormattedMessage()).contains("m2");
        assertThat(event.getThrowableProxy()).isNotNull();
      });
  }
}
