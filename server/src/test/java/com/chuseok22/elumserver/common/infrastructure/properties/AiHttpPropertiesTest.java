package com.chuseok22.elumserver.common.infrastructure.properties;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.chuseok22.elumserver.ai.infrastructure.client.AiRestClientFactory;
import com.sun.net.httpserver.HttpServer;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.time.Duration;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestClient;

/// 설정이 없을 때의 제한 시간이 기존 하드코딩 값(연결 10초 · 읽기 120초)과 같아야 동작이 바뀌지 않는다.
/// 제공자 전용 읽기 제한(Cloudflare 그림 · 그림 문장 번역)은 기본 15초이고, 응답 없는 서버를 실제로 끊는다.
class AiHttpPropertiesTest {

  @Test
  @DisplayName("키를 주지 않으면 연결 10초 · 읽기 120초, 제공자 전용(Cloudflare 그림 · 번역)은 15초")
  void defaults_matchLegacyValues() {
    AiHttpProperties properties = new AiHttpProperties(null, null, null, null);

    assertThat(Duration.ofMillis(properties.connectTimeoutMillis())).isEqualTo(Duration.ofSeconds(10));
    assertThat(Duration.ofMillis(properties.readTimeoutMillis())).isEqualTo(Duration.ofSeconds(120));
    assertThat(Duration.ofMillis(properties.cloudflareImageReadTimeoutMillis())).isEqualTo(Duration.ofSeconds(15));
    assertThat(Duration.ofMillis(properties.imagePromptTranslateReadTimeoutMillis())).isEqualTo(Duration.ofSeconds(15));
  }

  @Test
  @DisplayName("0 이하 값은 기본값으로 보정하고, 양수는 그대로 쓴다")
  void invalidValues_fallBackToDefaults() {
    assertThat(new AiHttpProperties(0L, -1L, 0L, -1L))
      .isEqualTo(new AiHttpProperties(null, null, null, null));

    AiHttpProperties custom = new AiHttpProperties(5_000L, 60_000L, 20_000L, 8_000L);
    assertThat(custom.connectTimeoutMillis()).isEqualTo(5_000L);
    assertThat(custom.readTimeoutMillis()).isEqualTo(60_000L);
    assertThat(custom.cloudflareImageReadTimeoutMillis()).isEqualTo(20_000L);
    assertThat(custom.imagePromptTranslateReadTimeoutMillis()).isEqualTo(8_000L);
  }

  @Test
  @DisplayName("팩토리는 네트워크 없이 baseUrl 유무와 상관없이 클라이언트를 만든다")
  void factory_createsClient() {
    AiRestClientFactory factory = new AiRestClientFactory(new AiHttpProperties(null, null, null, null));

    assertThat(factory.create("https://example.com")).isNotNull();
    assertThat(factory.create(null)).isNotNull();
    assertThat(factory.create("https://example.com", 15_000L)).isNotNull();
  }

  @Test
  @DisplayName("응답 없이 매달린 서버는 전용 읽기 제한에서 끊긴다 — 공유 120초를 기다리지 않는다")
  void providerReadTimeout_cutsHangingServer() throws Exception {
    HttpServer hangingServer = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
    // 응답을 보내지 않고 붙잡아 둔다 (읽기 제한이 끊는 상황)
    hangingServer.createContext("/", exchange -> {
      try {
        Thread.sleep(5_000);
      } catch (InterruptedException interrupted) {
        Thread.currentThread().interrupt();
      }
      exchange.close();
    });
    hangingServer.start();
    try {
      AiRestClientFactory factory = new AiRestClientFactory(new AiHttpProperties(null, null, 300L, null));
      RestClient client = factory.create("http://127.0.0.1:" + hangingServer.getAddress().getPort(), 300L);

      long startedAt = System.nanoTime();
      assertThatThrownBy(() -> client.get().uri("/").retrieve().body(String.class))
        .isInstanceOf(ResourceAccessException.class);
      Duration elapsed = Duration.ofNanos(System.nanoTime() - startedAt);

      assertThat(elapsed).isLessThan(Duration.ofSeconds(3));
    } finally {
      hangingServer.stop(0);
    }
  }
}
