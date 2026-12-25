package com.chuseok22.elumserver.member.application.controller;

import com.chuseok22.elumserver.member.application.dto.response.FamilyTimeZoneResponse;
import com.chuseok22.elumserver.member.application.dto.request.FamilyTimeZoneRequest;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorResponse;
import com.chuseok22.elumserver.member.application.dto.request.GuardianNicknameUpdateRequest;
import com.chuseok22.elumserver.member.application.dto.request.MemberCharacterUpdateRequest;
import com.chuseok22.elumserver.member.application.dto.request.MemberConsentRequest;
import com.chuseok22.elumserver.member.application.dto.request.MemberImageStyleUpdateRequest;
import com.chuseok22.elumserver.member.application.dto.request.MemberNicknameUpdateRequest;
import com.chuseok22.elumserver.member.application.dto.request.MemberSupportGoalsUpdateRequest;
import com.chuseok22.elumserver.member.application.dto.request.OnboardingCompleteRequest;
import com.chuseok22.elumserver.member.application.dto.response.MemberConsentResponse;
import com.chuseok22.elumserver.member.application.dto.response.MemberResponse;
import com.chuseok22.elumserver.member.application.dto.response.TalkRulesAgreementResponse;
import com.chuseok22.elumserver.member.application.service.Caller;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.enums.ParameterIn;
import io.swagger.v3.oas.annotations.media.Content;
import io.swagger.v3.oas.annotations.media.ExampleObject;
import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;

@Tag(
  name = "Member",
  description = "보호자 회원 정보 조회/온보딩(닉네임·도움 목표) API. 모든 엔드포인트는 accessToken(Bearer) 인증이 필요합니다."
)
public interface MemberControllerDocs {

  @Operation(
    summary = "내 정보 조회",
    description = """
      JWT로 인증된 보호자 본인의 정보를 조회합니다.

      **처리 로직**
      1. Authorization 헤더의 accessToken에서 회원 ID(subject)를 추출합니다.
      2. 해당 ID로 회원을 조회해 반환합니다.
      3. 토큰이 없거나 형식이 잘못됐거나 서명이 유효하지 않거나 만료된 경우 401을 반환합니다.
      4. 토큰은 유효하지만 대상 회원이 존재하지 않으면 404를 반환합니다(정상 흐름에서는 거의 발생하지 않는 예외 케이스입니다).
      5. `profiles`에 연결된 이룸이를 먼저 연결된 차례로 담습니다. `X-Profile-Id`로 이룸이를 짚으면 위 당사자 항목이 그 이룸이가 됩니다.

      **사용 방법**
      - Swagger UI에서 테스트하려면 우측 상단 Authorize 버튼에 로그인 API로 발급받은 accessToken을 입력하세요.
      - 실제 요청 시에는 `Authorization: Bearer {accessToken}` 헤더를 직접 담아 보내면 됩니다.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "조회 성공",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "401",
      description = "accessToken이 없거나 유효하지 않은 경우 (형식 오류, 서명 불일치, 만료 포함)",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"INVALID_TOKEN\",\"errorMessage\":\"유효하지 않은 토큰이에요.\"}"
        )
      )
    ),
    @ApiResponse(
      responseCode = "404",
      description = "토큰은 유효하지만 대상 회원을 찾을 수 없는 경우",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"MEMBER_NOT_FOUND\",\"errorMessage\":\"존재하지 않는 회원이에요.\"}"
        )
      )
    )
  })
  ResponseEntity<MemberResponse> getMyInfo(
    Authentication authentication,
    @Parameter(in = ParameterIn.HEADER, name = Caller.PROFILE_HEADER, description = Caller.PROFILE_HEADER_DESCRIPTION) String profileId
  );

  @Operation(
    summary = "가족 시간대 알리기",
    description = """
      일과의 "오늘"이 바뀌는 자정을 정합니다 (#1744). 앱이 켜질 때 이 휴대폰의 시간대를 보냅니다.

      - 보호자 휴대폰이 보낸 값만 저장합니다. 이룸이 휴대폰은 새 앱이라는 표시만 남깁니다.
      - 모든 보호자와 연결된 이룸이 휴대폰이 새 앱일 때만 그 값을 씁니다. 아니면 `Asia/Seoul` 입니다.
      - 새 앱은 요청마다 `X-Elum-Time-Zone-Aware` 헤더를 싣습니다. 오늘·지난 일과 조회에서 헤더가 없으면 옛 앱으로 봅니다.
      - 응답은 지금 적용 중인 시간대입니다. 지역 이름이 아니면 `400 INVALID_INPUT_VALUE`.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  ResponseEntity<FamilyTimeZoneResponse> reportTimeZone(
    Authentication authentication,
    @Parameter(in = ParameterIn.HEADER, name = Caller.PROFILE_HEADER, description = Caller.PROFILE_HEADER_DESCRIPTION) String profileId,
    FamilyTimeZoneRequest request
  );

  @Operation(
    summary = "새 이룸이 만들기",
    description = """
      내 몫의 새 이룸이(이름·캐릭터가 빈 상태)를 만듭니다 (#361·#362). 이룸이는 가입 때만 생겼기 때문에, 마지막 이룸이에서
      나간 보호자가 이름을 저장하면 `404 PROFILE_NOT_FOUND` 로 막혔습니다. 이 호출 뒤에 닉네임·캐릭터·도움 목표 저장 API 로 채웁니다.

      **멱등입니다.** 이미 연결된 이룸이가 있으면 아무것도 만들지 않고 지금 상태를 그대로 돌려줍니다(200). 재시도나 두 기기의
      동시 호출이 이룸이를 둘로 만들지 않습니다. 새로 만들었는지는 응답의 `profiles` 로 확인합니다.

      **앱 계약**
      - `GET /api/member/me` 의 `profiles` 가 비어 있고 이룸이를 등록하려 할 때 이 API 를 먼저 부릅니다.
      - 응답은 `/api/member/me` 와 같은 모양이고, 새 이룸이가 당사자 항목(nickname·character)이자 `profiles[0]` 입니다.
      - 그 뒤 `X-Profile-Id` 없이 부르는 저장 API 는 이 이룸이에 적용됩니다.
      - 이룸이 수 상한은 두지 않습니다. 초대 코드로 합류한 이룸이는 이미 있는 것이라 여기서 만들지 않습니다.

      이룸이 휴대폰 토큰은 403(`DEVICE_LINK_FORBIDDEN_FOR_ELUMI`)입니다.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "만들었거나, 이미 있어 그대로 돌려줌",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "403",
      description = "이룸이 휴대폰 토큰",
      content = @Content(schema = @Schema(implementation = ErrorResponse.class))
    )
  })
  ResponseEntity<MemberResponse> createProfile(Authentication authentication);

  @Operation(
    summary = "온보딩 완료 (한 번에 저장)",
    description = """
      온보딩에서 받은 이룸이 정보와 예시 일과 분류를 **한 트랜잭션으로** 저장합니다.

      **처리 순서**
      1. 연결된 이룸이가 없으면 새로 만듭니다 (`POST /api/member/profile` 과 같음, 멱등).
      2. 그 이룸이(가장 먼저 연결된 이룸이)에 호칭, 도움 목표, 캐릭터, 그림 방식을 저장합니다.
      3. `exampleCategories` 가 있으면 예시 일과를 만듭니다. 모르는 분류 코드는 빼고, 이미 만든 이룸이면 건너뜁니다.
      4. 저장된 내 정보를 `/api/member/me` 와 같은 모양으로 돌려줍니다.

      **`X-Profile-Id` 헤더를 보지 않습니다.** 탈퇴 후 재가입처럼 앱에 지워진 이룸이 id 가 남아 있어도 403 이나 일부만 저장되는 일이 없습니다.
      하나라도 실패하면 전부 되돌립니다. 이룸이 휴대폰 토큰은 403(`DEVICE_LINK_FORBIDDEN_FOR_ELUMI`), 호칭이 비면 400 입니다.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "저장 완료",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "400",
      description = "호칭 없음",
      content = @Content(schema = @Schema(implementation = ErrorResponse.class))
    ),
    @ApiResponse(
      responseCode = "403",
      description = "이룸이 휴대폰 토큰",
      content = @Content(schema = @Schema(implementation = ErrorResponse.class))
    )
  })
  ResponseEntity<MemberResponse> completeOnboarding(Authentication authentication, OnboardingCompleteRequest request);

  @Operation(
    summary = "보호자 닉네임 변경",
    description = """
      보호자 본인 닉네임을 바꿉니다 (이룸이 호칭은 `PATCH /api/member/nickname`).
      - 2~16자, 한글·영문·숫자·하이픈. 앞뒤 공백은 지우고 저장합니다.
      - 욕설·사칭 이름은 이유를 알리지 않고 `NICKNAME_NOT_ALLOWED` 로 거절합니다.
      - 7일에 한 번 바꿀 수 있습니다(첫 변경은 제한 없음). 다음 가능 시각은 응답 `account.nicknameChangeableAt`.
      - 지금 닉네임과 같으면 아무것도 바꾸지 않고 200 입니다.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "변경 완료 (내 정보와 같은 모양)",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "400",
      description = "형식 오류",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(value = "{\"errorCode\":\"NICKNAME_INVALID_FORMAT\",\"errorMessage\":\"닉네임은 한글, 영문, 숫자, 하이픈으로 2~16자까지 쓸 수 있어요.\"}")
      )
    ),
    @ApiResponse(
      responseCode = "409",
      description = "다른 보호자가 사용 중",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(value = "{\"errorCode\":\"NICKNAME_DUPLICATED\",\"errorMessage\":\"다른 보호자가 이미 쓰고 있어요. 다른 이름을 적어 주세요.\"}")
      )
    ),
    @ApiResponse(
      responseCode = "429",
      description = "7일 안에 다시 변경",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(value = "{\"errorCode\":\"NICKNAME_CHANGE_TOO_SOON\",\"errorMessage\":\"닉네임은 7일에 한 번 바꿀 수 있어요.\"}")
      )
    )
  })
  ResponseEntity<MemberResponse> updateGuardianNickname(
    Authentication authentication,
    @Parameter(in = ParameterIn.HEADER, name = Caller.PROFILE_HEADER, description = Caller.PROFILE_HEADER_DESCRIPTION) String profileId,
    GuardianNicknameUpdateRequest request
  );

  @Operation(
    summary = "아이 호칭 설정",
    description = "보호자가 아이를 부를 호칭(별명)을 저장합니다. 이후 AI 카드 생성 프롬프트와 응답에 반영됩니다."
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "저장 성공",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "400",
      description = "nickname 누락",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"INVALID_INPUT_VALUE\",\"errorMessage\":\"nickname: nickname은 필수입니다.\"}"
        )
      )
    )
  })
  ResponseEntity<MemberResponse> updateNickname(
    Authentication authentication,
    @Parameter(in = ParameterIn.HEADER, name = Caller.PROFILE_HEADER, description = Caller.PROFILE_HEADER_DESCRIPTION) String profileId,
    MemberNicknameUpdateRequest request
  );

  @Operation(
    summary = "도움 목표 설정",
    description = """
      보호자가 선택한 도움 목표를 저장합니다. 기존 선택을 전체 교체하며, 빈 배열을 보내면 전부 해제됩니다.
      저장된 값은 AI 카드 생성 시 준비물 질문 여부와 카드 작성 방식에 반영됩니다.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "저장 성공",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "400",
      description = "supportGoals 누락 또는 잘못된 값",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"INVALID_INPUT_VALUE\",\"errorMessage\":\"입력한 내용이 올바르지 않아요.\"}"
        )
      )
    )
  })
  ResponseEntity<MemberResponse> updateSupportGoals(
    Authentication authentication,
    @Parameter(in = ParameterIn.HEADER, name = Caller.PROFILE_HEADER, description = Caller.PROFILE_HEADER_DESCRIPTION) String profileId,
    MemberSupportGoalsUpdateRequest request
  );

  @Operation(
    summary = "캐릭터 설정",
    description = """
      보호자가 아이를 위해 선택한 캐릭터(루루/포포)를 저장합니다.
      저장된 값은 이후 일과 단계별 이미지 생성 시 캐릭터 참조 이미지로 사용됩니다.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "저장 성공",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "400",
      description = "character 값이 LULU/POPO가 아닌 잘못된 값인 경우",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"INVALID_INPUT_VALUE\",\"errorMessage\":\"입력한 내용이 올바르지 않아요.\"}"
        )
      )
    )
  })
  ResponseEntity<MemberResponse> updateCharacter(
    Authentication authentication,
    @Parameter(in = ParameterIn.HEADER, name = Caller.PROFILE_HEADER, description = Caller.PROFILE_HEADER_DESCRIPTION) String profileId,
    MemberCharacterUpdateRequest request
  );

  @Operation(
    summary = "카드 그림 방식 설정",
    description = """
      이룸이의 카드 그림 방식을 저장합니다 (#457). 캐릭터 설정과 같은 권한(보호자, 이룸이 휴대폰은 거절)입니다.

      | imageStyle | 동작 |
      |---|---|
      | EMOJI | 이모지 그림 (Free). AI 그림을 만들지 않고 카드 pictogramId 에 이모지 id(emoji_ 로 시작)를 담습니다. 카드 추가 응답의 imageSkippedReason 은 IMAGE_STYLE_PHOTO_ONLY 입니다 (#1149) |
      | PHOTO_ONLY | 그림 기호 (Free). AI 그림을 만들지 않습니다(카드 글은 AI 가 만듭니다). 카드 imagePath 는 null 이며 그림 몫 크레딧을 청구하지 않습니다. 카드 추가 응답의 imageSkippedReason 에 IMAGE_STYLE_PHOTO_ONLY 가 담깁니다 |
      | CARTOON | 캐릭터 만화 그림 (Pro). 값이 없을 때의 기본값 |
      | REALISTIC | 캐릭터 없이 물건·장소를 사진처럼 그립니다 (Pro) |
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "200",
      description = "저장 성공",
      content = @Content(schema = @Schema(implementation = MemberResponse.class))
    ),
    @ApiResponse(
      responseCode = "400",
      description = "imageStyle 이 비었거나 EMOJI/PHOTO_ONLY/CARTOON/REALISTIC 가 아닌 값인 경우",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"INVALID_INPUT_VALUE\",\"errorMessage\":\"입력한 내용이 올바르지 않아요.\"}"
        )
      )
    )
  })
  ResponseEntity<MemberResponse> updateImageStyle(
    Authentication authentication,
    @Parameter(in = ParameterIn.HEADER, name = Caller.PROFILE_HEADER, description = Caller.PROFILE_HEADER_DESCRIPTION) String profileId,
    MemberImageStyleUpdateRequest request
  );

  @Operation(
    summary = "회원 탈퇴",
    description = """
      JWT로 인증된 보호자 본인의 계정을 탈퇴 처리합니다. 계정 행은 지우지 않고 WITHDRAWN 으로 보관합니다(#372).

      **처리 로직**
      1. Authorization 헤더의 accessToken에서 회원 ID(subject)를 추출합니다.
      2. 연결된 이룸이마다 "나가기"를 합니다(다중 보호자 #360) — 이 사람이 만든 일과(단계 포함, 임시저장 포함)·
         이 사람이 붙인 이룸이 휴대폰 연결과 세션·관계를 지웁니다. 혼자 돌보던 이룸이는 이룸이 정보까지 지우고,
         다른 보호자와 함께 돌보던 이룸이와 그들의 일과·별은 남깁니다.
      3. 세션·이룸이 휴대폰 연결·구독을 지우고, 재가입을 알아볼 최소한(계정 식별값·비밀번호 변환값·동의 기록·
         AI 이용 기록)만 보관 기간 동안 남깁니다. 보관 기간이 지나면 완전히 지웁니다.
      4. 이미 발급된 accessToken도 즉시 막습니다(tokenInvalidBefore).
      5. 모두 한 트랜잭션입니다. 중간에 실패하면 전부 되돌리고 계정은 그대로입니다.

      **사용 방법**
      - Swagger UI에서 테스트하려면 우측 상단 Authorize 버튼에 로그인 API로 발급받은 accessToken을 입력하세요.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(
      responseCode = "204",
      description = "탈퇴 성공(본문 없음)"
    ),
    @ApiResponse(
      responseCode = "401",
      description = "accessToken이 없거나 유효하지 않은 경우 (형식 오류, 서명 불일치, 만료 포함)",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"INVALID_TOKEN\",\"errorMessage\":\"유효하지 않은 토큰이에요.\"}"
        )
      )
    ),
    @ApiResponse(
      responseCode = "404",
      description = "토큰은 유효하지만 대상 회원을 찾을 수 없는 경우",
      content = @Content(
        schema = @Schema(implementation = ErrorResponse.class),
        examples = @ExampleObject(
          value = "{\"errorCode\":\"MEMBER_NOT_FOUND\",\"errorMessage\":\"존재하지 않는 회원이에요.\"}"
        )
      )
    )
  })
  ResponseEntity<Void> withdraw(Authentication authentication);

  @Operation(
    summary = "약관 동의 상태 조회",
    description = """
      현재 계정의 약관 동의 상태를 반환합니다.

      `requiredCompleted`가 false면 앱은 서비스 진입 전에 동의 화면을 띄워야 합니다.
      """
  )
  ResponseEntity<MemberConsentResponse> getConsents(Authentication authentication);

  @Operation(
    summary = "약관 동의",
    description = """
      약관 동의를 기록합니다. 항목을 하나로 뭉치지 않고 **따로** 받습니다.

      **필수 항목** — 하나라도 false면 400을 반환합니다.
      - `termsAgreed` 서비스 이용약관
      - `privacyAgreed` 개인정보 수집·이용
      - `overseasTransferAgreed` 개인정보 국외 이전 (카드 생성 시 Google로 전달)
      - `guardianConfirmed` 만 14세 이상이며 아이의 법정대리인임을 확인

      **선택 항목**
      - `marketingAgreed` 서비스 소식 수신. 거부해도 서비스를 이용할 수 있으며,
        거부 의사도 그대로 저장합니다.

      동의 시각이 함께 기록됩니다. 약관을 개정하면 `consentVersion`으로 재동의 대상을 가립니다.
      """
  )
  ResponseEntity<MemberConsentResponse> agreeConsents(
    Authentication authentication, MemberConsentRequest request);

  @Operation(
    summary = "이야기 이용 규칙 동의",
    description = """
      이야기 이용 규칙에 동의했다고 기록합니다. 이미 동의했으면 처음 시각을 그대로 두고 204 로 답합니다.
      동의하지 않으면 이야기 올리기가 403 `TALK_RULES_NOT_AGREED` 입니다.
      """
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(responseCode = "204", description = "동의 기록 완료"),
    @ApiResponse(responseCode = "401", description = "accessToken이 없거나 유효하지 않음",
      content = @Content(schema = @Schema(implementation = ErrorResponse.class))),
    @ApiResponse(responseCode = "404", description = "회원 없음(MEMBER_NOT_FOUND)",
      content = @Content(schema = @Schema(implementation = ErrorResponse.class)))
  })
  ResponseEntity<Void> agreeTalkRules(Authentication authentication);

  @Operation(
    summary = "이야기 이용 규칙 동의 여부 조회",
    description = "이야기 이용 규칙에 동의했는지 `{ \"hasAgreed\": bool }` 로 돌려줍니다. 앱은 false 면 규칙 화면을 먼저 보여줍니다."
  )
  @SecurityRequirement(name = "bearerAuth")
  @ApiResponses({
    @ApiResponse(responseCode = "200", description = "조회 성공",
      content = @Content(schema = @Schema(implementation = TalkRulesAgreementResponse.class))),
    @ApiResponse(responseCode = "401", description = "accessToken이 없거나 유효하지 않음",
      content = @Content(schema = @Schema(implementation = ErrorResponse.class))),
    @ApiResponse(responseCode = "404", description = "회원 없음(MEMBER_NOT_FOUND)",
      content = @Content(schema = @Schema(implementation = ErrorResponse.class)))
  })
  ResponseEntity<TalkRulesAgreementResponse> getTalkRulesAgreement(Authentication authentication);
}
