package com.chuseok22.elumserver.migration.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.infrastructure.properties.NoticeProperties;
import com.chuseok22.elumserver.common.infrastructure.properties.RoutineProperties;
import com.chuseok22.elumserver.common.infrastructure.properties.TalkProperties;
import com.chuseok22.elumserver.common.infrastructure.properties.TtsProperties;
import com.chuseok22.elumserver.migration.application.dto.response.MigrationFileListResponse;
import com.chuseok22.elumserver.migration.core.MigrationFileArea;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

/**
 * 이전 파일 내보내기: 목록 해시, 꺼짐 404, 경로 이탈·링크 거부 (#1053)
 * 깨지면: 그림이 덜 옮겨지거나, 관리자 API 로 저장 폴더 밖 파일이 읽힌다
 */
class MigrationFileExportServiceTest {

  // "abc" 의 SHA-256
  private static final String SHA256_OF_ABC = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad";

  @TempDir
  Path tempDir;

  private Path routineImagesRoot;
  private SystemConfigService systemConfigService;
  private MigrationFileExportService service;

  @BeforeEach
  void setUp() throws IOException {
    routineImagesRoot = Files.createDirectories(tempDir.resolve("routine-images"));
    systemConfigService = mock(SystemConfigService.class);
    when(systemConfigService.getBoolean(ConfigKey.MIGRATION_FILE_EXPORT_ENABLED)).thenReturn(true);
    service = new MigrationFileExportService(
      systemConfigService,
      new RoutineProperties(routineImagesRoot.toString()),
      new TalkProperties(tempDir.resolve("talk-images").toString(), null),
      new NoticeProperties(tempDir.resolve("notice-images").toString()),
      new TtsProperties(true, tempDir.resolve("routine-speech").toString())
    );
  }

  @Test
  @DisplayName("다운로드: ../ 로 폴더 밖을 가리키면 거부")
  void download_rejectsParentTraversal() throws IOException {
    Files.writeString(tempDir.resolve("secret.txt"), "secret");

    assertThatThrownBy(() -> service.resolveForDownload(MigrationFileArea.ROUTINE_IMAGES, "../secret.txt"))
      .isInstanceOf(CustomException.class).extracting("errorCode").isEqualTo(ErrorCode.INVALID_MIGRATION_FILE_PATH);
  }
}
