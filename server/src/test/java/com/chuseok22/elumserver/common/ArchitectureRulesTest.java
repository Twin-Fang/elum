package com.chuseok22.elumserver.common;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * 패키지 의존 방향 규칙. 스프링을 띄우지 않고 소스의 import 줄만 훑는다.
 *
 * <p>common 은 모든 도메인이 쓰는 바닥이라 도메인을 알면 순환이 생긴다. 도메인끼리는 서로의 서비스를 거친다 —
 * 남의 repository 를 직접 쓰면 그 도메인의 스키마가 바뀔 때 함께 깨진다.
 */
class ArchitectureRulesTest {

  private static final Path SOURCE_ROOT = Path.of("src/main/java/com/chuseok22/elumserver");
  private static final String BASE = "com.chuseok22.elumserver.";
  private static final String REPOSITORY_PACKAGE = "infrastructure.repository.";
  private static final Pattern DOMAIN_IMPORT = Pattern.compile(
    "^import " + Pattern.quote(BASE) + "([a-z]+)\\.([\\w.]+);", Pattern.MULTILINE);
  private static final String CROSS_DOMAIN_REPOSITORY_ALLOWLIST = "/architecture/cross-domain-repository-allowlist.txt";
  /// new ObjectMapper( 를 만들어도 되는 유일한 곳 (나머지는 DefaultJsonMapper.SHARED 를 쓴다)
  private static final String OBJECT_MAPPER_FACTORY_FILE = "common/infrastructure/json/DefaultJsonMapper.java";

  /// 원문 로그 검사 대상 도메인 4개: 보호자 입력·AI 지시문·AI 응답·이름·프로필을 다루는 곳
  private static final List<String> RAW_TEXT_LOG_DOMAINS = List.of("ai", "routine", "admin", "member");
  private static final Pattern LOG_CALL_START = Pattern.compile("\\blog\\.(info|warn|debug|error|trace)\\(");
  /// 원문을 담는 변수·접근자 이름 (LogTextLength.of(...) 로 감싸면 허용)
  private static final Pattern RAW_TEXT_ARGUMENT = Pattern.compile(
    "\\b(userContent|userContentText|systemPrompt|sampleInput|sampleScene|rawInputText|sanitizedInputText"
      + "|sanitizedText|prompt|promptText|json|text|content|description|title|scene"
      + "|responseText|responseBody|answer|answers|reply|output|input|body)\\b");
  private static final String LOG_TEXT_LENGTH_CALL = "LogTextLength.of(";
  private static final Pattern NEW_OBJECT_MAPPER = Pattern.compile("new ObjectMapper\\(");
  // @Modifying(clearAutomatically = true): 트랜잭션 중간에 영속성 컨텍스트 전체를 비움
  private static final Pattern CLEAR_AUTOMATICALLY = Pattern.compile("clearAutomatically\\s*=\\s*true");
  /// @LogMonitoring 사용 (괄호 없는 형태 포함: 기본값은 인자·결과 로그가 둘 다 켜짐)
  private static final Pattern LOG_MONITORING_USE = Pattern.compile("^\\s*@LogMonitoring(?:\\(([^)]*)\\))?\\s*$", Pattern.MULTILINE);

  /// common 안에서 도메인을 알아도 되는 곳과 그 이유. 앱 전체를 조립하는 설정만 둔다.
  private static final Map<String, String> COMMON_ALLOWED = Map.of(
    "common/infrastructure/config/SecurityConfig.java", "필터 체인을 조립하는 곳이라 점검 모드 필터를 직접 만든다"
  );

  @Test
  @DisplayName("common 은 도메인 패키지를 import 하지 않는다")
  void commonDoesNotDependOnDomains() throws IOException {
    List<String> violations = new ArrayList<>();
    for (Path file : javaFiles(SOURCE_ROOT.resolve("common"))) {
      String relative = SOURCE_ROOT.relativize(file).toString();
      if (COMMON_ALLOWED.containsKey(relative)) {
        continue;
      }
      Matcher m = DOMAIN_IMPORT.matcher(Files.readString(file));
      while (m.find()) {
        if (!m.group(1).equals("common")) {
          violations.add(relative + " -> " + m.group(1) + "." + m.group(2));
        }
      }
    }
    assertThat(violations).as("common 이 도메인을 알게 됐다. 그 클래스를 도메인 쪽으로 옮기거나 common 에 인터페이스를 둔다").isEmpty();
  }

  // 라이브러리 전역 HTTP 헤더·본문 로그 플래그는 HttpLoggingPropertiesBindingTest 가 고정
  @Test
  @DisplayName("ai·routine·admin·member 컨트롤러의 @LogMonitoring 은 요청·응답 본문 로그를 켜지 않는다")
  void controllersDoNotLogRequestAndResponseBodies() throws IOException {
    List<String> violations = new ArrayList<>();
    for (String domain : RAW_TEXT_LOG_DOMAINS) {
      for (Path file : javaFiles(SOURCE_ROOT.resolve(domain))) {
        Matcher m = LOG_MONITORING_USE.matcher(Files.readString(file));
        while (m.find()) {
          String options = m.group(1) == null ? "" : m.group(1).replaceAll("\\s+", "");
          if (!options.contains("logParameters=false") || !options.contains("logResult=false")) {
            violations.add(SOURCE_ROOT.relativize(file) + " -> @LogMonitoring(" + options + ")");
          }
        }
      }
    }
    assertThat(violations)
      .as("logParameters = false, logResult = false 로 둔다 (본문에 보호자 원문이 들어 있다)")
      .isEmpty();
  }

  private static Set<String> allowlist(String resourcePath) throws IOException {
    try (InputStream in = ArchitectureRulesTest.class.getResourceAsStream(resourcePath)) {
      assertThat(in).as("동결 목록 파일이 없다").isNotNull();
      Set<String> lines = new TreeSet<>();
      for (String line : new String(in.readAllBytes(), StandardCharsets.UTF_8).split("\n")) {
        String trimmed = line.strip();
        if (!trimmed.isEmpty() && !trimmed.startsWith("#")) {
          lines.add(trimmed);
        }
      }
      return lines;
    }
  }

  private static List<Path> javaFiles(Path root) throws IOException {
    try (Stream<Path> walk = Files.walk(root)) {
      List<Path> files = walk.filter(p -> p.toString().endsWith(".java")).sorted().toList();
      assertThat(files).as("훑은 파일이 없으면 이 테스트가 아무것도 보지 않은 것이다").isNotEmpty();
      return files;
    }
  }
}
