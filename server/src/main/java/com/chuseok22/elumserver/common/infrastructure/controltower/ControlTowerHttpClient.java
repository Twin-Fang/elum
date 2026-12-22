package com.chuseok22.elumserver.common.infrastructure.controltower;

import com.chuseok22.elumserver.common.infrastructure.json.DefaultJsonMapper;
import com.chuseok22.elumserver.common.infrastructure.properties.ControlTowerPushProperties;
import com.fasterxml.jackson.core.JsonProcessingException;
import java.net.URI;
import java.net.http.HttpClient;
import java.time.Duration;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;

/**
 * 관제소 POST 1건 (이벤트·확인할 일 공통): X-Control-Token, 짧은 시간 제한
 * 실패는 로그만 (상태 코드·예외 이름만, 토큰·본문 남기지 않음), 호출자에게 예외 전달 안 함
 */
@Slf4j
@Component
public class ControlTowerHttpClient {

  private static final String TOKEN_HEADER = "X-Control-Token";
  private static final Duration CONNECT_TIMEOUT = Duration.ofSeconds(3);
  private static final Duration READ_TIMEOUT = Duration.ofSeconds(5);

  private final ControlTowerPushProperties properties;
  private final RestClient restClient;

  public ControlTowerHttpClient(ControlTowerPushProperties properties) {
    this.properties = properties;
    HttpClient httpClient = HttpClient.newBuilder().connectTimeout(CONNECT_TIMEOUT).build();
    JdkClientHttpRequestFactory requestFactory = new JdkClientHttpRequestFactory(httpClient);
    requestFactory.setReadTimeout(READ_TIMEOUT);
    this.restClient = RestClient.builder().requestFactory(requestFactory).build();
  }

  public boolean isConfigured() {
    return properties.isUsable();
  }

  /** path 는 관제 API 기준 주소 뒤 경로 (예 /events) */
  public void post(String path, Object body) {
    if (!isConfigured()) {
      return;
    }
    try {
      restClient.post()
        .uri(URI.create(properties.baseUrl() + path))
        .header(TOKEN_HEADER, properties.token())
        .contentType(MediaType.APPLICATION_JSON)
        .body(DefaultJsonMapper.SHARED.writeValueAsString(body))
        .retrieve()
        .toBodilessEntity();
    } catch (RestClientResponseException e) {
      log.warn("[control tower] rejected : path={}, status={}", path, e.getStatusCode().value());
    } catch (JsonProcessingException | RuntimeException e) {
      log.warn("[control tower] send failed : path={}, error={}", path, e.getClass().getSimpleName());
    }
  }
}
