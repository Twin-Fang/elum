package com.chuseok22.elumserver.ai.infrastructure.config;

import com.chuseok22.elumserver.common.infrastructure.properties.AiHttpProperties;
import com.chuseok22.elumserver.common.infrastructure.properties.GeminiProperties;
import java.net.http.HttpClient;
import java.time.Duration;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

@Configuration
@RequiredArgsConstructor
public class GeminiConfig {

  private final GeminiProperties geminiProperties;
  private final AiHttpProperties aiHttpProperties;

  @Bean
  public RestClient geminiRestClient() {
    return buildRestClient(Duration.ofMillis(geminiProperties.timeoutMillis()));
  }

  /// 그림 문장 번역 전용: 카드마다 그림 앞에 한 번 붙는 짧은 호출이라 제한을 줄임 (넘으면 그 카드만 OpenAI 로)
  @Bean
  public RestClient geminiImagePromptRestClient() {
    return buildRestClient(Duration.ofMillis(aiHttpProperties.imagePromptTranslateReadTimeoutMillis()));
  }

  private RestClient buildRestClient(Duration timeout) {
    HttpClient httpClient = HttpClient.newBuilder()
      .connectTimeout(timeout)
      .build();

    JdkClientHttpRequestFactory requestFactory = new JdkClientHttpRequestFactory(httpClient);
    requestFactory.setReadTimeout(timeout);

    return RestClient.builder()
      .baseUrl(geminiProperties.baseUrl())
      .requestFactory(requestFactory)
      .build();
  }
}
