package com.chuseok22.elumserver.systemconfig.core;

import java.util.List;
import lombok.Getter;

// 동적으로 수정 가능한 시스템 설정의 전체 목록. 새 설정이 필요하면 여기에 키를 추가하면
// SystemConfigInitializer가 기본값을 시딩하고 관리자 화면에 자동으로 노출된다.
// 모델명 3종의 defaultValue는 코드 기본값이며, 배포 환경(yml)에 값이 있으면
// SystemConfigService.defaultValueFor()가 그 값을 우선한다.
@Getter
public enum ConfigKey {

  GEMINI_TEXT_MODEL(
    ConfigGroup.GEMINI_TEXT, "텍스트 모델",
    "루틴 생성과 추가 질문 생성에 사용하는 Gemini 모델명",
    ConfigValueType.STRING, List.of(), "gemini-2.5-flash"
  ),
  GEMINI_TEXT_TEMPERATURE(
    ConfigGroup.GEMINI_TEXT, "temperature",
    "텍스트 생성 무작위성 (0=결정적, 최대 2)",
    ConfigValueType.DECIMAL, List.of(), "0"
  ),
  // Gemini 2.5 계열은 답하기 전에 "생각"하고 그 토큰을 출력 단가로 청구한다.
  // 기본값 UNSET 은 요청에 thinkingConfig 를 싣지 않는다 — 배포만으로는 지금 동작 그대로다.
  // 값이 모델에 맞지 않아 400 이 나도 다시 부르지 않는다(호출이 두 배가 된다). 일과 만들기 실패로
  // 안내되므로 관리자가 되돌린다. 선택지로만 두는 이유 — 자유 입력이면 모델마다 다른 허용 범위를
  // 화면에서 검증할 수 없다.
  GEMINI_TEXT_THINKING_BUDGET(
    ConfigGroup.GEMINI_TEXT, "생각 토큰 상한 (thinkingBudget)",
    "UNSET 이면 보내지 않는다(모델 기본값 · 지금까지와 같다). 0 이면 생각을 끈다 — gemini-2.5-flash · "
      + "2.5-flash-lite 는 받지만 gemini-2.5-pro 는 끌 수 없어 400 이 난다. -1 은 모델이 정한다(동적). "
      + "gemini-flash-latest 같은 별칭은 가리키는 모델이 바뀔 수 있으니 바꾼 뒤 관리자 프롬프트 시험으로 "
      + "한 번 확인한다. 400 이 나면 다시 부르지 않고 일과 만들기 실패로 안내된다. 번역 호출에도 같이 걸린다",
    ConfigValueType.SELECT, List.of("UNSET", "0", "-1", "512", "1024", "2048"), "UNSET"
  ),
  GEMINI_IMAGE_MODEL(
    ConfigGroup.GEMINI_IMAGE, "이미지 모델",
    "루틴 단계 삽화 생성에 사용하는 Gemini 이미지 모델명",
    ConfigValueType.STRING, List.of(), "gemini-2.5-flash-image"
  ),
  GEMINI_IMAGE_ASPECT_RATIO(
    ConfigGroup.GEMINI_IMAGE, "이미지 비율",
    "생성 이미지의 가로세로 비율 (클라이언트 카드 영역은 4:3에 가장 가깝다)",
    ConfigValueType.SELECT, List.of("1:1", "4:3", "3:4", "16:9", "9:16"), "4:3"
  ),
  PRICE_GEMINI_TEXT_INPUT_PER_1M(
    ConfigGroup.PRICING, "텍스트 입력 단가 (USD/1M 토큰)",
    "Gemini 텍스트 입력 토큰 100만 개당 요금. AI 호출 비용 추정에 사용",
    ConfigValueType.DECIMAL, List.of(), "0.30"
  ),
  PRICE_GEMINI_TEXT_OUTPUT_PER_1M(
    ConfigGroup.PRICING, "텍스트 출력 단가 (USD/1M 토큰)",
    "Gemini 텍스트 출력 토큰 100만 개당 요금. AI 호출 비용 추정에 사용. "
      + "2026-09-24 배포부터 생각(thinking) 토큰도 출력으로 세어 합계가 전보다 커 보일 수 있다 (#375)",
    ConfigValueType.DECIMAL, List.of(), "2.50"
  ),
  PRICE_GEMINI_IMAGE_PER_IMAGE(
    ConfigGroup.PRICING, "이미지 생성 단가 (USD/장)",
    "Gemini 이미지 1장 생성 요금. AI 호출 비용 추정에 사용",
    ConfigValueType.DECIMAL, List.of(), "0.039"
  ),

  // --- 이미지 생성 제공자 ---
  //
  // 카드 삽화가 AI 비용의 99%다. 제공자를 바꿀 수 있어야 원가를 줄일 수 있고,
  // 그러려면 모델명뿐 아니라 API 키도 화면에서 넣을 수 있어야 한다. 키는 암호화해
  // 저장한다(SECRET).

  IMAGE_PROVIDER_SELECTED(
    ConfigGroup.IMAGE_PROVIDER, "사용할 제공자",
    "카드 삽화를 생성할 제공자. 키가 없는 제공자는 고를 수 없다. CLOUDFLARE·FLUX 가 실패하면 그 카드만 OpenAI 로 그린다",
    ConfigValueType.SELECT, List.of("GEMINI", "OPENAI", "FLUX", "CLOUDFLARE"), "CLOUDFLARE"
  ),
  OPENAI_API_KEY(
    ConfigGroup.IMAGE_PROVIDER, "OpenAI API 키",
    "암호화해 저장한다. 저장 후에는 다시 볼 수 없고 새 값으로 덮어쓰기만 된다",
    ConfigValueType.SECRET, List.of(), ""
  ),
  OPENAI_IMAGE_MODEL(
    ConfigGroup.IMAGE_PROVIDER, "OpenAI 이미지 모델",
    "예: gpt-image-1-mini",
    ConfigValueType.STRING, List.of(), "gpt-image-1-mini"
  ),
  OPENAI_IMAGE_QUALITY(
    ConfigGroup.IMAGE_PROVIDER, "OpenAI 이미지 품질",
    "낮출수록 싸다",
    ConfigValueType.SELECT, List.of("low", "medium", "high"), "low"
  ),
  FLUX_API_KEY(
    ConfigGroup.IMAGE_PROVIDER, "FLUX(fal.ai) API 키",
    "암호화해 저장한다. 저장 후에는 다시 볼 수 없고 새 값으로 덮어쓰기만 된다",
    ConfigValueType.SECRET, List.of(), ""
  ),
  FLUX_IMAGE_MODEL(
    ConfigGroup.IMAGE_PROVIDER, "FLUX 모델",
    "fal.ai 모델 경로. 예: fal-ai/flux/schnell",
    ConfigValueType.STRING, List.of(), "fal-ai/flux/schnell"
  ),
  // Cloudflare Workers AI (#1258): 하루 10,000 neurons 무료(00:00 UTC 초기화), 넘으면 4006 으로 거절 > OpenAI
  CLOUDFLARE_ACCOUNT_ID(
    ConfigGroup.IMAGE_PROVIDER, "Cloudflare 계정 ID",
    "dash.cloudflare.com 주소의 32자리 계정 ID",
    ConfigValueType.STRING, List.of(), ""
  ),
  CLOUDFLARE_API_TOKEN(
    ConfigGroup.IMAGE_PROVIDER, "Cloudflare API 토큰",
    "Workers AI 권한만 준 토큰. 암호화해 저장한다. 저장 후에는 다시 볼 수 없고 새 값으로 덮어쓰기만 된다",
    ConfigValueType.SECRET, List.of(), ""
  ),
  CLOUDFLARE_IMAGE_MODEL(
    ConfigGroup.IMAGE_PROVIDER, "Cloudflare 그림 모델",
    "Workers AI 모델 ID. 예: @cf/black-forest-labs/flux-2-klein-4b",
    ConfigValueType.STRING, List.of(), "@cf/black-forest-labs/flux-2-klein-4b"
  ),
  // OpenAI·Gemini 그림 지시문 언어. 운영 DB 프롬프트는 배포로 바뀌지 않으므로 전환도
  // 관리자 화면에서 한다. 기본값 KO 는 지금 동작 그대로다.
  IMAGE_PROMPT_LANGUAGE(
    ConfigGroup.IMAGE_PROVIDER, "그림 지시문 언어",
    "OpenAI·Gemini 그림에 쓸 지시문. EN 이면 '그림 지시문 (영어 · OpenAI/Gemini)' 프롬프트와 캐릭터 "
      + "영어 생김새를 쓴다 — 입력 토큰이 약 1/3 이라 OpenAI 그림 한 장이 약 22% 싸진다. 바꾸기 전에 "
      + "같은 카드를 두 언어로 그려 비교한다. 그림에 글자가 찍히면 KO 로 되돌린다(배포 불필요). "
      + "FLUX 는 이 값과 무관하게 전용 영어 지시문을 쓴다",
    ConfigValueType.SELECT, List.of("KO", "EN"), "KO"
  ),
  // --- 텍스트 생성 제공자 ---
  //
  // 이미지와 같은 이유로 제공자를 화면에서 고른다. 다만 무게가 다르다 — OpenAI가
  // 텍스트 모델에만 무료 토큰을 주는데 영구 보장이 아니라, 끊기는 날 즉시 되돌릴
  // 수단이 필요하다. API 키는 이미지와 같은 OPENAI_API_KEY를 함께 쓴다.
  TEXT_PROVIDER_SELECTED(
    ConfigGroup.TEXT_PROVIDER, "사용할 제공자",
    "일과·추가 질문 텍스트를 생성할 첫 제공자. 키가 없는 제공자는 고를 수 없다. "
      + "실패하면 '실패 시 다음 제공자' 순서대로 넘어간다 (#1083)",
    ConfigValueType.SELECT, List.of("GEMINI", "OPENAI", "CLAUDE"), "GEMINI"
  ),
  // 첫 제공자 실패 시 이어서 쓸 제공자 순서 (#1083). 비우면 지금처럼 첫 제공자 하나만 쓴다.
  // 허용 이름은 TEXT_PROVIDER_SELECTED 의 선택지 한 곳에서 읽는다.
  TEXT_PROVIDER_FALLBACKS(
    ConfigGroup.TEXT_PROVIDER, "실패 시 다음 제공자",
    "첫 제공자가 오류·시간 초과·크레딧 소진·형식이 틀린 응답이면 같은 요청을 이 순서로 다시 보낸다. "
      + "쉼표로 나눈 제공자 이름 (예: GEMINI,OPENAI). 비우면 첫 제공자 하나만 쓴다. "
      + "키가 없는 제공자는 건너뛴다. 관리자 화면 'AI 제공자 전환' 의 순서 편집으로 바꾸는 것을 권한다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.TEXT_PROVIDER_LIST
  ),
  OPENAI_TEXT_MODEL(
    ConfigGroup.TEXT_PROVIDER, "OpenAI 텍스트 모델",
    "예: gpt-4.1-mini. nano급은 한국어 문장이 깨져 권장하지 않는다",
    ConfigValueType.STRING, List.of(), "gpt-4.1-mini"
  ),
  // Claude 키는 여러 개를 우선순위대로 둔다 (#1083). 값은 JSON 배열 하나를 통째로 암호화:
  // [{"id":"…","nickname":"회사 키","apiKey":"sk-ant-…","enabled":true}, …] — 배열 순서가 우선순위
  CLAUDE_API_KEYS(
    ConfigGroup.TEXT_PROVIDER, "Claude API 키 목록",
    "암호화해 저장한다. 키마다 별명·우선순위·사용 여부를 둔다. 1번 키를 쓰다가 오류·한도·크레딧 소진이면 "
      + "다음 키로 넘어가고, 실패한 키는 5분 동안 뒤로 미룬다. 'AI 제공자 전환'의 Claude 키 카드에서 "
      + "추가·삭제·순서를 바꾼다(저장한 키는 다시 볼 수 없고 끝 4자리만 보인다)",
    ConfigValueType.SECRET, List.of(), "", ConfigFormat.CLAUDE_KEY_LIST
  ),
  CLAUDE_TEXT_MODEL(
    ConfigGroup.TEXT_PROVIDER, "Claude 텍스트 모델",
    "예: claude-haiku-5-5. 바꾼 뒤 관리자 프롬프트 시험으로 한 번 확인한다",
    ConfigValueType.STRING, List.of(), "claude-haiku-5-5"
  ),
  // UNSET 은 요청에 effort 를 싣지 않는다(모델 기본값, Haiku 5.5 는 medium)
  CLAUDE_TEXT_EFFORT(
    ConfigGroup.TEXT_PROVIDER, "Claude 생각 정도 (effort)",
    "UNSET 이면 보내지 않는다(모델 기본값). low 일수록 빠르고 싸다. 생각 토큰은 출력 단가로 청구된다",
    ConfigValueType.SELECT, List.of("UNSET", "low", "medium", "high"), "UNSET"
  ),
  PRICE_OPENAI_IMAGE_PER_IMAGE(
    ConfigGroup.PRICING, "OpenAI 이미지 단가 (USD/장)",
    "OpenAI 이미지 1장 생성 요금. 비용 추정에 사용",
    ConfigValueType.DECIMAL, List.of(), "0.005"
  ),
  // 아래 두 값은 OpenAI 공식 단가표를 확인하지 못해 추정치로 둔다.
  // Usage 화면의 실제 청구액과 대조해 보정한다.
  PRICE_OPENAI_TEXT_INPUT_PER_1M(
    ConfigGroup.PRICING, "OpenAI 텍스트 입력 단가 (USD/1M 토큰)",
    "OpenAI 텍스트 입력 토큰 100만 개당 요금. 비용 추정에 사용",
    ConfigValueType.DECIMAL, List.of(), "0.40"
  ),
  PRICE_OPENAI_TEXT_OUTPUT_PER_1M(
    ConfigGroup.PRICING, "OpenAI 텍스트 출력 단가 (USD/1M 토큰)",
    "OpenAI 텍스트 출력 토큰 100만 개당 요금. 비용 추정에 사용",
    ConfigValueType.DECIMAL, List.of(), "1.60"
  ),
  // Claude Haiku 5.5 공식 단가 (platform.claude.com 가격표 2026-11-05 확인, 입력 10만 토큰 이하 요금).
  // 10만 초과 요청은 0.50/2.50 이라 낮게 잡힌다 — 이룸 요청은 1만 토큰 안팎이라 해당 없음
  PRICE_CLAUDE_TEXT_INPUT_PER_1M(
    ConfigGroup.PRICING, "Claude 텍스트 입력 단가 (USD/1M 토큰)",
    "Claude 텍스트 입력 토큰 100만 개당 요금. 비용 추정에 사용 (Haiku 5.5 기준값)",
    ConfigValueType.DECIMAL, List.of(), "0.10"
  ),
  PRICE_CLAUDE_TEXT_OUTPUT_PER_1M(
    ConfigGroup.PRICING, "Claude 텍스트 출력 단가 (USD/1M 토큰)",
    "Claude 텍스트 출력 토큰 100만 개당 요금. 생각 토큰도 출력으로 센다. 비용 추정에 사용 (Haiku 5.5 기준값)",
    ConfigValueType.DECIMAL, List.of(), "0.50"
  ),
  // 이미지도 토큰으로 과금된다. 장당 고정값만 두면 품질을 바꿔 출력 토큰이
  // 네 배가 되어도(low 272 → medium 1056) 기록된 비용은 그대로라 실제와 멀어진다.
  // 아래 두 값이 0이면 장당 고정값(PRICE_OPENAI_IMAGE_PER_IMAGE)으로 되돌아간다.
  //
  // 기본값은 실측 역산이다 — low 품질 1장이 출력 272토큰이고 장당 $0.005이므로
  // 100만 토큰당 약 $18.4. 공식 단가표를 확인하면 그 값으로 바꾼다.
  PRICE_OPENAI_IMAGE_INPUT_PER_1M(
    ConfigGroup.PRICING, "OpenAI 이미지 입력 단가 (USD/1M 토큰)",
    "프롬프트 텍스트 토큰 요금. 0이면 장당 고정 단가를 쓴다",
    ConfigValueType.DECIMAL, List.of(), "0"
  ),
  PRICE_OPENAI_IMAGE_OUTPUT_PER_1M(
    ConfigGroup.PRICING, "OpenAI 이미지 출력 단가 (USD/1M 토큰)",
    "생성 이미지 토큰 요금. 0이면 장당 고정 단가를 쓴다",
    ConfigValueType.DECIMAL, List.of(), "0"
  ),
  // fal 은 한 장을 최소 1MP 로 청구한다 — 640×544 도 1MP 값이었다.
  // 서버는 1MP 안(1024×864)으로 그리므로 장당 schnell 1MP 단가 그대로다. 운영 값은 이미 0.003.
  PRICE_FLUX_IMAGE_PER_IMAGE(
    ConfigGroup.PRICING, "FLUX 이미지 단가 (USD/장)",
    "FLUX 이미지 1장 생성 요금. 비용 추정에 사용. fal 은 1MP 미만도 1MP 로 청구한다 (schnell $0.003/MP)",
    ConfigValueType.DECIMAL, List.of(), "0.003"
  ),
  // klein-4b 실측(#1257): 크기와 무관하게 1장 104.2 neurons x $0.011/1,000
  PRICE_CLOUDFLARE_IMAGE_PER_IMAGE(
    ConfigGroup.PRICING, "Cloudflare 이미지 단가 (USD/장)",
    "Cloudflare 그림 1장 생성 요금. 비용 추정에 사용. 하루 10,000 neurons(약 95장)는 무료지만 유료 구간 단가로 잡는다",
    ConfigValueType.DECIMAL, List.of(), "0.0011462"
  ),
  // 관리자 화면 비용 원화 환산 전용. 청구·한도 계산에는 쓰지 않는다.
  USD_TO_KRW_RATE(
    ConfigGroup.PRICING, "원화 환산 환율 (원/USD)",
    "관리자 대시보드·AI 모니터링에서 추정 비용(USD)을 원화로 함께 보여 줄 때 쓰는 환율. 표시용이라 한도·크레딧 계산에는 영향 없다",
    ConfigValueType.DECIMAL, List.of(), "1400"
  ),

  // 탈퇴 계정 보관 기간.
  //
  // 탈퇴해도 방침 4조의 보관 항목(계정 식별값·AI 이용 기록·비밀번호 변환값·약관 동의 기록)을 이 기간만큼
  // 남긴다. 같은 계정으로 다시 가입해 무료 사용량을 0 부터 새로 받는 것을 막기 위해서다. 지나면 스케줄러가
  // 완전히 지운다. 설명 문구도 방침과 같은 항목을 말해야 한다.
  // 365(1년)로 둔다. 개인정보처리방침 4조가 "탈퇴일로부터 1년간 보관"이라고 약속하므로
  // 이 값을 바꾸려면 방침을 먼저 개정·고지해야 한다. WithdrawnRetentionMatchesPrivacyPolicyTest 가 둘을 묶는다.
  MEMBER_WITHDRAWN_RETENTION_DAYS(
    ConfigGroup.MEMBER, "탈퇴 계정 보관 일수",
    "탈퇴 뒤 계정 식별값(소셜 로그인 식별번호·서비스 아이디)·AI 이용 기록·비밀번호 변환값(아이디 가입)·약관 동의 기록을 남겨 두는 기간. 이 안에 같은 소셜 계정이나 같은 아이디와 비밀번호로 로그인하면 이전 계정을 빈 상태로 되살려 사용량을 잇고(약관 동의는 다시 받는다), 지나면 완전히 지운다. ⚠️ 개인정보처리방침 4조의 보관 기간(1년 = 365)과 같아야 한다 — 바꾸려면 방침을 먼저 개정하고 시행 7일 전에 알린다. 1~3650",
    ConfigValueType.INTEGER, List.of(), "365", 1, 3650
  ),

  // --- 플랜 한도 ---
  //
  // 무엇이 Free고 무엇이 Pro인지를 코드가 아니라 여기에 둔다. 가격 정책이 정해졌을 때
  // 배포 없이 관리자 화면에서 숫자만 바꾸기 위해서다.
  //
  // 수치 한도의 초기값은 전부 -1(무제한)이다. 구조만 넣고 지금 동작을 지금과 똑같게
  // 유지한다 — 실측 원가가 나오기 전에 숫자를 박으면 두 번 일한다.

  // 끄면 Free 새 일과·카드는 AI 그림 없이 픽토그램, 다시 그리기·그림 그리기는 거절 (이미 만든 그림은 그대로)
  // 끄면 그림 방식도 잠김: 캐릭터·사진 같은 그림 저장 403, 저장된 값은 그림 기호로 생성 (#1149)
  // 기본 true 유지: 운영은 결제 릴리스 날 관리자 화면에서 끔 (코드 기본값을 바꾸면 확인 없이 배포와 함께 잠김)
  FREE_AI_IMAGE_GENERATION(
    ConfigGroup.PLAN_FREE, "AI 맞춤 삽화",
    "Free에서 AI가 그린 맞춤 삽화를 쓸 수 있는지. 끄면 새 일과·카드는 픽토그램, 다시 그리기·그림 그리기는 막힌다 (이미 만든 그림은 그대로)",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  FREE_ADS_REMOVED(
    ConfigGroup.PLAN_FREE, "광고 제거",
    "Free에서 광고를 숨길지. 꺼두면 광고가 보인다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 하루 한도와 주간 한도는 둘 다 걸 수 있고, 먼저 닿는 쪽이 막는다.
  // 기간을 고르는 설정을 따로 두지 않는다 — 한쪽을 -1 로 두면 "하루만" / "주만" 이 된다.
  FREE_ROUTINE_CREATE_PER_DAY(
    ConfigGroup.PLAN_FREE, "하루 일과 생성 횟수",
    "Free가 하루(한국 시각 0시 시작)에 만들 수 있는 일과 수. 주당 횟수와 함께 걸면 먼저 닿는 쪽이 막는다. 크레딧이 켜져 있으면 '일과 생성 무료' 권한이 켜진 때만 센다. -1이면 무제한",
    ConfigValueType.INTEGER, List.of(), "-1"
  ),
  FREE_ROUTINE_CREATE_PER_WEEK(
    ConfigGroup.PLAN_FREE, "주당 일과 생성 횟수",
    "Free가 한 주(월요일 시작)에 만들 수 있는 일과 수. 크레딧이 켜져 있으면 '일과 생성 무료' 권한이 켜진 때만 센다. -1이면 무제한",
    ConfigValueType.INTEGER, List.of(), "-1"
  ),
  FREE_ROUTINE_MAX_COUNT(
    ConfigGroup.PLAN_FREE, "보유 일과 개수",
    "Free가 동시에 가질 수 있는 일과 수. -1이면 무제한",
    ConfigValueType.INTEGER, List.of(), "-1"
  ),
  FREE_CARD_EXPORT_WITHOUT_WATERMARK(
    ConfigGroup.PLAN_FREE, "카드 내보내기 워터마크 없음",
    "Free가 카드 이미지·인쇄물을 이룸 로고·워터마크 없이 받을 수 있는지. 꺼두면 워터마크가 들어간다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  FREE_CARD_EXPORT_ALL_THEMES(
    ConfigGroup.PLAN_FREE, "카드 내보내기 디자인 테마",
    "Free가 카드 내보내기에서 기본 말고 다른 디자인 테마를 고를 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  FREE_CARD_EXPORT_ALL_LAYOUTS(
    ConfigGroup.PLAN_FREE, "카드 내보내기 형태·배치",
    "Free가 카드 한 장씩 이미지 말고 일과 한 장 · 오려 쓰는 카드와 용지 방향 · 한 장에 몇 장 · 카드 크기를 고를 수 있는지. 끄면 카드 한 장씩만",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  FREE_WEEKLY_REPORT(
    ConfigGroup.PLAN_FREE, "주간 리포트",
    "Free가 이룸이의 한 주 요약(완료율·별·남은 카드)을 보고 한 장으로 보낼 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 주간 리포트 권한이 없는 회원에게 그 이룸이의 첫 주(마친 일과가 있는 가장 이른 주) 한 주만 보여 줌. 짝이 되는 Pro 키는 없음
  FREE_WEEKLY_REPORT_FIRST_WEEK_PREVIEW(
    ConfigGroup.PLAN_FREE, "주간 리포트 첫 주 미리 보기",
    "켜면 주간 리포트 권한이 없는 회원도 이룸이의 첫 주(마친 일과가 있는 가장 이른 주) 한 주의 리포트를 볼 수 있다. "
      + "다른 주는 그대로 잠긴다. 끄면 지금과 완전히 같다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  FREE_ROUTINE_SCHEDULE(
    ConfigGroup.PLAN_FREE, "요일별 반복 일과",
    "Free가 일과에 요일·시각을 정해 그날 자동으로 보내고 이룸이 기기에 알림을 보낼 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  FREE_GUARDIAN_VOICE(
    ConfigGroup.PLAN_FREE, "보호자 목소리 녹음",
    "Free가 카드마다 보호자 목소리를 녹음하고 이룸이 기기에서 그 녹음으로 읽어 줄 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  FREE_ROUTINE_MEMORY(
    ConfigGroup.PLAN_FREE, "AI 메모 (내가 고친 일과처럼 만들기)",
    "Free가 이룸이별 AI 메모와 고쳐 확정한 지난 일과 예시로 맞춤 일과를 받을 수 있는지. 켜면 메모 갱신 AI 호출 비용이 든다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  FREE_CARD_SPLIT(
    ConfigGroup.PLAN_FREE, "이 카드 더 쉽게 (카드 나누기)",
    "Free가 카드 한 장을 AI 가 2~3장으로 나눈 안을 받아 적용할 수 있는지. 켜면 글 AI 호출 비용이 든다 (크레딧 없음)",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 다시 그리기 무료: 켜면 IMAGE_REGENERATE 단가 0 (하루 무료 횟수 IMAGE_REGENERATE_FREE_DAILY_CAP 까지) (#1075)
  FREE_IMAGE_REGENERATE_FREE(
    ConfigGroup.PLAN_FREE, "그림 다시 그리기 무료",
    "Free가 카드 그림 다시 그리기를 크레딧 없이 할 수 있는지. 하루 무료 횟수를 넘으면 원래 단가를 쓴다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 일과 생성 무료: 켜면 ROUTINE_CREATE 의 글 단가 0, 그림 단가는 그대로 (#1110)
  FREE_ROUTINE_CREATE_FREE(
    ConfigGroup.PLAN_FREE, "일과 생성 무료 (글 크레딧 없음)",
    "Free가 AI 일과 만들기의 글 몫을 크레딧 없이 할 수 있는지. 카드 그림은 그린 장수만큼 크레딧을 그대로 쓴다. "
      + "켜면 크레딧이 켜져 있어도 하루 일과 생성 횟수(FREE_ROUTINE_CREATE_PER_DAY)로 막는다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),

  // --- 신규가입 PRO 이벤트 ---
  //
  // 조회 시점에 계산한다(DB 쓰기 없음) — 끄면 즉시 원래 요금제로 돌아간다. 구독 행이 있는 회원은 영향 없다.
  // 기본 꺼짐이라 배포만으로는 동작이 바뀌지 않는다. 시작·종료가 비어 있으면 이벤트는 꺼진 것으로 본다.
  SIGNUP_PRO_EVENT_ENABLED(
    ConfigGroup.SIGNUP_PRO_EVENT, "이벤트 켜기",
    "켜면 아래 가입 기간에 가입한 구독 없는 회원이 가입 후 유지 일수 동안 Pro 로 취급된다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  SIGNUP_PRO_EVENT_START_AT(
    ConfigGroup.SIGNUP_PRO_EVENT, "가입 시작 시각",
    "이 시각 이후 가입한 회원부터 적용. 형식 2026-10-19T00:00 (또는 2026-10-19 00:00, 날짜만도 가능). 비어 있으면 이벤트 꺼짐",
    ConfigValueType.DATETIME, List.of(), ""
  ),
  SIGNUP_PRO_EVENT_END_AT(
    ConfigGroup.SIGNUP_PRO_EVENT, "가입 종료 시각",
    "이 시각 이전 가입한 회원까지 적용. 형식 2026-10-26T00:00 (또는 2026-10-26 00:00, 날짜만도 가능). 비어 있으면 이벤트 꺼짐",
    ConfigValueType.DATETIME, List.of(), ""
  ),
  SIGNUP_PRO_EVENT_GRANT_DAYS(
    ConfigGroup.SIGNUP_PRO_EVENT, "Pro 유지 일수",
    "가입 시점부터 Pro 로 취급하는 일수",
    ConfigValueType.INTEGER, List.of(), "30", 1, 3650
  ),
  // --- 기존 가입자 Pro 선물 ---
  //
  // 기준 시각 전에 가입한 회원을 종료 시각까지 Pro 로 (조회 시점 계산, DB 쓰기 없음). 구독 중인 회원은 구독이 우선
  // 기본 꺼짐. 기준·종료가 비어 있으면 선물 꺼짐. 기간("6개월")은 코드에 두지 않고 두 시각으로만 정함
  EXISTING_MEMBER_PRO_GIFT_ENABLED(
    ConfigGroup.EXISTING_MEMBER_PRO_GIFT, "선물 켜기",
    "켜면 아래 가입 기준 시각 전에 가입한 회원(구독 중인 회원 제외)이 Pro 종료 시각까지 Pro 로 취급된다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  EXISTING_MEMBER_PRO_GIFT_JOINED_BEFORE(
    ConfigGroup.EXISTING_MEMBER_PRO_GIFT, "가입 기준 시각",
    "이 시각 전에 가입한 회원만 받는다 (보통 결제 릴리스 시각). 형식 2026-11-20T00:00 (또는 2026-11-20 00:00, 날짜만도 가능). 비어 있으면 선물 꺼짐",
    ConfigValueType.DATETIME, List.of(), ""
  ),
  EXISTING_MEMBER_PRO_GIFT_ENDS_AT(
    ConfigGroup.EXISTING_MEMBER_PRO_GIFT, "Pro 종료 시각",
    "이 시각까지 Pro (보통 기준 시각 6개월 뒤). 앱 내 요금제에 'Pro 선물 · 이 날짜까지'로 보인다. 형식 2027-05-20T00:00. 비어 있으면 선물 꺼짐",
    ConfigValueType.DATETIME, List.of(), ""
  ),
  PRO_AI_IMAGE_GENERATION(
    ConfigGroup.PLAN_PRO, "AI 맞춤 삽화",
    "Pro에서 AI가 그린 맞춤 삽화를 쓸 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_ADS_REMOVED(
    ConfigGroup.PLAN_PRO, "광고 제거",
    "Pro에서 광고를 숨길지",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  ADS_ALWAYS_SHOWN_MEMBER_IDS(
    ConfigGroup.PLAN_PRO, "광고 항상 노출 회원",
    "여기 적은 회원은 Pro여도 광고를 숨기지 않는다 (광고 시험용). 회원 검색으로 골라 넣는다. 없는 회원 ID는 저장되지 않는다. 비어 있으면 없음",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.MEMBER_ID_LIST
  ),
  PRO_ROUTINE_CREATE_PER_DAY(
    ConfigGroup.PLAN_PRO, "하루 일과 생성 횟수",
    "Pro가 하루(한국 시각 0시 시작)에 만들 수 있는 일과 수. 주당 횟수와 함께 걸면 먼저 닿는 쪽이 막는다. 크레딧이 켜져 있으면 '일과 생성 무료' 권한이 켜진 때만 센다. -1이면 무제한",
    ConfigValueType.INTEGER, List.of(), "-1"
  ),
  PRO_ROUTINE_CREATE_PER_WEEK(
    ConfigGroup.PLAN_PRO, "주당 일과 생성 횟수",
    "Pro가 한 주에 만들 수 있는 일과 수. 크레딧이 켜져 있으면 '일과 생성 무료' 권한이 켜진 때만 센다. -1이면 무제한",
    ConfigValueType.INTEGER, List.of(), "-1"
  ),
  PRO_ROUTINE_MAX_COUNT(
    ConfigGroup.PLAN_PRO, "보유 일과 개수",
    "Pro가 동시에 가질 수 있는 일과 수. -1이면 무제한",
    ConfigValueType.INTEGER, List.of(), "-1"
  ),
  PRO_CARD_EXPORT_WITHOUT_WATERMARK(
    ConfigGroup.PLAN_PRO, "카드 내보내기 워터마크 없음",
    "Pro가 카드 이미지·인쇄물을 이룸 로고·워터마크 없이 받을 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_CARD_EXPORT_ALL_THEMES(
    ConfigGroup.PLAN_PRO, "카드 내보내기 디자인 테마",
    "Pro가 카드 내보내기에서 모든 디자인 테마를 고를 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_CARD_EXPORT_ALL_LAYOUTS(
    ConfigGroup.PLAN_PRO, "카드 내보내기 형태·배치",
    "Pro가 일과 한 장 · 오려 쓰는 카드와 용지 방향 · 한 장에 몇 장 · 카드 크기를 고를 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_WEEKLY_REPORT(
    ConfigGroup.PLAN_PRO, "주간 리포트",
    "Pro가 이룸이의 한 주 요약(완료율·별·남은 카드)을 보고 한 장으로 보낼 수 있는지",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_ROUTINE_SCHEDULE(
    ConfigGroup.PLAN_PRO, "요일별 반복 일과",
    "Pro가 일과에 요일·시각을 정해 그날 자동으로 보내고 이룸이 기기에 알림을 보낼 수 있는지. 꺼도 정해 둔 요일·시각은 지우지 않고 멈춘다",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_GUARDIAN_VOICE(
    ConfigGroup.PLAN_PRO, "보호자 목소리 녹음",
    "Pro가 카드마다 보호자 목소리를 녹음하고 이룸이 기기에서 그 녹음으로 읽어 줄 수 있는지. 끄면 녹음은 남고 이룸이는 기본 음성으로 듣는다",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_ROUTINE_MEMORY(
    ConfigGroup.PLAN_PRO, "AI 메모리 (내가 고친 방식으로 만들기)",
    "Pro가 보호자별 AI 메모리 규칙과 고쳐 확정한 지난 일과 예시로 맞춤 일과를 받을 수 있는지. 끄면 규칙을 찾지도 넣지도 않는다 (규칙은 남음)",
    // 기본 꺼짐: 개인정보처리방침 개정 시행 전이라 관리자가 켜기 전까지 규칙을 만들지 않음
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  PRO_CARD_SPLIT(
    ConfigGroup.PLAN_PRO, "이 카드 더 쉽게 (카드 나누기)",
    "Pro가 카드 한 장을 AI 가 2~3장으로 나눈 안을 받아 적용할 수 있는지. 끄면 안 받기·적용 모두 막는다",
    // 기본 꺼짐: 출시 날 관리자가 켠다
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  PRO_IMAGE_REGENERATE_FREE(
    ConfigGroup.PLAN_PRO, "그림 다시 그리기 무료",
    "Pro가 카드 그림 다시 그리기를 크레딧 없이 할 수 있는지. 하루 무료 횟수를 넘으면 원래 단가를 쓴다",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),
  PRO_ROUTINE_CREATE_FREE(
    ConfigGroup.PLAN_PRO, "일과 생성 무료 (글 크레딧 없음)",
    "Pro가 AI 일과 만들기의 글 몫을 크레딧 없이 할 수 있는지. 카드 그림은 그린 장수만큼 크레딧을 그대로 쓴다. "
      + "켜면 크레딧이 켜져 있어도 하루 일과 생성 횟수(PRO_ROUTINE_CREATE_PER_DAY)로 막는다",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),

  // 서비스 전체 하루 AI 비용 상한.
  //
  // 계정별 한도는 계정을 여러 개 만드는 악용과 회원 없이 남는 호출(관리자 시험 등)을
  // 못 본다. 이 값은 누가 썼든 오늘 전체 합계를 본다. 기본값 -1 은 꺼짐이라 배포만으로는
  // 동작이 바뀌지 않는다.
  AI_DAILY_BUDGET_USD(
    ConfigGroup.AI_BUDGET, "하루 AI 비용 상한 (USD)",
    "서비스 전체가 하루(한국 시각 0시 시작)에 AI에 쓸 추정 비용의 상한. 닿으면 새 일과 만들기를 멈추고, 카드 추가는 그림 없이 한다. 호출 기록의 추정치라 실제 청구와 다를 수 있다. -1이면 끄고, 0이면 새 일과 만들기와 추가 카드 그림을 바로 멈춘다",
    ConfigValueType.DECIMAL, List.of(), "-1"
  ),
  ROUTINE_MEMORY_AUTO_APPLY_COUNT(
    ConfigGroup.AI_BUDGET, "AI 메모리 자동 적용 횟수",
    "같은 수정이 서로 다른 일과 이만큼에서 관찰되면 AI 메모리 규칙이 자동으로 적용(ACTIVE)된다. "
      + "보호자가 직접 '항상 이렇게'를 누르면 횟수와 상관없이 적용. 다음 요청부터 반영. 2~10",
    ConfigValueType.INTEGER, List.of(), "3", 2, 10
  ),

  // --- 사용 한도·남용 방지 ---
  //
  // 호출 비용·남용 방지 값. 기본값은 코드에 있던 값 그대로라 배포만으로는 동작이 바뀌지 않는다.
  // 부르는 쪽이 요청마다 UsageLimitSettings 로 읽음 > 설정 캐시(30초) 거쳐 재시작 없이 반영.
  // 창 길이(10분·1분)는 키 이름에 박힌 값이라 코드에 둔다. 범위를 벗어난 저장값은 읽을 때 기본값으로 대신한다.
  ROUTINE_REQUEST_COOLDOWN_SECONDS(
    ConfigGroup.USAGE_LIMIT, "일과 만들기 최소 간격 (초)",
    "같은 회원이 일과 만들기·다시 만들기를 다시 부르기까지 기다려야 하는 시간. 일과 하나가 카드 수만큼 그림을 "
      + "그려 비용이 크다. 다음 요청부터 반영. 1~600",
    ConfigValueType.INTEGER, List.of(), "30", 1, 600
  ),
  ROUTINE_QUESTION_DAILY_LIMIT(
    ConfigGroup.USAGE_LIMIT, "추가 질문 하루 한도 (회)",
    "회원별로 24시간에 AI 추가 질문을 몇 번까지 만들지. 크레딧을 쓰지 않는 AI 호출이다. 넘으면 질문 없이 다음 "
      + "단계로 간다. 다음 요청부터 반영. 1~1000",
    ConfigValueType.INTEGER, List.of(), "60", 1, 1000
  ),
  ROUTINE_ANSWER_MAX_COUNT(
    ConfigGroup.USAGE_LIMIT, "일과 만들기 답변 개수 상한",
    "일과를 만들 때 함께 보내는 답변(선택지+직접 입력)의 최대 개수. 넘으면 AI 를 부르지 않고 거절한다. 1~200",
    ConfigValueType.INTEGER, List.of(), "50", 1, 200
  ),
  ROUTINE_ANSWER_MAX_LENGTH(
    ConfigGroup.USAGE_LIMIT, "일과 만들기 답변 하나의 글자 수 상한",
    "답변 하나의 최대 글자 수. 앱의 직접 입력 칸은 20자까지라 20 아래로는 못 낮춘다. 넘으면 AI 를 부르지 않고 "
      + "거절한다. 20~1000",
    ConfigValueType.INTEGER, List.of(), "100", 20, 1000
  ),
  ROUTINE_STEP_IMAGE_LIMIT_PER_10_MINUTES(
    ConfigGroup.USAGE_LIMIT, "카드 그림 생성 한도 (10분당 장)",
    "보호자가 직접 추가한 카드의 그림을 회원별로 10분에 몇 장까지 그릴지. 넘으면 카드는 두고 그림만 건너뛴다. "
      + "다음 요청부터 반영. 1~100",
    ConfigValueType.INTEGER, List.of(), "10", 1, 100
  ),
  // 0 이면 무료 다시 그리기 없음 (모두 원래 단가). 기본 5 = 요금제 설계 Pro 하루 5회 (#1185)
  IMAGE_REGENERATE_FREE_DAILY_CAP(
    ConfigGroup.USAGE_LIMIT, "무료 다시 그리기 하루 한도 (회)",
    "'그림 다시 그리기 무료' 권한이 있는 회원이 하루(서버 시각 0시 시작)에 크레딧 없이 다시 그릴 수 있는 횟수. "
      + "넘으면 원래 단가로 크레딧을 쓴다. 다음 요청부터 반영. 0~500",
    ConfigValueType.INTEGER, List.of(), "5", 0, 500
  ),
  FEEDBACK_DAILY_LIMIT(
    ConfigGroup.USAGE_LIMIT, "의견 보내기 하루 한도 (건)",
    "한 회원이 하루(서버 시각 0시 시작)에 보낼 수 있는 의견 수. 넘으면 거절한다. 다음 요청부터 반영. 1~200",
    ConfigValueType.INTEGER, List.of(), "20", 1, 200
  ),
  PROFILE_INVITE_ISSUE_LIMIT_PER_10_MINUTES(
    ConfigGroup.USAGE_LIMIT, "초대 코드 발급 한도 (10분당 회)",
    "한 계정이 10분에 초대 코드를 새로 만들 수 있는 횟수. 다음 요청부터 반영. 1~100",
    ConfigValueType.INTEGER, List.of(), "10", 1, 100
  ),
  // 무작위 추측(6글자 7억 가지)을 막는 사실상 유일한 장치라 상한을 낮게 둔다.
  PROFILE_INVITE_REDEEM_LIMIT_PER_10_MINUTES(
    ConfigGroup.USAGE_LIMIT, "초대 코드 입력 한도 (10분당 회)",
    "한 계정이 10분에 초대 코드를 넣어 볼 수 있는 횟수(성공·실패 모두 셈). 무작위 추측을 막는 장치라 크게 올리지 "
      + "않는다. 다음 요청부터 반영. 1~30",
    ConfigValueType.INTEGER, List.of(), "10", 1, 30
  ),
  LINK_REDEEM_LIMIT_PER_MINUTE(
    ConfigGroup.USAGE_LIMIT, "연결 암호 입력 한도 (분당 회)",
    "같은 호출자(IP)가 1분에 연결 암호를 넣어 볼 수 있는 횟수. 무작위 추측을 막는 장치라 크게 올리지 않는다. "
      + "다음 요청부터 반영. 1~30",
    ConfigValueType.INTEGER, List.of(), "10", 1, 30
  ),
  // 상한 4 = RoutineStepSpeechProvider 합성 스레드 수. 더 올리려면 그 스레드 수도 함께 올린다.
  TTS_ON_DEMAND_MAX_CONCURRENT(
    ConfigGroup.USAGE_LIMIT, "음성 즉석 합성 동시 실행 (건)",
    "저장된 음성이 없을 때 요청 중에 바로 만드는 합성을 서버 한 대가 동시에 몇 건까지 돌릴지. AI 서버가 하나씩 "
      + "처리해 늘리면 대기만 쌓일 수 있다. 넘는 요청은 음성 없이 돌려주고 앱은 다음 음성 엔진을 쓴다. "
      + "다음 요청부터 반영. 1~4",
    ConfigValueType.INTEGER, List.of(), "2", 1, 4
  ),
  TTS_FAILURE_COOLDOWN_MINUTES(
    ConfigGroup.USAGE_LIMIT, "음성 합성 실패 후 쉬는 시간 (분)",
    "합성에 실패한 카드를 주기 작업이 다시 넣기까지 쉬는 시간. 같은 실패 카드가 매번 자리를 차지하지 않게 한다. "
      + "다음 확인부터 반영. 1~1440",
    ConfigValueType.INTEGER, List.of(), "30", 1, 1440
  ),

  // 앱을 세우거나 업데이트를 요구하는 값들.
  //
  // ⚠️ 심사 기간에는 점검 모드를 켜지 않는다. 리뷰어가 점검 화면만 보고
  //    "앱이 동작하지 않는다"(App Store 2.1)로 돌려보낸다.
  MAINTENANCE_MODE(
    ConfigGroup.APP_CONTROL, "점검 모드",
    "켜면 서버가 API를 막고(503) 앱은 점검 안내 화면을 띄운다. 상태 확인·약관 읽기·토큰 갱신·관리자 화면은 열어 둔다. 심사 기간에는 켜지 않는다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  MAINTENANCE_MESSAGE(
    ConfigGroup.APP_CONTROL, "점검 안내 문구",
    "점검 화면에 보여줄 말. 언제 끝나는지를 적어 준다",
    ConfigValueType.STRING, List.of(), "잠시 점검하고 있어요. 조금 뒤에 다시 열어주세요"
  ),

  // 서버 이전 (#1053, 설계 docs/superpowers/specs/2026-11-04-elum-server-cutover-design.md)
  // 3개 모두 DB 복사로 새 서버에도 넘어간다 > 복원 직후 새 서버 DB 에서 기본값으로 되돌린다
  MIGRATION_LOCK(
    ConfigGroup.MIGRATION, "이전 잠금",
    "서버를 옮기는 순간 켠다. 앱 상태·약관 읽기·광고 보상 콜백 말고는 API 를 막고(토큰 갱신 포함 503), 예약 작업·푸시·신고 메일을 멈춘다. "
      + "광고 보상 콜백과 공유 링크는 새 서버 주소로 넘긴다. 한 번 켜면 이 서버는 끝까지 이 상태로 둔다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  MIGRATION_FILE_EXPORT_ENABLED(
    ConfigGroup.MIGRATION, "이전 파일 내보내기",
    "켜면 관리자 API 로 그림·음성 파일 목록과 파일을 받을 수 있다. 이전이 끝나면 끈다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  APP_API_BASE_URL(
    ConfigGroup.MIGRATION, "새 서버 주소",
    "비우면 앱은 지금 주소를 쓴다. 적으면 앱이 이 주소를 확인한 뒤 옮겨 가고, 이전 잠금 중 광고 보상 콜백·공유 링크를 이 주소로 넘긴다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.SERVER_BASE_URL
  ),
  // 버전 비교는 semver다. 1.10.0이 1.9.0보다 높다.
  MIN_APP_VERSION_IOS(
    ConfigGroup.APP_CONTROL, "iOS 최소 버전",
    "이 버전보다 낮으면 업데이트해야 쓸 수 있다. 형식 2.69.1 (v·빌드번호 없이). 비우면 막지 않는다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.APP_VERSION
  ),
  MIN_APP_VERSION_ANDROID(
    ConfigGroup.APP_CONTROL, "Android 최소 버전",
    "이 버전보다 낮으면 업데이트해야 쓸 수 있다. 형식 2.69.1 (v·빌드번호 없이). 비우면 막지 않는다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.APP_VERSION
  ),
  LATEST_APP_VERSION_IOS(
    ConfigGroup.APP_CONTROL, "iOS 최신 버전",
    "이 버전보다 낮으면 업데이트를 권한다. 건너뛸 수 있다. 형식 2.69.1 (v·빌드번호 없이). 비우면 권하지 않는다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.APP_VERSION
  ),
  LATEST_APP_VERSION_ANDROID(
    ConfigGroup.APP_CONTROL, "Android 최신 버전",
    "이 버전보다 낮으면 업데이트를 권한다. 건너뛸 수 있다. 형식 2.69.1 (v·빌드번호 없이). 비우면 권하지 않는다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.APP_VERSION
  ),
  // 강제 업데이트 화면이 보내는 곳. 그 화면은 옛 버전 앱에서 뜨므로, 앱에 박힌 주소는
  // 앱을 다시 내지 않으면 못 고친다. 비워 두면 앱에 넣어 둔 주소를 쓴다(기본값으로 되돌리기).
  // 공식 스토어 주소만 받는다 — StoreUrlPolicy.
  IOS_STORE_URL(
    ConfigGroup.APP_CONTROL, "iOS 스토어 주소",
    "강제 업데이트 화면의 업데이트하러 가기 버튼이 여는 주소. https://apps.apple.com/... 또는 "
      + "itms-apps://apps.apple.com/... 만 받는다. 비우면 앱에 넣어 둔 주소를 쓴다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.STORE_URL
  ),
  ANDROID_STORE_URL(
    ConfigGroup.APP_CONTROL, "Android 스토어 주소",
    "강제 업데이트 화면의 업데이트하러 가기 버튼이 여는 주소. https://play.google.com/store/apps/details?id=... 또는 "
      + "market://details?id=... 만 받는다. 비우면 앱에 넣어 둔 주소를 쓴다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.STORE_URL
  ),
  // ── 앱이 서버에서 받아 쓰는 시간값 (앱 .env 에서 옮겨 왔다) ──
  // 앱은 시작할 때 /api/app/status 로 받아 저장해 두고, 못 받으면 코드 기본값을 쓴다.
  // 0 이나 음수는 "끝없이 기다리기"가 되므로 범위를 둔다. 단위는 모두 밀리초다.
  APP_CONNECT_TIMEOUT_MS(
    ConfigGroup.APP_TUNING, "서버 연결 대기",
    "앱이 서버에 연결을 맺기까지 기다리는 시간(ms). 넘기면 연결 실패로 본다. 1000~60000",
    ConfigValueType.INTEGER, List.of(), "10000", 1_000, 60_000
  ),
  APP_RECEIVE_TIMEOUT_MS(
    ConfigGroup.APP_TUNING, "서버 응답 대기",
    "연결 뒤 응답을 기다리는 시간(ms). 카드 생성이 오래 걸리므로 넉넉히 둔다. 5000~180000",
    ConfigValueType.INTEGER, List.of(), "60000", 5_000, 180_000
  ),
  APP_LOADING_MAX_WAIT_MS(
    ConfigGroup.APP_TUNING, "카드 만들기 최대 대기",
    "로딩 화면이 결과를 기다리는 최대 시간(ms). 넘기면 오류 코드와 다시 하기를 보여준다. 서버 응답 대기보다 짧게 둔다. 10000~180000",
    ConfigValueType.INTEGER, List.of(), "45000", 10_000, 180_000
  ),
  APP_CONSENT_FETCH_TIMEOUT_MS(
    ConfigGroup.APP_TUNING, "약관 불러오기 대기",
    "동의 화면이 약관을 기다리는 최대 시간(ms). 넘기면 앱에 담긴 약관을 보여준다. 로그인 직후라 짧게 둔다. 1000~15000",
    ConfigValueType.INTEGER, List.of(), "3000", 1_000, 15_000
  ),
  APP_DLP_MIN_DELAY_MS(
    ConfigGroup.APP_TUNING, "민감정보 검사 최소 연출",
    "검사 결과가 빨리 와도 이만큼은 검사 화면을 보여준다(ms). 0이면 연출하지 않는다. 0~10000",
    ConfigValueType.INTEGER, List.of(), "1500", 0, 10_000
  ),
  // 보호자 홈 공지 팝업의 "보지 않기" 일수.
  // 공지마다 두지 않는다 — 팝업 하나에 체크박스가 하나라 공지마다 다르면 설명할 수 없다.
  // 7 이면 앱이 "일주일간 보지 않기", 아니면 "N일간 보지 않기"로 쓴다.
  NOTICE_HIDE_DAYS(
    ConfigGroup.NOTICE, "보지 않기 일수",
    "공지 팝업에서 보지 않기를 체크하고 닫으면 이 날짜 수만큼 그 팝업의 공지를 숨긴다. 7이면 \"일주일간 보지 않기\". 1~30",
    ConfigValueType.INTEGER, List.of(), "7", 1, 30
  ),

  // --- AI 크레딧 ---
  //
  // 지급·만료·사용량 집계·광고 보상 만료·관리자 보너스 기본 만료가 모두 이 주기를 따른다.
  // 기본값 WEEK 는 배포만으로 동작이 바뀌지 않는다. MONTH 로 바꾸면 이미 준 주간 지급분은 원래 만료까지 쓰고
  // 이번 달 지급이 달 주기 키로 새로 한 번 생긴다(바꾸는 주에만 조금 넉넉하다). 지급량은 크레딧 정책 새 버전으로 함께 바꾼다.
  CREDIT_PERIOD_UNIT(
    ConfigGroup.AI_CREDIT, "크레딧 지급 주기",
    "WEEK 는 매주 월요일 0시, MONTH 는 매달 1일 0시(한국 시각)에 한 번 지급하고 남은 양은 사라진다. "
      + "바꾸는 날 이미 받은 주간 지급분은 원래 끝나는 날까지 쓸 수 있다. 지급량(Free·Pro)은 크레딧 정책 화면에서 "
      + "새 버전으로 함께 바꾼다. 다음 요청부터 반영",
    ConfigValueType.SELECT, List.of("WEEK", "MONTH"), "WEEK"
  ),

  // 추가 크레딧 구매(소모성 상품). 판매는 기본 꺼짐 — 스토어 상품 등록·약관이 끝난 뒤에 켠다.
  // 가격은 서버가 모른다(앱이 스토어에서 읽는다). 서버는 상품 ID 와 개수만 안다.
  CREDIT_PACK_SALE_ENABLED(
    ConfigGroup.AI_CREDIT, "크레딧 꾸러미 판매",
    "켜야 꾸러미 목록이 내려가고 구매 확인(App Store·Google Play)이 적립된다. 끄면 목록은 비고 구매 확인은 거절된다. "
      + "이미 산 크레딧은 그대로 쓸 수 있다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 플랫폼별 판매 (#1427): 앱이 platform 을 보낼 때만 봄. 옛 앱(platform 없음)은 위 CREDIT_PACK_SALE_ENABLED 만 봄
  CREDIT_PACK_APPLE_SALE_ENABLED(
    ConfigGroup.AI_CREDIT, "크레딧 꾸러미 판매 (App Store)",
    "켜면 iOS 앱(platform=ios 를 보내는 버전부터)에 꾸러미가 보이고 App Store 구매 확인이 적립된다. "
      + "크레딧 꾸러미 판매가 켜져 있어도 판매된다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  CREDIT_PACK_GOOGLE_SALE_ENABLED(
    ConfigGroup.AI_CREDIT, "크레딧 꾸러미 판매 (Google Play)",
    "켜면 Android 앱(platform=android 를 보내는 버전부터)에 꾸러미가 보이고 Google Play 구매 확인이 적립된다. "
      + "크레딧 꾸러미 판매가 켜져 있어도 판매된다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  CREDIT_PACK_PRODUCTS(
    ConfigGroup.AI_CREDIT, "크레딧 꾸러미 상품",
    "쉼표로 나눈 상품ID:크레딧 개수. 스토어에 등록한 소모성 상품 ID 와 같아야 한다 "
      + "(App Store·Google Play 가 같은 ID). 이 목록에 없는 상품은 적립하지 않는다",
    ConfigValueType.STRING, List.of(), "elum_credit_50:50,elum_credit_150:150,elum_credit_400:400",
    ConfigFormat.CREDIT_PACK_LIST
  ),
  CREDIT_PACK_POPULAR_PRODUCT_ID(
    ConfigGroup.AI_CREDIT, "인기 꾸러미 상품 ID",
    "앱이 '인기!' 표시를 붙일 상품 ID. 꾸러미 목록에 없으면 표시하지 않는다",
    ConfigValueType.STRING, List.of(), "elum_credit_150"
  ),

  // --- 광고 보상 ---
  //
  // 보상형 광고를 끝까지 보면 AI 생성 크레딧을 준다. 크레딧은 곧 AI 비용이라 **기본값은 꺼짐**이다 —
  // 배포만으로는 동작이 바뀌지 않는다. 지급량·상한은 운영 eCPM 을 보고 관리자 화면에서 조절한다.
  AD_REWARD_ENABLED(
    ConfigGroup.AD_REWARD, "광고 보상 켜기",
    "켜야 앱이 광고 보상 세션을 만들 수 있고 Google 콜백이 크레딧을 준다. 끄면 새 세션이 막히고 "
      + "이미 열린 세션의 콜백도 지급하지 않는다. 문제가 생기면 이것만 끄면 멈춘다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  AD_REWARD_CREDITS_PER_VIEW(
    ConfigGroup.AD_REWARD, "시청 1회당 크레딧",
    "보상형 광고를 끝까지 볼 때마다 주는 크레딧(정수). 0 이하면 주지 않는다. 일과 하나 만드는 비용과 "
      + "광고 수익을 견줘 정한다. 지급분은 이번 주기 끝(주 단위면 다음 월요일 0시, 달 단위면 다음 달 1일 0시)에 사라진다",
    ConfigValueType.INTEGER, List.of(), "2", 0, 100
  ),
  AD_REWARD_DAILY_LIMIT(
    ConfigGroup.AD_REWARD, "회원별 하루 지급 횟수",
    "한 회원이 하루(한국 시각 0시 시작)에 광고로 받을 수 있는 최대 횟수. 0 이하면 주지 않는다",
    ConfigValueType.INTEGER, List.of(), "5", 0, 100
  ),
  AD_REWARD_SESSION_TTL_MINUTES(
    ConfigGroup.AD_REWARD, "세션 유효 시간(분)",
    "세션을 만든 뒤 이 시간 안에 시청 콜백이 와야 지급한다. 광고를 보는 시간과 콜백 지연을 넉넉히 덮는다",
    ConfigValueType.INTEGER, List.of(), "30", 1, 1440
  ),
  AD_REWARD_ALLOWED_AD_UNITS(
    ConfigGroup.AD_REWARD, "보상형 광고 단위(허용 목록)",
    "쉼표로 나눈 광고 단위. 전체 ID(ca-app-pub-…/숫자)나 뒤의 숫자만 적는다. 콜백의 광고 단위가 여기 없으면 "
      + "지급하지 않는다. 비면 아무것도 지급하지 않는다. 기본값은 이룸 보상형 광고 단위(iOS·Android)다",
    ConfigValueType.STRING, List.of(), "8857966475,6517734434", ConfigFormat.AD_UNIT_LIST
  ),

  // --- 언어 ---
  //
  // 일과를 만들 수 있는 언어 목록. 앱에 번역이 들어 있어도 이 목록에 없는 언어의 휴대폰에서 만든 일과는 en(켜져 있을 때)
  // 아니면 ko 로 처리한다. 새 언어를 열 때 앱 업데이트 없이 여기서 켠다. 기본값 ko 는 배포만으로 동작이 바뀌지 않는다.
  ENABLED_CONTENT_LOCALES(
    ConfigGroup.LANGUAGE, "일과 생성 가능 언어",
    "쉼표로 나눈 언어 코드(ko,en,ja,zh,es). 켠 언어의 휴대폰에서 만든 일과는 그 언어로 저장된다. "
      + "카드 글이 그 언어로 만들어지는 것은 AI 출력 언어 지정 작업이 배포된 뒤부터다. "
      + "꺼진 언어는 en 이 켜져 있으면 en, 아니면 ko 로 처리한다. ko 는 늘 켜져 있다. "
      + "켜기 전에 확인한다: 앱 번역 파일 완성, 그 언어 약관 게시, AI 프롬프트 행 검증, 서버 문구 파일(폴백 질문·추천) 완성. "
      + "AI 출력 언어가 일과 언어를 따르는 작업이 배포되기 전에는 ko 외 언어를 켜지 않는다. "
      + "서버 문구 파일이 비어 있으면 저장되지 않는다",
    ConfigValueType.STRING, List.of(), "ko", ConfigFormat.CONTENT_LOCALE_LIST
  ),

  // --- 신고 메일 ---
  //
  // 이야기 신고가 들어오면 운영자에게 메일을 보낸다. 재시작 없이 바꾸도록 환경 변수 대신 여기에 둔다.
  // 기본값 꺼짐이라 배포만으로는 메일이 나가지 않는다. 보내는 주소는 SMTP 계정(MAIL_SMTP_USERNAME)을 쓴다.
  // 주소·호스트·계정은 한번 채우면 화면에서 비울 수 없다 — 끄려면 이것만 끈다.
  TALK_REPORT_MAIL_ENABLED(
    ConfigGroup.MAIL, "신고 메일 켜기",
    "켜면 이야기 신고가 들어올 때 아래 주소로 메일을 보낸다. 받는 주소·호스트·계정·비밀번호 중 하나라도 비면 보내지 않는다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  TALK_REPORT_MAIL_TO(
    ConfigGroup.MAIL, "받는 주소",
    "신고 메일을 받을 주소. 쉼표로 여러 개를 적을 수 있다",
    ConfigValueType.STRING, List.of(), ""
  ),
  MAIL_SMTP_HOST(
    ConfigGroup.MAIL, "SMTP 호스트",
    "메일 서버 주소. 예: smtp.gmail.com",
    ConfigValueType.STRING, List.of(), ""
  ),
  MAIL_SMTP_PORT(
    ConfigGroup.MAIL, "SMTP 포트",
    "STARTTLS 접속 포트. 보통 587. 1~65535",
    ConfigValueType.INTEGER, List.of(), "587", 1, 65_535
  ),
  MAIL_SMTP_USERNAME(
    ConfigGroup.MAIL, "SMTP 계정",
    "메일 서버 로그인 계정이자 보내는 주소",
    ConfigValueType.STRING, List.of(), ""
  ),
  MAIL_SMTP_PASSWORD(
    ConfigGroup.MAIL, "SMTP 비밀번호",
    "암호화해 저장한다. 저장 후에는 다시 볼 수 없고 새 값으로 덮어쓰기만 된다",
    ConfigValueType.SECRET, List.of(), ""
  ),

  // --- 스토어 구독 결제 (#1071) ---
  //
  // 켜기 전까지 검증 API 는 SUBSCRIPTION_STORE_DISABLED 로 거절하고 알림은 503 으로 스토어가 다시 보내게 한다.
  // 상품 목록이 비면 어떤 상품도 받지 않는다. 테스트 결제 허용은 앱 심사 기간에만 켠다(심사관은 Sandbox 로 산다).

  SUBSCRIPTION_APPLE_ENABLED(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store 구독 켜기",
    "켜면 앱의 App Store 구독 검증과 App Store 결제 알림을 받는다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 앱 결제 화면 노출 = 이 값 AND 검증 켜기 (/api/app/status sales.ios, #1132)
  SUBSCRIPTION_APPLE_SELLING_ENABLED(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store 신규 판매 켜기",
    "끄면 iOS 앱에서 Pro 결제 화면·진입점을 숨긴다. 기존 구독 검증·복원은 그대로. 검증이 꺼져 있으면 켜도 팔지 않는다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  SUBSCRIPTION_APPLE_BUNDLE_ID(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store 번들 ID",
    "다른 앱의 결제를 거르는 기준. iOS 앱 PRODUCT_BUNDLE_IDENTIFIER 와 같아야 한다",
    ConfigValueType.STRING, List.of(), "kr.twinfang.elum"
  ),
  SUBSCRIPTION_APPLE_APP_APPLE_ID(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store 앱 ID (숫자)",
    "App Store Connect 의 Apple ID. 실제 결제 알림 검증에 쓴다 (스토어 주소의 id 뒤 숫자)",
    ConfigValueType.STRING, List.of(), "6792970508"
  ),
  SUBSCRIPTION_APPLE_PRODUCT_IDS(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store 구독 상품 ID",
    "Pro 를 주는 상품 ID, 쉼표로 나눈다. 비우면 어떤 상품도 받지 않는다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.STORE_PRODUCT_ID_LIST
  ),
  SUBSCRIPTION_APPLE_ALLOW_SANDBOX(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store 테스트 결제 허용",
    "Sandbox·TestFlight 결제로도 Pro 를 준다. 앱 심사관은 Sandbox 로 사므로 심사 제출 전에 켠다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  SUBSCRIPTION_APPLE_ISSUER_ID(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store Server API Issuer ID",
    "App Store Connect > 사용자 및 액세스 > 통합 > 앱 내 구입 키의 Issuer ID. 셋 다 있으면 검증 때 최신 상태를 Apple 에 다시 묻는다",
    ConfigValueType.SECRET, List.of(), ""
  ),
  SUBSCRIPTION_APPLE_KEY_ID(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store Server API Key ID",
    "앱 내 구입 키의 Key ID",
    ConfigValueType.SECRET, List.of(), ""
  ),
  SUBSCRIPTION_APPLE_PRIVATE_KEY(
    ConfigGroup.SUBSCRIPTION_STORE, "App Store Server API 개인 키 (.p8)",
    "내려받은 .p8 파일 내용 전체 (BEGIN/END 줄 포함). 줄바꿈이 빠져도 된다",
    ConfigValueType.SECRET, List.of(), "", ConfigFormat.SECRET_DOCUMENT
  ),
  SUBSCRIPTION_GOOGLE_ENABLED(
    ConfigGroup.SUBSCRIPTION_STORE, "Google Play 구독 켜기",
    "켜면 앱의 Google Play 구독 검증과 Play 실시간 결제 알림(RTDN)을 받는다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 앱 결제 화면 노출 = 이 값 AND 검증 켜기 (/api/app/status sales.android, #1132)
  SUBSCRIPTION_GOOGLE_SELLING_ENABLED(
    ConfigGroup.SUBSCRIPTION_STORE, "Google Play 신규 판매 켜기",
    "끄면 Android 앱에서 Pro 결제 화면·진입점을 숨긴다. 기존 구독 검증·복원은 그대로. 검증이 꺼져 있으면 켜도 팔지 않는다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  SUBSCRIPTION_GOOGLE_PACKAGE_NAME(
    ConfigGroup.SUBSCRIPTION_STORE, "Google Play 패키지명",
    "Android applicationId 와 같아야 한다",
    ConfigValueType.STRING, List.of(), "kr.twinfang.elum"
  ),
  SUBSCRIPTION_GOOGLE_PRODUCT_IDS(
    ConfigGroup.SUBSCRIPTION_STORE, "Google Play 구독 상품 ID",
    "Pro 를 주는 구독 상품 ID, 쉼표로 나눈다. 비우면 어떤 상품도 받지 않는다",
    ConfigValueType.STRING, List.of(), "", ConfigFormat.STORE_PRODUCT_ID_LIST
  ),
  SUBSCRIPTION_GOOGLE_ALLOW_TEST_PURCHASES(
    ConfigGroup.SUBSCRIPTION_STORE, "Google Play 테스트 결제 허용",
    "라이선스 테스터 결제로도 Pro 를 준다. 심사·내부 시험 기간에만 켠다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  SUBSCRIPTION_GOOGLE_SERVICE_ACCOUNT_JSON(
    ConfigGroup.SUBSCRIPTION_STORE, "Google Play 서비스 계정 키 (JSON)",
    "Play Console 에 권한을 준 서비스 계정의 JSON 키 전체. 없으면 Google 구독을 확인할 수 없다",
    ConfigValueType.SECRET, List.of(), "", ConfigFormat.SECRET_DOCUMENT
  ),
  SUBSCRIPTION_GOOGLE_RTDN_PUSH_TOKEN(
    ConfigGroup.SUBSCRIPTION_STORE, "Google Play 알림 토큰",
    "Pub/Sub 푸시 주소 끝의 ?token= 값. 비어 있으면 알림을 모두 거절한다",
    ConfigValueType.SECRET, List.of(), ""
  ),
  // 매일 04:50 (한국 시각) 환불 재확인 (#1428). 기본 꺼짐이라 배포만으로는 스토어 API 를 부르지 않는다.
  // 관리자 "지금 확인" 버튼은 이 값과 관계없이 돈다. Google 은 서비스 계정에 주문·취소 조회 권한이 있어야 한다.
  STORE_REFUND_RECHECK_ENABLED(
    ConfigGroup.SUBSCRIPTION_STORE, "스토어 환불 매일 재확인",
    "켜면 매일 새벽 4시 50분에 알림을 놓친 환불을 다시 찾아 크레딧 꾸러미·Pro 를 회수한다. "
      + "Google 은 취소 구매 목록과 주문 상태, App Store 는 Server API 거래 조회(Issuer ID·Key ID·개인 키 필요). "
      + "키가 없거나 스토어가 꺼져 있으면 그 스토어는 건너뛰고 이유를 실행 기록에 남긴다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),

  // --- 주간 리포트 ---
  //
  // 둘 다 기본 꺼짐이라 배포만으로는 동작이 바뀌지 않는다.
  WEEKLY_REPORT_AI_ENABLED(
    ConfigGroup.WEEKLY_REPORT, "주간 리포트 AI 정리 글",
    "켜면 끝난 주의 정리 글을 AI 가 쓴다(한 주 한 번 저장, 하루 AI 비용에 잡히고 크레딧은 받지 않는다). "
      + "끄면 AI 를 부르지 않고 집계로 만든 고정 문장을 보여 준다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  WEEKLY_REPORT_PUSH_ENABLED(
    ConfigGroup.WEEKLY_REPORT, "주간 리포트 월요일 알림",
    "켜면 매주 월요일 아침(한국 시각 8시) 주간 리포트 권한이 있는 보호자에게 '한 주 리포트가 왔어요' 알림을 보낸다. "
      + "지난주에 마친 일과가 있는 이룸이만, 같은 주는 한 번만 보낸다. Free 보호자 포함 여부는 '주간 리포트 알림 Free 포함'",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  // 위 알림 스위치가 켜졌을 때만 의미 있음. 리포트 화면 잠금(FREE_WEEKLY_REPORT)과 별개 (#1409)
  WEEKLY_REPORT_PUSH_FREE_ENABLED(
    ConfigGroup.WEEKLY_REPORT, "주간 리포트 알림 Free 포함",
    "켜면 주간 리포트 권한이 없는 Free 보호자에게도 월요일 요약 알림(보낸·마친 일과 수)을 보낸다. "
      + "리포트 화면은 그대로 요금제 권한을 따르고, Free 만 받는 이룸이는 AI 정리 글을 만들지 않는다. 끄면 권한 있는 보호자에게만 보낸다",
    ConfigValueType.BOOLEAN, List.of(), "true"
  ),

  // 예약 AI 작업(월요일 정리 글, 놓친 일과 학습)의 대상 기준 (#1707)
  AI_ACTIVE_GUARDIAN_DAYS(
    ConfigGroup.WEEKLY_REPORT, "예약 AI 작업 대상 (최근 접속 일수)",
    "이 일수 안에 보호자 휴대폰으로 들어온 보호자가 있는 이룸이만 예약 작업에서 AI 를 부른다. "
      + "그 밖은 리포트를 열 때 만든다",
    ConfigValueType.INTEGER, List.of(), "14", 1, 365
  ),

  // --- 관제소 연동 (#1229) ---
  //
  // 끄면 GET /control/attention 이 404 (관제소는 "연동 꺼짐"으로 표시). 기본 꺼짐이라 배포만으로는 내보내지 않는다.
  // 수집 토큰은 여기 두지 않고 환경 변수(CONTROL_TOWER_ATTENTION_TOKEN)로만 받는다.
  CONTROL_TOWER_ATTENTION_ENABLED(
    ConfigGroup.CONTROL_TOWER, "관제소 확인할 일 내보내기",
    "켜면 관제소가 /control/attention 으로 새 의견·검토 대기·멈춘 예약·AI 이상·이야기 신고·오늘 AI 비용을 모아 간다. "
      + "개수와 값만 나가고 의견 내용·회원 정보는 나가지 않는다. 서버에 수집 토큰이 없으면 켜도 모든 요청을 거절한다",
    ConfigValueType.BOOLEAN, List.of(), "false"
  ),
  ;


  private final ConfigGroup group;
  private final String label;
  private final String description;
  private final ConfigValueType valueType;
  private final List<String> allowedValues;
  private final String defaultValue;
  /** INTEGER 의 허용 범위. 없으면(null) 범위를 보지 않는다 — 플랜 한도의 -1(무제한)처럼. */
  private final Integer minValue;
  private final Integer maxValue;
  /** 문자열 형식 규칙 (검사는 SystemConfigValueValidator). 형식이 없으면 FREE_TEXT */
  private final ConfigFormat format;

  ConfigKey(
    ConfigGroup group, String label, String description,
    ConfigValueType valueType, List<String> allowedValues, String defaultValue
  ) {
    this(group, label, description, valueType, allowedValues, defaultValue, null, null, ConfigFormat.FREE_TEXT);
  }

  ConfigKey(
    ConfigGroup group, String label, String description,
    ConfigValueType valueType, List<String> allowedValues, String defaultValue,
    ConfigFormat format
  ) {
    this(group, label, description, valueType, allowedValues, defaultValue, null, null, format);
  }

  ConfigKey(
    ConfigGroup group, String label, String description,
    ConfigValueType valueType, List<String> allowedValues, String defaultValue,
    Integer minValue, Integer maxValue
  ) {
    this(group, label, description, valueType, allowedValues, defaultValue, minValue, maxValue, ConfigFormat.FREE_TEXT);
  }

  ConfigKey(
    ConfigGroup group, String label, String description,
    ConfigValueType valueType, List<String> allowedValues, String defaultValue,
    Integer minValue, Integer maxValue, ConfigFormat format
  ) {
    this.group = group;
    this.label = label;
    this.description = description;
    this.valueType = valueType;
    this.allowedValues = allowedValues;
    this.defaultValue = defaultValue;
    this.minValue = minValue;
    this.maxValue = maxValue;
    this.format = format;
  }

  /// 범위가 있는 정수인데 값이 범위 밖인가 (범위 없는 키는 늘 false)
  public boolean isOutOfRange(int number) {
    return (minValue != null && number < minValue) || (maxValue != null && number > maxValue);
  }
}
