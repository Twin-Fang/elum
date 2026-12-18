package com.chuseok22.elumserver.common.infrastructure.properties;

import org.springframework.boot.context.properties.ConfigurationProperties;

/// AI 호출의 HTTP 제한 시간(ms): OpenAI·FLUX 가 공유하는 값 + 정상 응답이 짧아 따로 줄인 제공자별 읽기 제한.
@ConfigurationProperties(prefix = "ai.http")
public record AiHttpProperties(
  Long connectTimeoutMillis,
  Long readTimeoutMillis,
  Long cloudflareImageReadTimeoutMillis,
  Long imagePromptTranslateReadTimeoutMillis
) {

  public static final long DEFAULT_CONNECT_TIMEOUT_MILLIS = 10_000;
  // 이미지·텍스트 생성은 수십 초가 걸린다. 읽기 제한을 넉넉히 두되 무한 대기는 막는다.
  public static final long DEFAULT_READ_TIMEOUT_MILLIS = 120_000;
  // Cloudflare 카드 그림: 실측 중앙 6.6초, 15초 초과 2%. 넘으면 그 카드만 OpenAI 로 (매달린 호출이 요청 전체를 막지 않게)
  public static final long DEFAULT_CLOUDFLARE_IMAGE_READ_TIMEOUT_MILLIS = 15_000;
  // Gemini 그림 문장 번역(카드마다 그림 앞): 실측 중앙 6.8초, p90 11초. 넘으면 그 카드만 OpenAI 로
  public static final long DEFAULT_IMAGE_PROMPT_TRANSLATE_READ_TIMEOUT_MILLIS = 15_000;

  // yml에 키가 없거나 0 이하여도 기동이 막히거나 무한 대기가 되지 않도록 기본값으로 보정한다.
  public AiHttpProperties {
    if (connectTimeoutMillis == null || connectTimeoutMillis <= 0) {
      connectTimeoutMillis = DEFAULT_CONNECT_TIMEOUT_MILLIS;
    }
    if (readTimeoutMillis == null || readTimeoutMillis <= 0) {
      readTimeoutMillis = DEFAULT_READ_TIMEOUT_MILLIS;
    }
    if (cloudflareImageReadTimeoutMillis == null || cloudflareImageReadTimeoutMillis <= 0) {
      cloudflareImageReadTimeoutMillis = DEFAULT_CLOUDFLARE_IMAGE_READ_TIMEOUT_MILLIS;
    }
    if (imagePromptTranslateReadTimeoutMillis == null || imagePromptTranslateReadTimeoutMillis <= 0) {
      imagePromptTranslateReadTimeoutMillis = DEFAULT_IMAGE_PROMPT_TRANSLATE_READ_TIMEOUT_MILLIS;
    }
  }
}
