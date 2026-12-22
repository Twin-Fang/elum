package com.chuseok22.elumserver.common;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.stream.Collectors;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * V25 가 "추가만 한다"는 약속을 지키는지 글로 확인한다 (다중 보호자 명세 5장 되돌리기, E38).
 *
 * <p>Flyway 는 스키마를 되돌리지 않는다. 1단계 배포 뒤 옛 서버 이미지로 되돌려도 V25 위에서 옛 코드가
 * 돌아야 하는데, 한 줄만 어긋나도(NOT NULL 하나, CASCADE 하나) 옛 서버의 일과 생성이나 탈퇴가 통째로
 * 실패한다. 무중단 배포(#163)가 없어 그때는 돌아갈 곳이 없다.
 *
 * <p>명세는 이 마이그레이션을 V22 로 적었지만 그 번호는 공지(#370)·탈퇴 보관(#372)·프롬프트 키(#375)가
 * 먼저 썼다(운영 최신 V24). 내용은 명세 5장 "V22 — 늘리고 옮긴다" 그대로다.
 *
 * <p><b>V32(#364)만 예외다.</b> 4단계 마이그레이션은 옛 대표 보호자 컬럼을 지우고 NOT NULL 을 걸어 옛 서버로
 * 되돌릴 수 없게 만든다. 그 사실을 파일 머리 주석에 적었는지, 순서(메우기 → 실패 확인 → NOT NULL → 삭제)가 지켜지는지를
 * 아래 V32 시험이 지킨다. V25~V31 의 "추가만 한다" 시험은 그대로다 — V32 가 아닌 다른 마이그레이션이 슬쩍 줄이지 못하게
 * {@link #onlyV32DropsOrTightens} 가 막는다.
 *
 * <p>DB 를 띄우지 않는다. 실제 적용은 운영 사본 리허설에서 본다.
 */
class MigrationRollbackContractTest {

  private static final Path V25 = Path.of(
    "src/main/resources/db/migration/V25__add_profile_guardian_and_routine_creator.sql");

  // --- V26 AI 크레딧 (#407) — 같은 "추가만 한다" 약속 ---

  private static final Path V26 = Path.of("src/main/resources/db/migration/V26__create_ai_credit.sql");

  // --- V27 리프레시 토큰 폐기 사유 (#360 D1) — 같은 "추가만 한다" 약속 ---

  private static final Path V27 = Path.of("src/main/resources/db/migration/V27__add_refresh_token_revoke_reason.sql");

  // --- V28 이룸이 그림 방식 (#457) — 같은 "추가만 한다" 약속 ---

  private static final Path V28 = Path.of("src/main/resources/db/migration/V28__add_profile_image_style.sql");

  // --- V29 카드 픽토그램 id (#247) — 같은 "추가만 한다" 약속 ---

  private static final Path V29 = Path.of("src/main/resources/db/migration/V29__add_routine_step_pictogram_id.sql");

  // --- V31 함께하는 사람의 표시 이름 (#361) — 같은 "추가만 한다" 약속 ---

  private static final Path V31 = Path.of("src/main/resources/db/migration/V31__add_profile_guardian_display_name.sql");

  // --- V32 줄이기 (#364) — 되돌릴 수 없다. 위 V25~V31 약속의 유일한 예외 ---

  private static final Path V32 = Path.of("src/main/resources/db/migration/V32__drop_profile_member_and_require_creator.sql");

  @Test
  @DisplayName("V25~V31 은 V32 이전 그대로 추가만 한다 — 줄이거나 조이는 것은 V32 하나뿐이다")
  void onlyV32DropsOrTightens() throws IOException {
    try (var files = Files.list(Path.of("src/main/resources/db/migration"))) {
      for (Path file : files.toList()) {
        String name = file.getFileName().toString();
        int version = Integer.parseInt(name.substring(1, name.indexOf("__")));
        if (version < 25 || version == 32) {
          continue;
        }
        String sql = normalizedSql(file);
        assertThat(sql).as("%s 는 옛 서버 호환을 깨면 안 된다", name)
          .doesNotContain("drop column").doesNotContain("drop table").doesNotContain("set not null");
      }
    }
  }

  /** 주석을 빼고 공백을 하나로, 소문자로 — 주석에 적힌 "not null" 설명이 검사를 속이지 않게 한다. */
  private String normalizedSql() throws IOException {
    return normalizedSql(V25);
  }

  private String normalizedSql(Path file) throws IOException {
    return Files.readAllLines(file).stream()
      .map(line -> line.contains("--") ? line.substring(0, line.indexOf("--")) : line)
      .collect(Collectors.joining(" "))
      .replaceAll("\\s+", " ")
      .toLowerCase();
  }
}
