package com.chuseok22.elumserver.admin.application.service;

import com.chuseok22.elumserver.admin.application.dto.response.PromptTestResponse;
import com.chuseok22.elumserver.ai.application.service.PromptTemplateSeeder;
import com.chuseok22.elumserver.ai.application.service.PromptTemplateService;
import com.chuseok22.elumserver.ai.core.AiCallContext;
import com.chuseok22.elumserver.ai.core.ImagePromptLanguage;
import com.chuseok22.elumserver.ai.core.ImageProvider;
import com.chuseok22.elumserver.ai.core.CardImageSubject;
import com.chuseok22.elumserver.ai.infrastructure.client.CloudflareImageClient;
import com.chuseok22.elumserver.ai.infrastructure.client.EnglishSceneImageClient;
import com.chuseok22.elumserver.ai.infrastructure.client.FluxImageClient;
import com.chuseok22.elumserver.ai.infrastructure.client.FluxPromptBuilder;
import com.chuseok22.elumserver.ai.infrastructure.client.ImageGenerationClient;
import com.chuseok22.elumserver.ai.core.PromptKey;
import com.chuseok22.elumserver.ai.core.RoutineQuestionDraft;
import com.chuseok22.elumserver.ai.core.RoutineStepDraft;
import com.chuseok22.elumserver.ai.core.GeneratedImage;
import com.chuseok22.elumserver.ai.infrastructure.client.ImageClientRouter;
import com.chuseok22.elumserver.ai.infrastructure.client.GeminiRoutineImagePromptBuilder;
import com.chuseok22.elumserver.ai.infrastructure.client.GeminiTextClient;
import com.chuseok22.elumserver.ai.infrastructure.client.TextClientRouter;
import com.chuseok22.elumserver.ai.infrastructure.entity.PromptTemplate;
import com.chuseok22.elumserver.ai.infrastructure.entity.PromptTemplateHistory;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.infrastructure.logging.LogTextLength;
import com.chuseok22.elumserver.common.locale.AppLocale;
import com.chuseok22.elumserver.member.infrastructure.entity.CharacterType;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.chuseok22.elumserver.common.infrastructure.json.DefaultJsonMapper;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

@Slf4j
@Service
@RequiredArgsConstructor
public class AdminPromptService {

  // 공통 JSON 매퍼 (DefaultJsonMapper)
  private final ObjectMapper objectMapper = DefaultJsonMapper.SHARED;

  private final PromptTemplateService promptTemplateService;
  private final PromptTemplateSeeder promptTemplateSeeder;
  private final GeminiTextClient geminiTextClient;
  private final TextClientRouter textClientRouter;
  private final ImageClientRouter imageClientRouter;
  private final GeminiRoutineImagePromptBuilder imagePromptBuilder;
  private final FluxImageClient fluxImageClient;
  private final CloudflareImageClient cloudflareImageClient;
  private final FluxPromptBuilder fluxPromptBuilder;

  public List<PromptTemplate> getAll() {
    return promptTemplateService.getAll();
  }

  public List<PromptTemplate> getAll(AppLocale locale) {
    return promptTemplateService.getAll(locale);
  }

  public PromptTemplate getTemplate(PromptKey key) {
    return promptTemplateService.getTemplate(key);
  }

  public PromptTemplate getTemplate(PromptKey key, AppLocale locale) {
    return promptTemplateService.getTemplate(key, locale);
  }

  public List<PromptTemplateHistory> getHistory(PromptKey key) {
    return promptTemplateService.getHistory(key);
  }

  public List<PromptTemplateHistory> getHistory(PromptKey key, AppLocale locale) {
    return promptTemplateService.getHistory(key, locale);
  }

  public void update(PromptKey key, String content) {
    promptTemplateService.update(key, content);
  }

  public void update(PromptKey key, AppLocale locale, String content, String changedBy) {
    promptTemplateService.update(key, locale, content, changedBy);
  }

  public Map<PromptKey, String> getLatestChangerByKey(AppLocale locale) {
    return promptTemplateService.getLatestChangerByKey(locale);
  }

  // 그 언어의 없는 프롬프트 행을 기본값으로 생성 (있는 행은 건드리지 않음)
  public PromptTemplateSeeder.SeedResult seedLocale(AppLocale locale) {
    return promptTemplateSeeder.seed(locale);
  }

  // 그 언어에 있어야 하는데 없는 행 (비어 있어야 그 언어를 켤 수 있음)
  public List<PromptKey> missingKeys(AppLocale locale) {
    return promptTemplateService.missingKeys(locale);
  }

  public List<PromptKey> requiredKeys(AppLocale locale) {
    return promptTemplateService.requiredKeys(locale);
  }

  // 각 클라이언트의 실제 프롬프트 조립 메서드를 그대로 재사용한다 — preview와 실제 호출이
  // 항상 같은 결과를 내도록, <text> 태그나 JSON 래핑을 이 메서드가 직접 조립하지 않는다.
  public String preview(PromptKey key, String content, String sampleInput, CharacterType character) {
    return switch (key) {
      case GEMINI_ROUTINE_CREATE_PREFIX -> "[System]\n" + content + "\n\n[User]\n"
        + geminiTextClient.buildCreateRoutineUserContent(sampleInput, null, Set.of(), List.of());
      case GEMINI_ROUTINE_QUESTION_PREFIX -> "[System]\n" + content + "\n\n[User]\n"
        + geminiTextClient.buildQuestionUserContent(sampleInput, null, Set.of());
      // 미리보기도 지금 고른 제공자 기준으로 만든다 — 참조 이미지를 보내는지에 따라
      // 실제 프롬프트가 달라지는데, 여기서 다르게 보이면 미리보기를 믿을 수 없다.
      case GEMINI_ROUTINE_IMAGE_PREFIX -> imagePromptBuilder.build(
        content, sampleInput, character,
        character != null && imageClientRouter.current().supportsCharacterReference(),
        ImagePromptLanguage.KO
      );
      case ROUTINE_IMAGE_PREFIX_EN -> imagePromptBuilder.build(
        content, sampleInput, character,
        character != null && imageClientRouter.current().supportsCharacterReference(),
        ImagePromptLanguage.EN
      );
      // 영어 장면 제공자(FLUX·CLOUDFLARE)는 JSON 장면 정보 없이 짧은 영어 한 덩어리. 샘플 입력은 영어 장면 한 줄
      // CLOUDFLARE 를 고른 때는 프로필 캐릭터 대신 카드 그림 인물로 조립
      case FLUX_ROUTINE_IMAGE_PREFIX -> imageClientRouter.selected() == ImageProvider.CLOUDFLARE
        ? cloudflareImageClient.buildCartoonPrompt(content, sampleInput, character)
        : fluxPromptBuilder.build(content, sampleInput, character);
      // 인물 생김새: 저장된 화풍 + 이 생김새 + 샘플 장면 (Cloudflare 만화 그림 모양)
      case CARD_IMAGE_SUBJECT_CHILD -> fluxPromptBuilder.build(
        promptTemplateService.getContent(PromptKey.FLUX_ROUTINE_IMAGE_PREFIX), sampleInput, content,
        CardImageSubject.CHILD.getSubjectEn());
      case FLUX_IMAGE_PROMPT_TRANSLATE -> "[System]\n" + content + "\n\n[User]\n"
        + geminiTextClient.buildTranslateUserContent(sampleInput);
      // 실사는 캐릭터가 없다 — 선택한 캐릭터가 있어도 무시하고 캐릭터 블록·참조 이미지 없이 만든다.
      case REALISTIC_ROUTINE_IMAGE_PREFIX -> imagePromptBuilder.build(
        content, sampleInput, null, false, ImagePromptLanguage.EN);
      case REALISTIC_IMAGE_PROMPT_TRANSLATE -> "[System]\n" + content + "\n\n[User]\n"
        + geminiTextClient.buildTranslateUserContent(sampleInput);
    };
  }

  // 그 언어의 스키마 문구로 시험 (실제 AI 호출, 비용 발생)
  public PromptTestResponse test(
    PromptKey key, AppLocale locale, String content, String sampleInput, CharacterType characterType
  ) {
    return AiCallContext.callWithContentLocale(locale, () -> test(key, content, sampleInput, characterType));
  }

  public PromptTestResponse test(PromptKey key, String content, String sampleInput, CharacterType characterType) {
    return switch (key) {
      case GEMINI_ROUTINE_CREATE_PREFIX -> {
        RoutineStepDraft draft = testGeminiText(content, sampleInput);
        yield new PromptTestResponse(draft, null);
      }
      case GEMINI_ROUTINE_QUESTION_PREFIX -> {
        RoutineQuestionDraft draft = testGeminiQuestion(content, sampleInput);
        yield new PromptTestResponse(draft, null);
      }
      case GEMINI_ROUTINE_IMAGE_PREFIX -> {
        String dataUri = testGeminiImage(content, ImagePromptLanguage.KO, sampleInput, characterType);
        yield new PromptTestResponse(null, dataUri);
      }
      // 저장하기 전에 영어 지시문을 지금 제공자로 그려 볼 수 있어야 언어를 바꿀지 정할 수 있다.
      case ROUTINE_IMAGE_PREFIX_EN -> {
        String dataUri = testGeminiImage(content, ImagePromptLanguage.EN, sampleInput, characterType);
        yield new PromptTestResponse(null, dataUri);
      }
      // 지금 고른 제공자와 무관하게 FLUX 로 그린다 — 운영을 OPENAI 로 둔 채 지시문을 다듬을 수 있어야
      // 전환 여부를 정할 수 있다. 한 번에 $0.003.
      case FLUX_ROUTINE_IMAGE_PREFIX -> {
        String dataUri = testFluxImage(content, sampleInput, characterType);
        yield new PromptTestResponse(null, dataUri);
      }
      case FLUX_IMAGE_PROMPT_TRANSLATE -> {
        String line = testTranslate(content, sampleInput);
        yield new PromptTestResponse(Map.of("imagePromptEn", line), null);
      }
      // 실사 지시문은 언어와 무관하게 영어 단일이고 캐릭터가 없다. 지금 제공자(FLUX 면 OpenAI)로 그려 본다.
      case REALISTIC_ROUTINE_IMAGE_PREFIX -> {
        String dataUri = testGeminiImage(content, ImagePromptLanguage.EN, sampleInput, null);
        yield new PromptTestResponse(null, dataUri);
      }
      case REALISTIC_IMAGE_PROMPT_TRANSLATE -> {
        String line = testTranslate(content, sampleInput);
        yield new PromptTestResponse(Map.of("imagePromptEn", line), null);
      }
      // 생김새는 Cloudflare 로 그려 본다 (지금 제공자와 무관, 한 번에 약 $0.0011)
      case CARD_IMAGE_SUBJECT_CHILD -> {
        String dataUri = testSubjectImage(content, sampleInput);
        yield new PromptTestResponse(null, dataUri);
      }
    };
  }

  private RoutineStepDraft testGeminiText(String systemPrompt, String sampleInput) {
    try {
      String json = textClientRouter.current().generateRoutineJsonForTest(systemPrompt, sampleInput);
      return objectMapper.readValue(json, RoutineStepDraft.class);
    } catch (CustomException e) {
      // 제공자 사용 불가 등 업무 예외는 코드를 그대로 전달
      throw e;
    } catch (Exception e) {
      log.warn("[admin prompt test] text generation failed : systemPromptLength={}, sampleInputLength={}",
        LogTextLength.of(systemPrompt), LogTextLength.of(sampleInput), e);
      throw new CustomException(ErrorCode.PROMPT_TEST_GEMINI_TEXT_FAILED);
    }
  }

  private RoutineQuestionDraft testGeminiQuestion(String systemPrompt, String sampleInput) {
    try {
      String json = textClientRouter.current().generateQuestionJsonForTest(systemPrompt, sampleInput);
      return objectMapper.readValue(json, RoutineQuestionDraft.class);
    } catch (CustomException e) {
      // 제공자 사용 불가 등 업무 예외는 코드를 그대로 전달
      throw e;
    } catch (Exception e) {
      log.warn("[admin prompt test] question generation failed : systemPromptLength={}, sampleInputLength={}",
        LogTextLength.of(systemPrompt), LogTextLength.of(sampleInput), e);
      throw new CustomException(ErrorCode.PROMPT_TEST_GEMINI_TEXT_FAILED);
    }
  }

  private String testFluxImage(String prefix, String sampleScene, CharacterType characterType) {
    try {
      return toDataUri(englishSceneTestClient().generateForTest(prefix, sampleScene, characterType));
    } catch (CustomException e) {
      // 제공자 사용 불가 등 업무 예외는 코드를 그대로 전달
      throw e;
    } catch (Exception e) {
      log.warn("[admin prompt test] FLUX image generation failed : prefixLength={}, sampleInputLength={}",
        LogTextLength.of(prefix), LogTextLength.of(sampleScene), e);
      throw new CustomException(ErrorCode.PROMPT_TEST_GEMINI_IMAGE_FAILED);
    }
  }

  /// 영어 장면 지시문을 시험할 제공자: 지금 CLOUDFLARE·FLUX 를 골랐으면 그것, 아니면 FLUX
  private EnglishSceneImageClient englishSceneTestClient() {
    ImageProvider selected = imageClientRouter.selected();
    if (selected == null || !selected.usesEnglishScene()) {
      return fluxImageClient;
    }
    return imageClientRouter.englishScene(selected).orElse(fluxImageClient);
  }

  private String testSubjectImage(String appearance, String sampleScene) {
    if (!cloudflareImageClient.available()) {
      throw new CustomException(ErrorCode.IMAGE_PROVIDER_UNAVAILABLE, "provider=CLOUDFLARE");
    }
    try {
      String prefix = promptTemplateService.getContent(PromptKey.FLUX_ROUTINE_IMAGE_PREFIX);
      return toDataUri(cloudflareImageClient.generateWithAppearanceForTest(prefix, appearance, sampleScene));
    } catch (CustomException e) {
      throw e;
    } catch (Exception e) {
      log.warn("[admin prompt test] Cloudflare person image failed : appearanceLength={}, sampleInputLength={}",
        LogTextLength.of(appearance), LogTextLength.of(sampleScene), e);
      throw new CustomException(ErrorCode.PROMPT_TEST_GEMINI_IMAGE_FAILED);
    }
  }

  private String testTranslate(String systemPrompt, String sampleInput) {
    try {
      return geminiTextClient.translateImagePromptForTest(systemPrompt, sampleInput);
    } catch (CustomException e) {
      // 제공자 사용 불가 등 업무 예외는 코드를 그대로 전달
      throw e;
    } catch (Exception e) {
      log.warn("[admin prompt test] scene translation failed : sampleInputLength={}", LogTextLength.of(sampleInput), e);
      throw new CustomException(ErrorCode.PROMPT_TEST_GEMINI_TEXT_FAILED);
    }
  }

  private String toDataUri(GeneratedImage image) {
    return "data:image/" + image.extension() + ";base64," + Base64.getEncoder().encodeToString(image.bytes());
  }

  /**
   * 한국어·영어 그림 지시문을 시험할 제공자.
   *
   * <p>FLUX·CLOUDFLARE 를 골라 두었으면 이 지시문들은 그쪽이 아니라 <b>OpenAI fallback</b> 이 쓴다. 그쪽으로
   * 그리면 한국어 지시문을 받아 사람을 그린다. 그래서 그때는 OpenAI 로 시험한다.
   */
  private ImageGenerationClient promptTestImageClient() {
    ImageGenerationClient current = imageClientRouter.current();
    ImageProvider provider = current.provider();
    if (provider == null || !provider.usesEnglishScene()) {
      return current;
    }
    return imageClientRouter.of(ImageProvider.OPENAI)
      .filter(ImageGenerationClient::available)
      .orElse(current);
  }

  private String testGeminiImage(
    String prefix, ImagePromptLanguage language, String sampleInput, CharacterType characterType
  ) {
    try {
      GeneratedImage image =
        promptTestImageClient().generateImageForTest(prefix, language, sampleInput, characterType);
      String base64 = Base64.getEncoder().encodeToString(image.bytes());
      return "data:image/" + image.extension() + ";base64," + base64;
    } catch (CustomException e) {
      // 제공자 사용 불가 등 업무 예외는 코드를 그대로 전달
      throw e;
    } catch (Exception e) {
      log.warn("[admin prompt test] image generation failed : prefixLength={}, sampleInputLength={}",
        LogTextLength.of(prefix), LogTextLength.of(sampleInput), e);
      throw new CustomException(ErrorCode.PROMPT_TEST_GEMINI_IMAGE_FAILED);
    }
  }
}
