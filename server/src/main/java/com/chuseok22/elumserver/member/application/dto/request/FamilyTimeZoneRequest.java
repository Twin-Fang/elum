package com.chuseok22.elumserver.member.application.dto.request;

import io.swagger.v3.oas.annotations.media.Schema;

public record FamilyTimeZoneRequest(
  @Schema(description = "이 휴대폰의 시간대 (IANA 지역 이름)", example = "America/Los_Angeles") String timeZone
) {

}
