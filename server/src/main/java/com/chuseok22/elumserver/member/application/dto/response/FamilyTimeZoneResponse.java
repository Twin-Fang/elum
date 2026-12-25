package com.chuseok22.elumserver.member.application.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;

public record FamilyTimeZoneResponse(
  @Schema(description = "이 가족이 쓰는 시간대. 보낸 값과 다를 수 있음", example = "Asia/Seoul") String timeZone
) {

}
