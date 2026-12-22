# client/ — 이룸(ELUM) Flutter 앱

> 보호자 모드 + 아동 모드를 한 앱에서 전환하는 Flutter 앱.
> 서비스 배경·기획은 저장소 루트 [`docs/`](../docs/README.md)를 먼저 읽을 것.

## 이 문서의 역할

`client/` 안에서 코드를 쓸 때 지켜야 할 **규칙과 구조**를 정의한다.
화면별 상세 명세는 아래 문서로 분리되어 있다.

| 문서 | 내용 |
| --- | --- |
| [docs/DESIGN.md](./docs/DESIGN.md) | **가장 먼저** — 색·좌우 선·모서리·버튼 4단·상단 바·눌림의 지금 값. 화면을 만들거나 고치기 전 |
| [docs/figma-frames.md](./docs/figma-frames.md) | **화면 지도** — 전체 프레임 노드 ID + 대조 현황. 화면을 건드리기 전에 |
| [docs/design-language.md](./docs/design-language.md) | **디자인 입맛** — 철학·반복 패턴·하지 않는 것·체크리스트. **시안 없이 새 화면을 만들기 전에** (AI 브레인스토밍 프롬프트에도 붙인다) |
| [docs/design-system.md](./docs/design-system.md) | 색·타이포·간격·컴포넌트 토큰 (Figma 추출값) |
| [docs/motion.md](./docs/motion.md) | **애니메이션 duration·curve·눌림 반응** — 화면에 모션을 넣기 전 |
| [docs/ux-standard.md](./docs/ux-standard.md) | **UX 기준** — 결과가 보이는 곳에서 고르기 · 하단 버튼 띠 · 시트 간격 · 상태 표시 · 말. 화면을 만들거나 고치기 전 |
| [docs/onboarding-flow.md](./docs/onboarding-flow.md) | 온보딩 12개 프레임 화면별 명세 + **프레임 노드 ID 표** |
| [docs/architecture.md](./docs/architecture.md) | 폴더 구조, 상태관리, 라우팅, 서버 연동 규칙 |
| [docs/troubleshooting.md](./docs/troubleshooting.md) | **실제로 겪은 문제와 해결법** — 에러를 만나면 여기부터 |

## 원본이 어디 있는가 ⚠️ 먼저 읽을 것

추측해서 만들지 않는다. 화면도 API도 **원본을 열어보고** 맞춘다.

### Figma — 디자인 원본

```
파일     https://www.figma.com/design/VSmGuv1iuOpLZmp6QeBHWr/이룸
fileKey  VSmGuv1iuOpLZmp6QeBHWr
최상위    238:1846  "이게 진짜 디자인"  ← 여기서부터 훑는다
```

최상위 아래 세 섹션에 프레임 45개가 들어 있다 (2026-09-21 덤프).

| 노드 | 이름 | 프레임 |
|---|---|---|
| `238:3022` | 온보딩_보호자 | 18 — 로그인·역할·이름·목표·캐릭터·비밀번호·코드연결 |
| `309:2836` | 보호자 | 17 — 홈·일과 시트·일과 만들기 전 과정 |
| `425:4392` | 아이 | 10 — 홈·화면 전환·별·보상(캐릭터 3종) |

**노드 ID 전체와 화면별 대조 현황은 [docs/figma-frames.md](./docs/figma-frames.md)에 있다.**
화면을 건드리기 전에 **그 화면이 대조에 올라가 있는지 먼저 본다.** 안 올라간 화면은
어긋나도 아무도 모른다 — 실제로 일과 시트에서 여섯 곳, 별 화면에서 21%가 그렇게 나왔다.

> ⚠️ **디자이너가 Figma를 계속 수정 중이다.** 문서에 적힌 좌표·색은 **덤프한 시점의 값**이다.
> 화면을 건드리기 전에 **매번 다시 덤프한다.** 문서를 믿고 그대로 쓰지 않는다.
> 노드 ID도 프레임이 재생성되면 바뀔 수 있으므로, 못 찾으면 최상위(`238:1846`)부터 다시 훑는다.

**규칙**

1. Figma URL(`?node-id=204-1002`)을 받으면 `mcp__figma__get_figma_data`로 **그 노드를 직접 덤프**한다.
2. 덤프와 `docs/`의 명세가 다르면 **덤프가 기준**이다. 문서를 고친다.
3. 덤프에 없는 색·간격을 추측해 채우지 않는다. 모르면 **사용자에게 묻는다.**
4. 에셋(`IMAGE-SVG`/`COMPONENT`/`INSTANCE`)은 코드보다 **먼저** 다운로드한다 (§2 에셋 우선 원칙).
5. 문서를 고칠 땐 **덤프한 날짜를 남긴다.** 언제 기준 값인지 모르면 다음 사람이 판단할 수 없다.

> URL의 `node-id=204-1002`는 MCP 호출 시 `204:1002`로 바꿔 쓴다(하이픈→콜론).

### 서버 — API 원본

```
Swagger  https://api.elum.suhsaechan.kr/v3/api-docs      ← 배포된 계약(OpenAPI JSON)
내부 로직  <repo>/server/src/main/java/com/chuseok22/elumserver/**
배포 로그  내 NAS docker logs elum-back-blue | elum-back-green   ← 둘 중 지금 떠 있는 쪽 (보는 법: server/CLAUDE.md)
```

**Swagger는 "무엇을 받는가", `server/` 코드는 "왜 그런가"를 본다.**
필드명·enum 값이 궁금하면 Swagger로 충분하다. 검증 규칙·분기·실패 동작을 알아야 하면
`server/`의 Controller·DTO·Entity를 직접 연다. 둘이 다르면 **서버 코드가 기준이다.**

온보딩이 쓰는 엔드포인트:

| 메서드 | 경로 | 용도 |
| --- | --- | --- |
| PATCH | `/api/member/nickname` | 호칭 저장 |
| PATCH | `/api/member/support-goals` | 도움 목표 저장 |
| PATCH | `/api/member/image-style` | 카드 그림 방식 저장 (`CARTOON` / `REALISTIC` / `PHOTO_ONLY`, #458 · 서버 #457) |
| GET | `/api/member/me` | 프로필 조회 |
| POST | `/api/member/profile` | 새 이룸이 만들기 (멱등 · #362). 이룸이가 없는 보호자가 온보딩을 마치기 전에 먼저 부른다 |

#### API가 실패하면 서버 로그부터 본다 ⚠️

클라이언트에서 4xx·5xx를 받았을 때 **요청 코드를 먼저 의심하지 않는다.**
요청이 서버까지 갔는지, 어느 계층에서 터졌는지는 배포 로그에 남아 있다.

서버는 내 NAS 의 Blue/Green 배포라 컨테이너가 `elum-back-blue` · `elum-back-green` 중 하나로 떠 있다.
배포마다 서로 바뀌므로 **지금 떠 있는 쪽**으로 조회하고, 안 나오면 다른 쪽을 본다.
보는 법(SSH `docker logs`, 관리자 화면 `/admin/logs`)은 [server/CLAUDE.md](../server/CLAUDE.md) "배포 서버 로그 확인".

로그에 요청 자체가 없으면 클라이언트(URL·헤더·토큰) 문제이고,
요청은 찍혔는데 예외가 났으면 서버 문제다. **이 구분을 먼저 하고 고친다.**

## 기술 스택 (확정)

| 영역 | 선택 | 이유 |
| --- | --- | --- |
| 상태관리 | **Riverpod** (`flutter_riverpod`) | 서버 미완성 구간을 mock provider로 갈아끼우기 쉬움 |
| 라우팅 | **go_router** | 온보딩 단계별 딥링크·뒤로가기 제어가 명확 |
| 모델 | **Freezed** | 불변 모델 + `copyWith` |
| HTTP | **dio** | 인터셉터로 실패 시 fallback 체인 처리 |
| 로컬 저장 | **shared_preferences** | 온보딩 결과(호칭·목표·캐릭터) 저장 |
| 보안 저장 | **flutter_secure_storage** | 보호자 PIN(`core/storage/guardian_lock_store.dart`)·로그인 토큰(`core/storage/token_store.dart`) |
| TTS | **flutter_tts** | 아동 모드 음성 안내 |

> **제외한 패키지**: `riverpod_generator`, `json_serializable`(analyzer 충돌).
> 이유와 대응은 [트러블슈팅](./docs/troubleshooting.md#build_runner-aot-컴파일-실패) 참조.
>
> PIN은 평문이 아니라 salt + verifier(PBKDF2-HMAC-SHA256)로 secure storage에 저장한다 (`guardian_lock_store.dart`).

> 해커톤 24시간 기준. 새 패키지를 추가할 땐 **데모 성립 조건**([../docs/07-mvp-scope.md](../docs/07-mvp-scope.md))에 필요한지 먼저 따진다.

## 코딩 규칙

### 필수

- **주석은 한국어**, WHY 중심으로 간결하게. 코드만 봐도 아는 내용은 쓰지 않는다.
  이슈 번호·과거 경위("예전엔…")는 주석에 쓰지 않는다 — 커밋과 이슈에 있다. 지금 로직에 필요한 것만 남긴다.
- **계층 import 방향을 지킨다.** `core/`·`shared/`는 `features/`·`app/`을 import하지 않는다(화면을 엮는 `core/router`·`core/dev`만 예외).
  기능은 다른 기능의 `data/`·`presentation/`을 직접 import하지 않고 `application/`·`domain/`을 거친다.
  같은 기능 안에서도 `presentation/`은 `data/`를 직접 import하지 않는다(#1139, 기존 38건 동결).
  여러 기능을 엮는 provider(예: `dioProvider`)는 `lib/app/`에 둔다. `tool/check_layer_imports.dart`(Flutter CI 규칙 검사)가 막고,
  이미 있는 예외는 `tool/layer_imports_allowed.txt`에 동결돼 있다 — 줄을 지울 수는 있어도 더하지 않는다.
- **디자인 토큰 하드코딩 금지.** 색·폰트·간격은 반드시 `core/theme/`의 `AppColors` / `AppTypography` / `AppSpacing`을 통해 쓴다.
  ```dart
  // ❌ Color(0xFF443E39), fontSize: 28
  // ✅ AppColors.textPrimary, AppTypography.title
  ```
- **글자 배율은 `core/layout/app_text_scale.dart`(`AppTextScale`) 한 곳에서 정한다.** 시스템 글자 크기(1.0 미만은 1.0) × 폰 폭 배율(창 폭/393)이라 글자 토큰은 고정 pt 로 두고 `.sp` 를 쓰지 않는다. 화면에서 `TextScaler.noScaling`·숫자 `TextScaler.linear(…)` 로 덮지 않고, `TextPainter` 로 글자를 잴 때는 `MediaQuery.textScalerOf(context)` 를 넘긴다. 글자가 기기마다 커질 수 있으니 글자가 든 칸 높이를 고정하지 않는다. 시뮬레이터(393 · 1.0)만 보면 안 드러난다 — 원인과 실측은 #940.
- **창 크기·방향은 `context.sizeClass` / `context.isLandscape` / `context.layout` 으로만 읽는다.** 화면에서 `600`·`840` 같은 breakpoint 를 직접 비교하거나 `1.sw`·`ScreenUtil()` 을 부르지 않는다. 시트·팝업은 `showElumSheet`·`showElumDialog` 로만 띄운다. 태블릿 설계는 `docs/superpowers/specs/2026-10-19-tablet-support-design.md`.
- **화면 위젯은 `ConsumerWidget` 우선.** `StatefulWidget`은 애니메이션 컨트롤러가 필요할 때만.
- **`build()` 안에서 비즈니스 로직 금지.** provider 또는 notifier로 뺀다.
- 한 파일 300줄을 넘기면 위젯을 분리한다.
- **사용자에게 보이는 문구는 코드에 쓰지 않는다.** `lib/l10n/app_ko.arb` 에만 키를 더하고(다른 언어는 번역 단계가 채운다) 위젯은 `context.l10n.키`, `context` 없는 층은 `appL10n.키` 를 쓴다. `cd client && flutter gen-l10n` 후 생성 파일을 함께 커밋하고, `dart run tool/check_hangul_literals.dart lib` 가 0줄이어야 한다.
- **조사·개수·날짜를 코드로 조립하지 않는다.** 조사는 ARB `batchim` select + `batchimOf`, 개수는 ICU `plural`, 날짜는 `core/l10n/date_labels.dart`.
- **카드·일과 글(AI가 만든 글, 일과 제목·보상)을 그리는 위젯은 `ContentLocale` 로 일과 언어를 입힌다.** 버튼·메뉴는 휴대폰 언어(`context.l10n`)로 둔다.

### 아동 모드 전용 규칙

아동 모드는 발달장애 아동이 직접 조작한다. 아래는 접근성 요구사항이자 서비스 정체성이다.

- 터치 타겟 **최소 64×64** (일반 44보다 크게)
- 한 화면에 **행동 하나**, 선택지 2개 이하
- 애니메이션은 **300ms 이상** — 급격한 전환은 쓰지 않는다
- 텍스트 최소 20sp, 입력 오류(암호·코드 틀림)는 빨강·경고 아이콘 없이 흔들림으로만 알린다
- **예외 — 실패 팝업.** 실패를 알리는 팝업은 이룸이 화면도 시안 `팝업` 변형 `로그인실패`
  (1045:5079, 붉은 느낌표 + 붉은 `확인`) 그대로다. 시안에 노란·순한 변형이 없다
  (#433, 2026-09-27 사용자 결정 — #242 의 노란 경고를 뒤집었다). 실패는 `showFailure` 하나로 띄우고,
  **실패를 스낵바로 띄우지 않는다.** 스낵바는 성공 알림에만 쓴다

### 서버 연동 규칙 (중요)

**API를 붙일 땐 반드시 `server/`의 실제 코드를 읽고 맞춘다.**
`docs/06-api-spec.md`는 초안이라 실제 구현과 다를 수 있다. **서버 코드가 기준이다.**

| 확인할 것 | 위치 |
| --- | --- |
| 엔드포인트 | `server/src/main/java/**/application/controller/*Controller.java` |
| 요청·응답 필드 | 같은 패키지의 `dto/` |
| enum 값 | `server/src/main/java/**/infrastructure/entity/*.java` |

이미 맞춰둔 계약:

- `SupportGoal` → `member/infrastructure/entity/SupportGoal.java`
  (`STEP_BY_STEP` / `PREPARE_ITEMS` / `PREPARE_NEW` / `INDEPENDENT`)
- `ActionCard` → `routine/.../RoutineStepResponse.java`
  (`id` / `stepOrder` / `description` / `imagePath` / `completed` / `completedAt`)

#### `/api/routines` 계약 요약

| 메서드 | 경로 | 용도 |
| --- | --- | --- |
| POST | `/api/routines/questions` | AI 추가 질문 생성 (**실패해도 항상 200**) |
| POST | `/api/routines` | 일과 생성 → 카드 생성 |
| GET | `/api/routines/{id}` | 단건 조회 |
| PATCH | `/api/routines/{id}/revise` | 피드백으로 재생성 |
| PATCH | `/api/routines/{id}/confirm` | **보호자 승인** (이후 아동에게 노출) |
| PATCH | `/api/routines/{id}/steps/{stepId}` | 단계 문장 수정 |
| PATCH | `.../steps/{stepId}/complete` \| `/cancel` | 아동 수행 체크 (단건, 순서 검사 있음) |
| PUT | `/api/routines/{id}/progress` | **완료 집합 통째 반영** (오프라인 퍼스트 동기화, 멱등, 순서 검사 없음 — 이슈 #140) |

**`RoutineResponse`의 `rawInputText`·`sanitizedInputText`** — AI DLP는 쓰지 않는다(루트 CLAUDE.md 서비스 원칙 2, #377).
전/후 비교 화면을 만들지 않고, 화면에서 "가린다"고 말하지 않는다.

> ⚠️ `rawInputText`는 **원문이므로 로그에 남기지 않는다.** 서버도 `@LogMonitoring(logResult=false)`로
> 막아뒀다. 클라이언트 로깅 인터셉터는 원문 필드(`rawInputText`·`sanitizedInputText`·`answers`·`rewardText`)를 `****`로 가린다.

> 서버 enum이나 필드명이 바뀌면 **클라이언트 도메인 모델을 먼저 맞추고** 테스트를 돌린다.
> 서버 `CrossStackContractTest` 가 앱 enum 값과 서버 enum 을 대조한다.

### 브랜치 전략 (필수)

**구현은 `develop`에서 한다. `main`에 직접 커밋하지 않는다.**

```
develop  ← 작업을 모으는 브랜치 (여기서 구현)
  ↓ 릴리스 PR
main     ← 배포 트리거 (버전·릴리스 노트 자동 관리)
```

작업 순서: **설계 → 이슈 생성 → (워크트리 생성) → 구현 → 커밋**

- 이슈 생성: `/pro-github`
- 워크트리: `/pro-init-worktree` — 브랜치명 `YYYYMMDD_#이슈번호_제목`
- 배포: `/pro-changelog-deploy` (main push만으로는 배포되지 않는다)

> 시간이 급하면 워크트리 없이 `develop`에서 직접 작업해도 된다.
> 다만 **`main` 직접 커밋은 하지 않는다** — 배포가 자동 트리거된다.

### 금지

- `print()` — 기록은 `AppLogger` (의견 보내기 첨부 기록에 쌓임). `debugPrint()` 직접 호출은 `design_rules.yaml` `debug-print-direct` 예외 목록만
- 보호자 입력 원문을 로그에 남기는 것 (루트 docs 원칙 5번)
- 아동 화면에 **미승인 카드** 렌더링 (원칙 3번)
- **추측으로 API 필드명 짓기** — 서버 코드를 열어보고 쓴다
- **URL·타임아웃 등 환경값 하드코딩** — `AppConfig` 경유
- **에셋 경로 문자열 직접 쓰기** — `AppAssets` 경유

---

## 🔧 관리 포인트 (여기부터가 유지보수의 핵심)

무엇을 고칠 때 **어디를 함께 고쳐야 하는지**를 정리한다.
한 곳만 고치면 조용히 어긋나는 것들이라, 작업 전에 이 표를 먼저 본다.

### 1. 환경변수를 추가할 때

값이 환경(로컬/운영)에 따라 달라지거나 나중에 조정될 여지가 있으면 **코드에 박지 말고 `.env`로 뺀다.**

| 순서 | 할 일 |
| --- | --- |
| 1 | `.env.example`에 키 + 설명 주석 추가 (**커밋함** — 어떤 키가 필요한지의 유일한 문서) |
| 2 | `lib/core/config/app_config.dart`에 getter 추가 (**기본값 필수**) |
| 3 | 로컬 `.env`에도 추가 (**커밋 안 함**) |
| 4 | 배포용이면 GitHub Secret `CLIENT_ENV_FILE` 갱신 (**배포 전에** — 아래 참조) |

```dart
// AppConfig에 추가할 때 — 값이 없거나 형식이 틀려도 앱은 떠야 한다
static int get retryCount => _int('ELUM_RETRY_COUNT', 3);
```

> **기본값 없는 환경변수를 만들지 않는다.** `.env`를 안 만든 신규 개발자의 앱이 죽으면
> 원인을 찾는 데 시간이 갈린다. `AppConfig.load()`는 `.env`가 없어도 경고만 남기고 진행한다.

**민감값 판단 기준**: 서버 주소·타임아웃 같은 건 `.env`로 충분하다.
API 키·인증서처럼 **유출되면 안 되는 값**은 반드시 GitHub Secret으로만 관리하고
`.env.example`에는 빈 값으로 둔다.

#### 배포 빌드의 `.env`는 로컬 파일이 아니라 GitHub Secret에서 온다 ⚠️

빌드된 앱(Firebase·TestFlight·테스트 APK)의 `.env`는 워크플로우의 `Create .env file`
스텝이 Secret **`CLIENT_ENV_FILE`** 로 만든다. `.env`는 `.gitignore` 대상이라 커밋되지
않으므로 **로컬 `.env`를 고쳐도 배포 앱은 바뀌지 않는다.**

##### Secret 갱신 방법 — `/pro-github`에 맡긴다

로컬 `.env`를 고쳤으면 Secret도 함께 갱신한다. `gh` CLI는 쓰지 않는다.

```
/pro-github 로 CLIENT_ENV_FILE secret을 client/.env 내용으로 갱신해줘
```

Secret은 **쓰기만 되고 읽을 수 없다.** 현재 값이 무엇인지 확인할 방법이 없으므로,
"이미 맞겠지"라고 넘기지 말고 `.env`를 고쳤으면 무조건 갱신한다.

> ⚠️ **`.env` 내용을 대화·이슈·커밋 메시지에 붙여넣지 않는다.** 파일 경로만 넘기면
> 스킬이 알아서 읽어 올린다. 값 자체를 텍스트로 남기면 그게 곧 유출이다.

**순서가 중요하다 — 배포보다 Secret이 먼저다.**

```
1. 로컬 .env 수정
2. Secret 갱신          ← 여기가 먼저
3. 커밋 · 푸시 · 배포
```

`main` push가 빌드 워크플로우를 즉시 트리거하므로, 배포 후에 Secret을 갱신하면
**그 빌드에는 이전 값이 들어간다.** 앱은 정상 실행되므로 증상도 없다.
실제로 v1.0.59 배포 때 Secret 갱신이 빌드 시작보다 12초 앞서 겨우 반영됐다.

이미 배포한 뒤에 갱신했다면 워크플로우를 다시 돌린다 (`workflow_dispatch`).

> **Secret 이름을 바꾸거나 새 워크플로우를 추가할 땐 이 이름을 반드시 맞춘다.**
> 이름이 어긋나면 GitHub은 경고 없이 **빈 문자열**을 주고, `AppConfig`가 기본값으로
> 폴백해 앱이 정상 실행된다 — 즉 **틀린 설정으로 배포돼도 아무 증상이 없다.**
> 실제로 이 불일치(`ENV_FILE` vs `CLIENT_ENV_FILE`)로 빈 `.env`가 배포된 적이 있다.
> → [사고 기록](./docs/troubleshooting.md#배포된-앱에만-개발자-도구-버튼이-안-보임)

그래서 실제 빌드 잡에 **`Verify .env has required keys`** 스텝을 두어 `ELUM_API_BASE_URL`이
없으면 빌드를 실패시킨다. **이 스텝을 지우지 않는다.**

배포 앱의 설정이 의심되면 추측하지 말고 APK를 직접 연다:

```bash
unzip -p app-release.apk assets/flutter_assets/.env
```

##### 빌드 프로파일 — 테스트 빌드만 개발자 도구를 켠다

**한시적 예외가 아니라 상시 정책이다.** 같은 코드라도 어디로 나가느냐에 따라
개발 키를 다르게 준다.

| 빌드 | 트리거 | 프로파일 | 개발자 도구 |
| --- | --- | :-: | :-: |
| Android 테스트 APK | 이슈·PR 댓글 `@projectops apk build` | `test` | **켬** |
| iOS 테스트 TestFlight | 댓글 `@projectops ios build` | `test` | **켬** |
| Android Firebase | `main` push | `release` | 끔 |
| Android PlayStore | `main` push | `release` | 끔 |
| Android 자체호스팅 | `main` push | `release` | 끔 |
| iOS TestFlight (배포) | `main` push | `release` | 끔 |

> 댓글 `@projectops app build`는 Android·iOS를 **둘 다** 돌린다.
> 뒤에 브랜치명을 붙이면 그 브랜치를 빌드한다 — `@projectops apk build 20260918_#219_...`

**적용은 스크립트 한 곳이 한다.**

```bash
client/tool/apply_build_profile.sh <test|release> <.env 경로>
```

- `test` — 디버깅 버튼 + 네트워크 로그를 켠다
- `release` — 개발 키를 전부 끄고 **QA 토큰을 지운 뒤**, 하나라도 켜져 있으면 **빌드를 세운다**

⚠️ **개발 키가 새로 생기면 이 스크립트의 `DEV_KEYS`만 고친다.**
워크플로 6개에 `sed`를 흩뿌리던 시절에는 한 군데를 빠뜨려도 조용히 지나갔다.
실제로 `ELUM_ENABLE_NETWORK_LOG`가 그랬다 — 개발자 도구는 켜졌는데 네트워크 로그는
꺼져 있어 **QA가 백엔드 응답을 못 봤다.**

> `.env` 생성이 **잡마다 따로** 일어난다. 실제 빌드가 도는 잡에서 프로파일을 적용하지
> 않으면 반영되지 않으므로, 스텝을 옮기거나 지울 땐 잡 단위로 확인한다.
> 스크립트는 `sed -i`를 쓰지 않는다 — GNU/BSD 문법이 갈려 한쪽에서 조용히 통과한다.

**출시 때도 `lib/core/dev/`를 지우지 않는다** (이슈 #220에서 결정).
코드는 바이너리에 남지만 `showDevTools=false`라 실행 경로가 없고, QA 토큰은
`release` 프로파일이 `.env`에서 지운다. **지키는 선은 코드가 아니라 값이다.**

폴더 삭제를 자동화하면 `app.dart`의 오버레이 한 줄까지 빌드 중에 손대야 해
얻는 것보다 깨질 위험이 크다.

### 2. Figma 화면을 구현할 때 — 에셋 우선 원칙 ⚠️ 최우선

> **원본이 있으면 절대 추측하지 않는다. 이 문서에서 가장 중요한 규칙이다.**

지금까지 발생한 사고 3건(버튼 색 추측 / enum 불일치 / 일러스트가 사각형)의 원인이
**전부 동일**하다 — 원본이 있는데 추측했다. → [사고 기록](./docs/troubleshooting.md)

**화면 구현 순서 (건너뛰지 말 것)**

| 순서 | 할 일 |
| --- | --- |
| 1 | `mcp__figma__get_figma_data`로 **해당 노드 덤프 조회** |
| 2 | `mcp__figma__download_figma_images`로 **프레임 전체를 PNG로 받아 눈으로 본다** |
| 3 | 덤프에서 `type: IMAGE-SVG`, `type: COMPONENT`, `type: INSTANCE`를 **전부 목록화** |
| 4 | 그것들을 `download_figma_images`로 **먼저 다운로드** |
| 5 | `AppAssets`에 상수 추가 |
| 6 | **그 다음에야** 코드를 쓴다 |
| 7 | 구현 후 **시뮬레이터 화면과 PNG를 나란히 놓고 비교** |

#### 덤프만 믿지 않는다 — 렌더된 PNG가 기준이다 ⚠️

**JSON 덤프에는 화면에 그려지지 않는 레이어까지 섞여 나온다.**

로딩 화면(262:4569)에서 실제로 겪은 일이다. 덤프에 `아이가 이해하기 쉬운 말로
바꿔요`(262:4678)가 있길래 "코드가 틀렸다"고 판단해 고쳤는데, PNG를 받아 보니
화면에는 `추가 질문을 생각하고 있어요`가 나왔다. **멀쩡한 문구를 틀린 값으로
바꾼 것이다.** 숨겨진 레이어이거나 다른 variant였다.

> 덤프는 **좌표·색·크기**를 읽는 데 쓰고, **무엇이 화면에 보이는가**는 PNG로 확인한다.
> 둘이 다르면 PNG가 기준이다.

**절대 금지**

- ❌ 도형(원·곡선·캐릭터·일러스트)을 `Container`/`CustomPaint`/`BoxDecoration`으로 그리기
- ❌ 그라데이션이 들어간 요소를 코드로 재현하기
- ❌ "대충 비슷하게" 만들고 나중에 맞추기

```dart
// ❌ 이렇게 하다 병아리가 사각형이 됐다
Container(decoration: BoxDecoration(gradient: RadialGradient(...)))

// ✅ SVG 안에 둥근 path와 그라데이션이 이미 들어있다
SvgPicture.asset(AppAssets.splashChickBody, width: 393.w)
```

**코드로 그려도 되는 것**: 단색 배경, 직사각형 카드, 테두리, 단순 선형 그라데이션(배경 정도).
그 외 형태가 있는 것은 **전부 에셋**이다.

**좌표·크기는 ScreenUtil로**

Figma 좌표(393×852 기준)를 그대로 쓰되 `.w`/`.h`/`.sp`를 붙인다.
비율을 손으로 계산하지 않는다.

```dart
Positioned(left: 115.w, top: 214.h, child: SvgPicture.asset(AppAssets.logo, width: 164.w))
```

**정사각형은 가로세로 모두 `.w`를 쓴다.** 아이콘·원형 배지에 `.w`/`.h`를 섞으면
기기 화면비가 다를 때 찌그러진다. 원은 원으로 남아야 한다.

```dart
// ❌ 화면비가 다르면 타원이 된다
SizedBox(width: 20.w, height: 20.h)
// ✅
SizedBox(width: 20.w, height: 20.w)
```

#### Figma 좌표는 Spacer로 흉내내지 않는다 ⚠️

**Figma는 절대 좌표다. `Column` + `Spacer`로 남는 공간을 배분하면 시안과 달라진다.**

로딩 화면(262:4569)에서 실제로 겪은 일이다. `Spacer(flex:5)` : `Expanded(flex:9)`로
위아래를 나눴더니 체크리스트가 **화면 바닥에 박혔다.** Figma는 y=569(약 67% 지점)인데,
Spacer는 "남는 공간을 나눌" 뿐이라 요소가 항상 끝으로 밀린다.

```dart
// ❌ 체크리스트가 화면 맨 아래로 밀린다
Column(children: [Spacer(flex: 5), ...상단, Expanded(flex: 9), 체크리스트])

// ✅ Figma y좌표를 그대로 옮긴다 (상단바 높이를 뺀 값)
Stack(children: [
  Positioned(top: (569 - topBarH).h, left: 54.w, child: 체크리스트),
])
```

| 상황 | 배치 방법 |
|---|---|
| 요소 위치가 Figma에 고정돼 있다 | `Stack` + `Positioned` — 좌표를 그대로 옮긴다 |
| 내용이 늘어나 스크롤이 필요하다 | `SingleChildScrollView` + 상단 여백 `SizedBox((y - topBarH).h)` |
| 화면 하단 고정 CTA | `Column` 맨 아래 — 이건 Spacer가 맞다 |

**제목·문단은 Figma 폭을 고정한다.** 화면 폭을 다 쓰면 줄바꿈 위치가 시안과 달라진다.
실제로 `물건이 있나요?`가 `있나 / 요?`로 꺾인 적이 있다 (262:4766은 제목 폭 307).

#### 에셋 파일 추가 절차

| 순서 | 할 일 |
| --- | --- |
| 1 | `assets/images/`에 파일 배치 (Figma에서 SVG 추출) |
| 2 | `lib/core/assets/app_assets.dart`에 상수/함수 추가 |
| 3 | `pubspec.yaml`의 `assets:`는 디렉토리 단위라 **보통 수정 불필요** |

> 위젯에 `'assets/images/foo.svg'`를 직접 쓰지 않는다. 오타는 런타임에야 드러난다.
> 로고(`logo_elum.svg`)는 원본이 레포 루트 `brand/` 에 있고 이 폴더 사본은 `python3 -I brand/sync_brand_assets.py` 로만 만든다 (손으로 고치지 않는다, CI 가 대조).
> enum과 1:1 대응하는 에셋은 `switch`로 매핑해 **새 enum 값 추가 시 컴파일 에러**로 잡히게 한다.

### 3. 디자인 토큰을 바꿀 때

**Figma가 바뀌면 코드보다 `docs/design-system.md`를 먼저 고친다.**

| 순서 | 할 일 |
| --- | --- |
| 1 | Figma **컴포넌트셋 원본**에서 값 확인 (인스턴스는 특정 variant만 보여준다) |
| 2 | `docs/design-system.md` 표 갱신 |
| 3 | `lib/core/theme/app_colors.dart` 등 토큰 수정 |

> **인스턴스가 아니라 컴포넌트셋이 원본이다.** 인스턴스는 특정 variant 하나만 보여준다.
> → [버튼 색을 잘못 읽은 사고](./docs/troubleshooting.md#버튼-enable-색을-잘못-읽음)

#### 토큰 파일은 하나다

**모든 색은 `lib/core/theme/app_colors.dart`, 모든 폰트는 `app_typography.dart`.**
화면이 늘어나도 파일을 나누지 않는다. 찾을 곳이 하나여야 한다.

#### 같은 색이어도 쓰임이 다르면 토큰을 나눈다 ⚠️

HEX가 같다고 합치지 않는다. 합치면 **한쪽만 바꿔야 할 때 못 바꾼다.**

```dart
catSelectedBorder: Color(0xFF9CADF1),  // 캐릭터 선택 테두리
homeCardTitle:     Color(0xFF9CADF1),  // 홈 카드 제목 ← 값이 같아도 따로
```

판단 기준은 **"이 둘은 항상 같이 바뀌어야 하는가?"** 아니라면 나눈다.
중복 상수 몇 줄보다, 색이 엉뚱한 화면까지 번지는 비용이 크다.
(실제로 셋을 묶었다가 목표 칩에 여우색이 들어간 적이 있다 — 이슈 #11)

#### 새 크기가 나오면 토큰을 추가한다 — `copyWith(fontSize:)` 금지

```dart
// ❌ Figma가 17→18로 바뀔 때 grep으로 못 찾는다
context.typo.subtitle.copyWith(fontSize: 17, color: ...)
// ✅
context.typo.cardTitle.copyWith(color: ...)
```

`copyWith`로 **색만** 주는 건 정상이다.

#### `AppColors`에 필드를 추가하면 5곳을 고친다

선언 / 생성자 / `light` / `copyWith` / `lerp`.
앞 3개는 컴파일러가 잡지만 **`copyWith`·`lerp` 누락은 안 잡힌다.**
`lerp`를 빠뜨리면 테마 전환 애니메이션에서만 드러난다.

상세와 전체 토큰표는 [docs/design-system.md](./docs/design-system.md#색상-appcolors).

### 4. 서버 API가 바뀔 때

| 순서 | 할 일 |
| --- | --- |
| 1 | `server/`의 Controller·Entity·DTO를 **직접 읽는다** |
| 2 | 클라이언트 도메인 모델(enum `apiValue`, 모델 필드명) 수정 |
| 3 | 서버 `CrossStackContractTest` — 앱·서버 값 대조 (`cd server && ./gradlew test --tests '*CrossStackContractTest*'`) |

> **문서가 아니라 서버 코드가 기준이다.**
> → [enum 불일치 사고](./docs/troubleshooting.md#supportgoal-enum-값이-서버와-전부-달랐음)

### 5. 화면을 추가할 때

| 순서 | 할 일 |
| --- | --- |
| 1 | `Routes`에 경로 상수 추가 (문자열 직접 쓰지 않음) |
| 2 | `createRouter()`에 `GoRoute` 등록 |
| 3 | 시뮬레이터에서 화면을 직접 띄워 확인한다 (§6 참조) |
| 4 | `features/<기능>/presentation/`에 화면 작성 |
| 5 | 화면 전용 위젯은 그 아래 `widgets/`에 |

**화면 이동 규칙**

- 뒤로가기·돌아가기는 `context.popOrHome()`. 인자 없는 `context.pop()` 은 쓰지 않는다
  (`go` 로 열린 화면에서 pop 은 예외를 던져 버튼이 먹통이 된다).
- "지금 상태의 홈"은 `core/router/app_destination.dart` 한 곳에서 정한다. 시작 화면·뒤로가기가 함께 쓴다.
- 로그아웃·탈퇴의 로컬 정리는 `wipeLocalAccount`, 세션 만료는 `handleSessionExpired`.
- 경로나 계정 상태가 바뀌는 길(로그인·로그아웃·탈퇴·재가입)을 더하면 시뮬레이터에서 그 길을 끝까지 밟아 본다.

**공통 위젯 승격 기준**: 두 번째 화면이 같은 위젯을 필요로 할 때 `core/widgets/`로 옮긴다.
화면 하나만 보고 미리 공통화하면 파라미터가 계속 붙어 결국 아무도 못 고치는 위젯이 된다.

### 6. 검증 — 앱 테스트는 두지 않는다 (2026-10-20, #848)

앱 테스트(`client/test`)는 실행 비용에 비해 얻는 것이 적어 지웠다. 앱 쪽 검증은 아래 표로 한다.

| 무엇을 | 어떻게 | 어디서 |
| --- | --- | --- |
| 정적 분석 | `flutter analyze --no-fatal-infos` | 로컬 · Flutter CI |
| 계층 import 방향 · 이룸이 화면의 광고·결제·Pro·크레딧 import 금지 (동결 불가, `docs/08` §5-10) | `dart run tool/check_layer_imports.dart` (동결 목록 `tool/layer_imports_allowed.txt`) | 로컬 · Flutter CI |
| 디자인 규칙 (시안 색 · 글자 조합 · 간격 · 모서리 · fi-br 아이콘 · Material 기본 부품 · 공통 부품 우회: 진동 · 하단 흐림 · 일과 줄 치수 · 암호 점 칸 · `context.pop()` · `debugPrint` 직접 호출) | `dart run tool/check_design_rules.dart` (원본 `tool/design_rules.yaml` · 동결 `tool/design_rules_allowed.txt` · 절차 `docs/design-language.md` §10) | 로컬 · Flutter CI |
| 화면 문구 하드코딩 | `dart run tool/check_hangul_literals.dart lib` (0줄이어야 한다) | 로컬 · Flutter CI |
| 네이티브 언어 등록 (OS 앱별 언어 목록 = 연 언어, iOS 권한 문구 키) | `dart run tool/check_native_locales.dart` (원본 `lib/core/l10n/app_locales.dart` `openedAppLocales` · 여는 순서 `docs/store/locales/README.md`) | 로컬 · Flutter CI |
| 로컬 저장 키 범위 (키마다 계정 범위 · 기기 범위 분류) | `dart run tool/check_storage_scopes.dart` (원본 `lib/core/storage/storage_keys.dart` 키 상수와 분류 목록 · 새 키는 여기 상수 + 분류 한 곳 + `shared_prefs/` 의 맞는 조각 mixin) | 로컬 · Flutter CI |
| 안 쓰는 코드 (진입점에서 안 닿는 dart 파일 · 안 쓰는 ARB 키 · 안 쓰는 AppAssets 상수 · 이름이 안 나오는 에셋 파일) | `dart run tool/check_unused_code.dart` (예외는 스크립트 안 목록에 이유와 함께) | 로컬 |
| 서버 계약 (에러 코드·공유 enum·연결 암호·의견 기록 표지) | 서버 `CrossStackContractTest` 가 앱 소스를 읽어 대조 | `cd server && ./gradlew test --tests '*CrossStackContractTest*'` |
| 실제 동작 | 시뮬레이터·실기기에서 직접 띄워 확인 (`/pro-launch`) | 로컬 |

- 서버 enum·에러 코드를 바꾸면 앱 값을 맞춘 뒤 `CrossStackContractTest` 를 돌린다.
- 화면을 바꿨으면 라이트·다크, 폰·태블릿에서 직접 띄워 본다. 분석 통과만으로 완료라고 하지 않는다.

### 7. 코드 생성이 필요할 때

Freezed 모델(`@freezed`)을 수정하면 **반드시** 재생성한다. 안 하면 "파라미터가 없다"는
엉뚱한 컴파일 에러가 난다.

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 알아둘 함정 — 증상별 빠른 조회

증상이 익숙하면 아래에서 찾고, 상세는 [트러블슈팅 문서](./docs/troubleshooting.md)를 본다.

| 증상 | 한 줄 대응 |
| --- | --- |
| 일러스트가 네모나게 나옴 | 도형을 코드로 그렸다 → SVG 다운로드 (§2) |
| `Failed to compile build script` | build hook 가진 패키지가 원인 → 제외/대체 |
| "No named parameter" 인데 코드는 맞음 | Freezed 생성 파일이 낡음 → `build_runner build` |
| 코드 생성 패키지 추가 실패 | analyzer 버전 충돌 → `--dry-run`으로 먼저 확인 |
| 폰트가 안 나옴 | `pubspec.yaml` 선언 누락 → `FontManifest.json` 확인 |
| 텍스트인 줄 알았는데 폰트가 없음 | 실은 이미지일 수 있다 → Figma 노드 타입 확인 |
| 화면 문구에 조사만 남음 | 사용자 입력이 빈 값 → 대체어 getter |

> **새 문제를 해결했으면 [트러블슈팅 문서](./docs/troubleshooting.md)에 기록한다.**
> 템플릿이 있고, **재발 방지 칸(규칙/테스트)을 반드시 채운다.**
> 기록만 하고 끝나면 같은 문제가 또 난다.

## 폰트

`assets/fonts/`에 설치 완료. `pubspec.yaml`에 선언되어 있다.

| Figma 이름 | 파일 | weight |
| --- | --- | --- |
| Tmoney RoundWind (800) | `TmoneyRoundWindExtraBold.ttf` | `w800` |
| Tmoney RoundWind (400) | `TmoneyRoundWindRegular.ttf` | `w400` |

> `Cloudsofa_namgim`(로고 64px)은 **아직 미확보**. 로고는 당분간 SVG/이미지 에셋으로 처리하고,
> 폰트로 렌더링하지 않는다. → [docs/design-system.md](./docs/design-system.md#미확보-폰트)

## 자주 쓰는 명령

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Freezed/Riverpod 코드 생성
flutter analyze
flutter run
```

> Freezed 모델이나 `@riverpod` provider를 수정하면 **반드시 build_runner를 다시 돌린다.**

## 미확정 사항

- 서버 base URL은 확정 — `AppConfig.apiBaseUrl` (`.env`의 `ELUM_API_BASE_URL`, 기본값 `https://api.elum.suhsaechan.kr`)
- 아동 모드 → 보호자 모드 전환 시 PIN 검증 로직 (온보딩에서 PIN 저장까지만 구현)
- 캐릭터 에셋(여우/고양이 외 추가분) 확보 여부
