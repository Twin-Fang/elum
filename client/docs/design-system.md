# 디자인 시스템 — 이룸(ELUM)

> 출처: Figma `이룸` 파일, 최상위 트리 (node `238:1846`)
> [Figma 링크](https://www.figma.com/design/VSmGuv1iuOpLZmp6QeBHWr/%EC%9D%B4%EB%A3%B8?node-id=238-1846&m=dev)
>
> 아래 값은 **Figma에서 직접 추출**한 것이다. 눈대중으로 바꾸지 말고, 디자인이 바뀌면 이 문서를 먼저 고친다.

## 기준 캔버스

| 항목 | 값 |
| --- | --- |
| 프레임 크기 | **393 × 852** (iPhone 16 / 15 Pro) |
| 좌우 기본 여백 | **24px** |
| 배경색 | `#F7F2EF` (따뜻한 아이보리) |

> 다른 화면 크기 대응은 `MediaQuery` 기반 비율 계산이 아니라 **Flutter 기본 레이아웃 위젯**으로 흡수한다.
> 393 기준 좌표는 "이 간격이 의도된 값"이라는 근거이지, 절대 좌표로 박으라는 뜻이 아니다.

## 색상 (AppColors)

> **모든 색은 `lib/core/theme/app_colors.dart` 한 파일에 모인다.**
> 화면별로 색 파일을 나누지 않는다. 색을 찾을 때 뒤질 곳이 하나여야 한다.

### 같은 색이어도 쓰임이 다르면 토큰을 나눈다 ⚠️ 이 문서의 핵심 규칙

**HEX가 같다고 토큰을 합치지 않는다.** 합치면 한쪽만 바꿔야 할 때 못 바꾼다.

```dart
catSelectedBorder: Color(0xFF9CADF1),  // 캐릭터 카드 선택 테두리
homeCardTitle:     Color(0xFF9CADF1),  // 홈 카드 제목  ← 값이 같아도 따로 둔다
```

디자이너가 홈 카드 제목만 보라색으로 바꿔도 캐릭터 선택 테두리는 그대로여야 한다.
토큰이 하나면 둘 중 하나는 반드시 틀린 색이 된다.

**판단 기준 — "이 둘은 항상 같이 바뀌어야 하는가?"**

| 답 | 처리 |
| --- | --- |
| 예 (같은 의미) | 토큰 하나를 공유한다 |
| 아니오 (우연히 값이 같음) | **토큰을 나눈다. 중복 상수를 허용한다** |

중복 상수 몇 줄이 늘어나는 비용보다, 색이 엉뚱한 화면까지 번지는 비용이 훨씬 크다.
실제로 이 셋을 묶었다가 목표 칩에 여우색이 들어간 사고가 있었다 (아래 [선택 상태](#선택-상태--용도마다-색이-다르다-) 참조).

### 토큰을 추가할 때 고칠 5곳

`AppColors`는 `ThemeExtension`이라 한 필드가 5곳에 나온다. **하나라도 빠지면 조용히 어긋난다.**

| 순서 | 위치 | 빠뜨리면 |
| --- | --- | --- |
| 1 | 필드 선언 (+ 용도 주석 · Figma 노드 ID) | 컴파일 에러 |
| 2 | 생성자 `required this.x` | 컴파일 에러 |
| 3 | `light` 인스턴스 값 | 컴파일 에러 |
| 4 | `copyWith` | 테마 부분 변경 시 값이 리셋된다 |
| 5 | `lerp` | **테마 전환 애니메이션에서만 드러난다 — 가장 놓치기 쉽다** |

1~3은 컴파일러가 잡아주지만 **4·5는 잡아주지 않는다.** 추가 후 반드시 눈으로 확인한다.

### 기본

| 토큰 | HEX | 용도 |
| --- | --- | --- |
| `background` | `#F7F2EF` | 온보딩 화면 배경 |
| `surface` | `#FFFFFF` | 카드·입력 필드 배경 |
| `textPrimary` | `#242634` | 제목·본문 |
| `textSecondary` | `#66686F` | 보조 설명 문구 |

**읽는 보조 글 회색은 원본이 하나다** (`AppColors.readableMutedText` `#66686F`, 2026-12-08 소유자 결정: 피클 UI 기준, #1644).
`textSecondary` · `settingsGroupLabel` · `settingsCardValue` · `myInfoMetaText` · `talkMetaText` · `creditMutedText` ·
`creditHistoryMutedText` · `notificationMutedText` · `peopleTextSecondary` · `routineTileLabel` · `navItemUnselected` 등 읽는 글 토큰이 이 값을 가리킨다.
아래 표에서 이 토큰들의 옛 값(`#74757D`)은 시안 값이다. 흐려야 뜻이 있는 것(`textFieldHint` · `textPlaceholder` · `buttonDisabledText` ·
`settingsChevron` · `sheetHandle` · `rewardEmptyLabel`)과 밤하늘 · AI 흐름 회색은 그대로다.
| `textPlaceholder` | `#DADADA` | 입력 필드 placeholder |
| `border` | `#EFEFEF` | 입력 필드 테두리 (1px) |

### 브랜드 / 강조

| 토큰 | HEX | 용도 |
| --- | --- | --- |
| `brandPeach` | `#FFC9BB` | 브랜드 주색 (부드러운 살구) |
| `brandOrange` | `#FF8B22` | 강조·활성 상태 |
| `accentYellow` | `#FFD629` | 별 보상 |
| `accentGold` | `#F3C500` | 별 보상 (그림자) |
| `warmBrown` | `#443E39` | 시작 화면 텍스트 |

### 버튼 (컴포넌트셋 `187:299` — `일반 버튼`)

| 상태 | 배경 | 텍스트 |
| --- | --- | --- |
| **enable** | `#242634` | `#FFFFFF` |
| **disable** | `#818393` | `rgba(255,255,255,0.5)` |

> 온보딩 프레임의 인스턴스는 대부분 `disable`로 찍혀 있지만,
> 컴포넌트셋에는 `Property 1=enable` / `=disable` 두 variant가 정의되어 있다.
> **인스턴스가 아니라 컴포넌트셋(`187:299`)이 원본**이다.

### 되돌릴 수 없는 동작 — 흐리게가 아니라 위험색 ⚠️

**파괴적 항목을 흐린 색으로 표시하지 않는다.** 이 앱에서 흐린 색(`textSecondary`
`buttonDisabled`)은 **"지금은 쓸 수 없다"**는 뜻이다. 위험을 알리려고 흐리게 쓰면
사용자는 "누를 수 없는 항목"으로 읽는다. 실제로 설정 화면의 `회원탈퇴`가
비활성처럼 보였다 (이슈 #188).

| 역할 | 토큰 | 값 | 쓰는 곳 |
| --- | --- | --- | --- |
| 되돌릴 수 없음 | `danger` / `dangerText` | `#BB3F38` / `#FFFFFF` | 회원탈퇴 라벨, 탈퇴 확인 버튼 |
| 물러나기 | `buttonNeutral` / `buttonNeutralText` | `#EFEDEA` / `#242634` | 확인 시트의 `취소` |
| 되돌릴 수 있음 | `buttonEnabled` / `buttonEnabledText` | `#242634` / `#FFFFFF` | 로그아웃 확인 버튼 |

**확인 시트의 강조는 물러나는 쪽에 둔다.** 파괴 쪽이 기본 버튼색이면 시트 전체가
"이걸 누르세요"로 읽힌다. 취소에 `buttonDisabled`를 쓰면 **물러날 수 없는 것처럼**
보여 더 나쁘다 — 취소는 언제나 눌러도 되므로 항상 열려 있어 보여야 한다.

```dart
// ✅ 역할로 고른다
kind: destructive ? _SheetButtonKind.danger : _SheetButtonKind.primary,

// ❌ 색을 호출부에서 직접 고르면 화면마다 다른 조합이 생긴다
color: destructive ? colors.textSecondary : colors.textPrimary,
```

`danger`는 **13sp 본문에도 쓰이므로** 배경(`#F7F2EF`) 대비 4.5:1을 넘겨야 한다.
`#BB3F38`은 4.7:1, 흰 글씨 위에서 5.4:1이다. 팔레트의 코랄(`#EB9B73`)과 같은 난색
계열이라 톤이 튀지 않는다. **더 밝은 빨강으로 바꿀 때 대비를 다시 재고 바꾼다.**

### 선택 상태 — 용도마다 색이 다르다 ⚠️

미선택은 모두 `#FFFFFF` + `#EFEFEF` 1px로 같지만, **선택색은 셋 다 다르다.**

| 용도 | 배경 | 테두리 (2px) | 토큰 | 출처 |
| --- | --- | --- | --- | --- |
| 목표 칩 | `#B5EAEC` | `#93DBCC` | `goalSelected*` | `204:1147` |
| 캐릭터 — 여우 | `#FFDAC7` | `#EB9B73` | `foxSelected*` | `204:1121` |
| 캐릭터 — 고양이 | `#CED8FF` | `#9CADF1` | `catSelected*` | `204:1134` |

> 한때 이 셋을 `selectedFill`/`selectedBorder` **한 쌍으로 묶어놨었다.** 그래서 목표 칩에
> 여우색이 들어갔다. → [이슈 #11](https://github.com/Twin-Fang/elum/issues/11)
>
> 캐릭터 색은 `AppColors.characterSelected(CardCharacter)` switch로 얻는다.
> 새 캐릭터를 추가하면 컴파일 에러가 나므로 색 누락이 조용히 지나가지 않는다.

**Figma 명세가 없는 강조 표면**은 `highlightFill`/`highlightBorder`를 쓴다
(보호자 화면의 마스킹 결과·배지 등). 선택 상태 토큰을 끌어 쓰지 않는다.

### 소셜 로그인 버튼 — Figma 명세 없음, 각 사 브랜드 고정값 ⚠️

로그인 화면은 Figma에 없다(신규). 버튼 색은 **디자이너가 정하는 값이 아니라 각 제공자가
지정한 브랜드 색**이다. 임의로 바꾸면 제공자 검수·스토어 심사에서 지적받는다.

| 토큰 | HEX | 출처 |
| --- | --- | --- |
| `loginKakaoBg` | `#FEE500` | 카카오 로그인 버튼 규격 |
| `loginKakaoLabel` | `#191600` | 〃 |
| `loginNaverBg` | `#03C75A` | 네이버 로그인 버튼 규격 |
| `loginNaverLabel` | `#FFFFFF` | 〃 |
| `loginGoogleBg` | `#FFFFFF` | Google 브랜딩 가이드라인 |
| `loginGoogleLabel` | `#1F1F1F` | 〃 |
| `loginGoogleBorder` | `#DADCE0` | 〃 (흰 배경이라 경계선 필요) |

> 애플 버튼은 토큰이 없다. `sign_in_with_apple` 패키지의 규격 위젯을 그대로 쓴다 —
> 색·문구·로고를 직접 그리면 애플 심사 가이드라인 위반이다.

### 약관 동의 선택 상태

| 용도 | 배경 | 테두리 (2px) | 토큰 |
| --- | --- | --- | --- |
| 동의 칩 | `#B5EAEC` | `#93DBCC` | `consentSelected*` |

> **목표 칩과 값이 같지만 토큰을 나눴다.** 위 [핵심 규칙](#같은-색이어도-쓰임이-다르면-토큰을-나눈다--이-문서의-핵심-규칙)을 따른 것이다.
> 디자이너가 목표 칩 색만 바꿔도 동의 화면은 그대로여야 한다.

### 보호자 홈 (`보호자_홈` 217:2655)

"새로운 일과 만들기" 카드 전용. 다른 화면에서 끌어 쓰지 않는다.

| 토큰 | HEX | 용도 |
| --- | --- | --- |
| `homeCardGradientStart` | `#F9F4FF` | 카드 그라데이션 시작 (134deg) |
| `homeCardGradientEnd` | `#E9EEFF` | 카드 그라데이션 끝 |
| `homeCardTitle` | `#9CADF1` | "새로운 일과 만들기" 제목 |
| `homeCardShadow` | `rgba(35,13,96,0.1)` | 카드 그림자 `0 4 10` |

> `homeCardTitle`은 `catSelectedBorder`와 값이 같지만 **의도적으로 분리**했다.
> 위 [같은 색이어도 쓰임이 다르면 나눈다](#같은-색이어도-쓰임이-다르면-토큰을-나눈다--이-문서의-핵심-규칙) 규칙의 실제 사례다.

**추천 일과 타일 색은 `AppColors`에 없다.** 전역 의미가 없고, 화면이 인덱스로 배정하는 값이기 때문이다.

### 보호자 카드확인 (`보호자_카드확인` `1173:5541` · 2026-09-29 덤프, #444)

도구 버튼 3개·보상 줄·순서 변경 모드·수정/추가 시트가 쓰는 토큰이다.

| 토큰 | 값 | 어디에 |
|---|---|---|
| `editChipBg` | `#EEE9E6` | 도구 버튼·보상 줄 배경 (110×60 r18 · 333×46 r8) |
| `editChipPressedBg` | `#D7D3D1` | 순서 변경 모드에서 눌린 `카드 순서 변경` |
| `editChipLabel` | `#66686F` | 도구 버튼 라벨. **옛 값은 검정이었다** — 옛 칩이 없어졌다 |
| `rewardLineLead` | `#66686F` | 보상 줄의 `완료 시` (뒤 보상 이름은 `textPrimary`) |
| `sheetScrim` | `#000000` 50% | 수정·추가 시트 뒤 막 |
| `dialogScrim` | `#000000` 50% | 공통 팝업·크레딧 대기·공지 팝업 뒤 막 |
| `sheetFieldLabelText` | `#66686F` | 시트의 `제목`·`설명` 라벨 |
| `topBarActionText` | `#66686F` | 상단 `임시저장` |

| 글자 토큰 | 값 | 어디에 |
|---|---|---|
| `editChipLabel` | Pretendard 14/w500 | 도구 버튼 라벨 (옛 칩은 w600) |
| `rewardLine` | Pretendard 14/w600 | 보상 줄 |
| `reorderTitle` | Pretendard 18/w600 | 순서 변경 모드 상단 제목 |
| `sheetHeading` | Pretendard 20/w700 | 시트 제목 |
| `sheetFieldLabel` | Pretendard 16/w400 | 시트 라벨 |
| `sheetFieldText` | Tmoney 16/w400 · 줄 1.2 | 시트 입력칸 글자 |
| `topBarAction` | Pretendard 16/w600 | 상단 `임시저장` |

머리 문구는 `promptBody`(16/w500)에 `promptMuted`(40%)를 쓴다. 시안 문구가 이미 능동형이다.

### 함께하는 사람 (`1027:4617` · `1532:6877` · `1532:7013`)

`people*` 토큰이 이 화면과 이름 변경 시트의 색을 맡는다. 줄 카드 `peopleRowBg`(#EEE9E6), `나` 배지 `peopleMeBadge*`(#D7D3D1/흰 글),
구분 칩 `peopleGuardianChip*`(#B5EAEC·#93DBCC·#388E7C)와 `peopleCaregiverChip*`(#FFDAC7·#F9C6AD·#AC6744),
글자 `peopleTextPrimary`(#000)·`peopleTextSecondary`(#66686F), 꺾쇠 `peopleChevron`(#CACACA),
시트 예시 글 `peopleEditPlaceholder`(검정 20%)·고르지 않은 칩 글 `peopleEditChipIdleText`(검정 30%).
글자는 `people*` 타이포 토큰(Pretendard, 자간 0 고정).

### 알림 · 알림 설정 (`1724:8346` · `1732:8563` · `1732:8433`, 2026-10-21 덤프)

알림 줄: 아이콘 상자 `notificationIconBackground`(#AEE4D9) · 그림 `notificationIconForeground`(#FFF) · 안 읽음 점 `notificationUnreadDot`(#55CFBA) ·
문장 `notificationRowText`(#000) · 시각·날짜 머리글·톱니 `notificationMutedText`(#66686F). 글자는 `notificationRowText`(14/w400) · `notificationRowTime`(12/w400).
줄 틀(#1514): 아이콘 > 제목(최대 2줄, 어절 단위 줄바꿈) · 오른쪽 위 시각·안 읽음 점(제목 첫 줄 높이) > 회색 설명 1줄(운영자 본문 · 보낸 의견 앞부분 · 리포트 기간, 없는 종류는 제목만). 시각은 오늘·어제 시각, 올해 `11월 16일`, 다른 해만 연도 포함.
의견 처리 시트: 그림 `featureIconFeedbackResolved`(256) · 보낸 의견 칸 바탕 `notificationFeedbackQuoteBg`(#FFFFFF, 크림 시트 위).
기기 알림 꺼짐 띠: 바탕 `notificationPermissionBannerBg`(#EEE9E6) · `켜기` 글자 `notificationBannerButton`(14/w600).
설정 묶음 카드 토글: 켜짐 `settingsToggleOn`(#55CFBA) · 꺼짐 `settingsToggleOff`(#D7D3D1).

### 캐릭터 / 일러스트 팔레트

`#FFFADB` `#FFDFBD` `#FFDAC7` `#F4A753` `#EB9B73` `#F3F2E1` `#CED8FF` `#C8DD94` `#B5EAEC` `#CDC8C3`

> 캐릭터 SVG 안에서만 쓰인다. UI 컴포넌트에 끌어 쓰지 않는다.


### 루미 캐릭터 (#1465)

루미 생김새·말투·표정 16종 기준은 [`docs/image-harness/characters/lumi.md`](../../docs/image-harness/characters/lumi.md) 하나에 둔다.
그림은 `client/assets/images/lumi/lumi_<이름>.webp` (앱) · iOS 위젯 `ElumHomeWidget/Assets.xcassets` · Android `res/drawable-nodpi/lumi_<이름>.webp` 로 같은 원본에서 만든다.
화면 코드에서 경로를 직접 쓰지 않고 `AppAssets.lumi*` 를 쓴다. 슬프거나 화난 루미는 없다.

## 타이포그래피 (AppTypography)

폰트 패밀리: **`TmoneyRoundWind`** (둥근 고딕 — 아동 친화적)

| 토큰 | size | weight | lineHeight | 용도 |
| --- | --- | --- | --- | --- |
| `title` | 28 | w800 | 1.2 | 화면 제목 (2줄) |
| `buttonLarge` | 22 | w800 | 1.0 | 하단 CTA 버튼 |
| `headline` | 26 | w800 | 1.0 | 중앙 정렬 강조 |
| `subtitle` | 20 | w800 | 1.0 | 중앙 정렬 보조 제목 |
| `input` | 20 | w400 | 1.0 | 입력 필드 텍스트 |
| `body` | 16 | w400 | 1.0 | 설명 문구·목표 칩 |

보호자 홈(`217:2655`)에서 추가된 토큰:

| 토큰 | size | weight | lineHeight | 용도 |
| --- | --- | --- | --- | --- |
| `greeting` | 24 | w800 | 1.2 | "안녕하세요,\n○○ 보호자님" (2줄) |
| `cardTitle` | 17 | w800 | 1.0 | "새로운 일과 만들기" |
| `cardBody` | 15 | w400 | 1.0 | 목록 항목 제목·빈 상태 문구 |
| `sectionTitle` | 14 | w800 | 1.0 | "추천 일과"·"최근 일과" |
| `tileLabel` | 13 | w400 | 1.2 | 추천 타일 라벨 (2줄) |
| `caption` | 12 | w400 | 1.2 | 카드 부제·"카드 N장" |
| `bodySmall` | 14 | w400 | 1.0 | DLP 배지·일과 입력 요약 |

> `sectionTitle`(14/w800)과 `bodySmall`(14/w400)은 **크기가 같지만 굵기가 다르다.**
> 색과 마찬가지로, 쓰임이 다르면 토큰을 나눈다.

> `lineHeight: 1em`이 많은 건 Figma에서 텍스트 박스를 수동으로 맞췄기 때문이다.
> Flutter에선 `height: 1.0`으로 두되, 한글 디센더가 잘리면 `1.15`까지 올려도 된다.

### `copyWith(fontSize:)`로 크기를 덮어쓰지 않는다 ⚠️

Figma에 새 크기가 나오면 **토큰을 추가한다.** 화면에서 덮어쓰면 안 된다.

```dart
// ❌ Figma가 17→18로 바뀔 때 grep으로 찾을 수 없다
style: context.typo.subtitle.copyWith(fontSize: 17, color: ...)

// ✅ 크기의 출처가 한 곳뿐이다
style: context.typo.cardTitle.copyWith(color: ...)
```

`copyWith`로 **색만** 지정하는 것은 정상이다. 같은 크기가 화면마다 다른 색을 쓰기 때문이다.

**예외 — 시스템 이모지.** 추천 타일의 이모지(24px)는 앱 폰트가 아니라 OS 이모지 폰트로
렌더링되므로 `AppTypography`를 태우지 않는다. 위젯 내부 private 상수로 둔다.

### 미확보 폰트

**`Cloudsofa_namgim`** (64px, w400) — 시작 화면 로고에만 쓰임. **폰트 파일 없음.**

→ 로고는 폰트 렌더링 대신 **SVG/PNG 에셋**으로 처리한다. `AppTypography`에 추가하지 않는다.

## 간격 (AppSpacing)

Figma 좌표에서 역산한 값.

| 토큰 | 값 | 근거 |
| --- | --- | --- |
| `screenH` | 16 | 판 바깥선 (화면 좌우). 큰 제목은 `titleInsetH` 24, 판 안 글과 구역 제목은 `textLineH` 36 |
| `xs` | 8 | |
| `sm` | 12 | 입력 필드 ↔ 아래 요소 |
| `md` | 16 | 버튼 좌우 여백 (x=16) |
| `lg` | 24 | 섹션 간격 |
| `xl` | 32 | 제목 블록 ↔ 콘텐츠 |
| `cardInset` | 20 | 카드 안 글선. 구역 제목·머리·꼬리도 같은 선 |
| `sectionGap` | 32 | 제목 붙은 구역의 앞뒤 |
| `sectionLabelGap` | 12 | 구역 제목 > 카드 (`ElumSectionLabel`) |
| `cardGap` | 12 | 제목 없는 카드 사이 (목록 줄 사이는 `xs` 8) |

선택 표시 (약관 동의 화면에서 추가):

| 토큰 | 값 | 근거 |
| --- | --- | --- |
| `checkSize` | 24 | 체크박스 한 변. 뒤로가기 아이콘(24×24 @x=24,y=75)과 같은 크기 |
| `checkRadius` | 8 | 체크박스 모서리. 값이 `xs`와 같아도 쓰임이 달라 따로 둔다 |
| `iconSm` | 20 | 목록 우측 화살표처럼 글에 곁들이는 아이콘 |

`cardInset` · `sectionGap` · `sectionLabelGap` · `cardGap` 4개는 2026-12-08 소유자 결정: 피클 UI 기준 (#1644).

### 온보딩 공통 수직 리듬 (393×852 기준)

```
y=131   제목 (28/w800, 2줄, height 68)
y=211   설명 문구 (16/w400)      ← 제목 하단 +12
y=279   콘텐츠 시작 (입력 필드 등)  ← 설명 하단 +52
y=675   하단 CTA 버튼 (360×66)
```

## 레이아웃 (AppLayout · 태블릿)

화면 크기는 **기기 종류가 아니라 앱 창 폭**으로 가른다. 아이패드 분할 보기·안드로이드 분할 화면에서도 맞다.
숫자는 `core/layout/app_layout.dart` 의 `AppLayout`(`context.layout`) 한 곳에만 둔다. 화면에서 `600`·`840` 을 직접 비교하지 않는다 (`test/tablet_layout_rule_test.dart` 가 막는다).

| 등급 | 창 폭 | 쓰임 |
|---|---|---|
| compact | < 600 | 폰. 배율은 지금과 같다 |
| medium | 600 ~ 839 | 작은 태블릿, 세로 태블릿 |
| expanded | ≥ 840 | 큰 태블릿, 가로 |

- **배율은 창 하나에 하나.** medium·expanded 는 `s = clamp(min(창폭/393, 창높이/852), 0.8, 1.3)` 로 `.w` 와 `.h` 가 같이 커진다 (`AdaptiveScreenScale`). 폭만 커져 찌그러지지 않는다. 폰은 건드리지 않는다.
- **레이아웃 종류**(`ScreenLayoutKind`)는 라우트에서 정한다. 선언이 없으면 `phoneColumn` (폰 비율 열을 가운데). 폼·설정은 `contentColumn`, 화면이 직접 구성하면 `adaptive`.
- 시트·토스트는 폭 상한 `sheetMaxWidth`(560 x s) 로 가운데. 확인 팝업 카드는 폭이 이미 고정이다.
- 등급을 알려면 `context.sizeClass`, 방향은 `context.isLandscape`, 더 자세히는 `context.layoutMetrics`.
- 네이티브 설정(2026-10-19 적용): iOS `TARGETED_DEVICE_FAMILY = "1,2"`와 `UISupportedInterfaceOrientations~ipad` 4방향(분할 보기 지원, `UIRequiresFullScreen` 없음), Android `screenOrientation="unspecified"`. 폰은 앱 시작 때 `OrientationPolicy`가 세로로 묶는다. 설계: `docs/superpowers/specs/2026-10-19-tablet-support-design.md`.

## 컴포넌트

### 하단 CTA 버튼 (`일반 버튼`)

```
크기      360 × 66   (x=16, y=675)
radius    알약 (buttonRadius)
텍스트    22 / w800 / 중앙정렬
disabled  bg #818393 · text rgba(255,255,255,0.5)
```

> 화면 폭 393에서 좌우 16씩 → **`EdgeInsets.symmetric(horizontal: 16)`** + `SizedBox(height: 66)`.
> 세이프에어리어 위에 띄우는 형태이므로 `bottom` 고정이 아니라 `SafeArea` 안에서 배치한다.

### 입력 필드

```
크기      344 × 68   (x=24, y=279)
radius    20px
배경      #FFFFFF
테두리    1px #EFEFEF
텍스트    20 / w400 / #242634
placeholder  #DADADA "이름을 입력해주세요" (중앙 정렬, x=90)
```

### 목표 선택 칩

`온보딩_목표`(`204:1002`)의 4개 항목.

```
칩        344×68 r20 · x=24 · y=279/365/451/537 (간격 18)
아이콘     40×40 · x=38 (칩 내부 좌측 14)
텍스트     16/w400 #000000 · x=90 (아이콘 우측 12)
```

1. 해야 할 일을 순서대로 이해해요
2. 필요한 준비물을 스스로 챙겨요
3. 새로운 상황을 미리 준비해요
4. 혼자 끝까지 해내는 경험을 만들어요

> 텍스트가 `#000000`이다. `textPrimary`(`#242634`)가 아니라 별도 토큰 `chipLabel`을 쓴다.

**아이콘은 4개가 전부 같다** — 노란 반투명 원 + `fi-br-child-head`.
`AppAssets.goalIcon` 상수 하나이며, 목표별 분기가 없다.
차별화가 필요하면 Figma를 먼저 바꾼다.

> 이 4개는 루트 docs의 `supportGoals`와 1:1 대응된다.
> **진단명을 묻지 않고 개인화하는** 서비스의 핵심 장치이므로 문구를 임의로 바꾸지 않는다.

### 소셜 로그인 버튼 — Figma 명세 없음

로그인 화면은 Figma에 없다. **하단 CTA 버튼(`일반 버튼`) 규격을 그대로 쓴다.**

```
크기      360 × 66   (buttonH · buttonRadius 알약)
텍스트    22 / w800 / 중앙정렬   (typo.button)
간격      버튼 사이 18   ← 목표 칩 리듬(칩 y좌표 차 86 − 높이 68)
```

카카오·네이버는 `ElumButton(backgroundColor:, labelColor:)`를 그대로 쓴다.
구글만 흰 배경이라 1px 테두리가 필요해 따로 그리되 **같은 크기·모서리 토큰**을 쓴다.

진행 중 표시는 별도 인디케이터를 두지 않고 **라벨을 `'연결 중...'`으로 바꾼다** —
`온보딩_이름` 화면이 `'확인 중...'`으로 처리하던 방식과 같다.

### 약관 동의 칩 — Figma 명세 없음

동의 화면도 Figma에 없다. **목표 선택 칩(`204:1002`) 규격을 그대로 쓴다.**
같은 "여러 개 고르기"인데 생김새가 다르면 같은 흐름 안에서 화면이 갈라져 보인다.

```
칩        344×68 r20 · 간격 18        ← 목표 칩과 동일
좌측 표시  40×40 (칩 내부 좌측 14)      ← 목표 칩 아이콘 자리에 체크
텍스트    16/w400 #000000 (chipLabel)  ← 목표 칩과 동일
우측      chevron 20 (iconSm)          ← 전문 열기
```

목표 칩과 다른 점은 **탭 영역이 둘**이라는 것이다. 좌측은 동의 토글, 우측은 전문 열기다.
한 덩어리로 두면 내용을 보려다 동의가 눌리거나 그 반대가 된다. 그래서 `SelectableGroup`을
쓰지 않고 선택 상태를 화면이 직접 관리한다.

> 항목이 5개라 `y=279`부터 칩을 쌓으면 CTA(`y=675`)와 겹친다. 스크롤을 허용한다.
> 항목을 줄이는 선택지는 없다 — 개인정보보호법상 필수와 선택을 나누어 받아야 한다.

### AppShake — 잘못된 입력 알림 (Figma 명세 없음)

시안에 오류 연출이 없다. 이 서비스는 **경고색·경고 아이콘을 쓰지 않으므로**
(보호자와 아이가 함께 보는 화면에서 실패가 질책처럼 읽히면 안 된다) 움직임으로만 알린다.

| 항목 | 값 | 근거 |
|---|---|---|
| 지속 | `AppMotion.shake` 440ms | 2.5주기가 들어가 한 왕복 약 175ms. 더 짧으면 신경질적, 더 길면 늘어진다 |
| 진폭 | `AppMotion.shakeAmplitude` 10 | 지수 감쇠를 거쳐 실제 첫 스윙은 7px대 — 점 지름(20)의 3분의 1 남짓 |
| 감쇠 | λ = 3.5 | 스윙이 매번 정확히 절반으로 줄어든다 (7.2 → 3.6 → 1.8 → 0.9px) |
| 주기 | 2.5 | 0.5의 배수여야 시작과 끝이 모두 0이다. 어긋나면 어긋난 자리에 굳는다 |

등폭으로 같은 횟수를 흔드는 흔한 에러 shake는 기계가 튕기는 것처럼 보인다.
손으로 건드린 물체가 멎는 감쇠를 그대로 쓴다 — `A·e^(−λt)·sin(2π·c·t)`.

동작 줄이기가 켜져 있으면 흔들지 않고 햅틱만 남긴다. 적용처: PIN 재입력 불일치.

### 작은 카드 · 하이라이트 띠 — 시안 전 (#1407, 개편 단계 0)

홈 안내·가이드 팁·빈 상태처럼 작은 자리를 한 모양으로 맞추는 부품. 화면 적용은 개편 단계 1~5에서 한다.
개발자 도구 > `디자인 기반 미리 보기`에서 실제 토큰으로 본다.

| 부품 | 모양 | 토큰 |
| --- | --- | --- |
| `ElumInfoCard` | 3D 그림(왼쪽 56 · 위 96) + 굵은 제목 + 회색 한 줄 + (선택) 민트 행동 알약 · 닫기 x. 흰 판 · 1px 테두리 · 모서리 20 · 그림자 없음(홈 안내 카드와 같은 한 겹 판) · 눌림(카드 0.985) | `surface` · `border` · `infoHighlightMint*` |
| `ElumCloseButton` | 닫기 x 공통: 보이는 x 12 · 누르는 자리 44 · 눌림 햅틱. 홈 안내 카드 둘 · 이야기 공유 링크 줄이 씀 (`icon_close.svg` 는 40 칸에 x 가 20 이라 칸 24 = x 12) | `closeIcon` (#74757D) |
| `ElumHighlight` | 연한 민트/피치 띠 + 3D 아이콘 32 + 한 줄. 모서리 16 | `infoHighlightMintFill` · `infoHighlightPeachFill` |
| `ElumEmptyState` | 빈 상태 · 실패 · 오프라인 공통 (#1408). 3D 그림(화면 160 · 칸 안 96, 톡 튐) + 제목 + (한 줄) + (행동 1개: 화면은 채운 버튼, 칸 안은 보조 버튼) + (에러 코드). `ElumErrorView` 전체 화면도 이것을 씀 | `textPrimary` · `textSecondary` · `promptMuted` |

그림은 `AppAssets.featureIcon*`(256) · `emptyState*` · `celebration*`(512) 3D 세트를 쓴다 (이미지 하네스, 루미 규칙).

## Figma에 없는 화면을 만들 때 ⚠️

로그인·약관 동의처럼 **디자인 원본이 없는 화면**이 생기면 아래를 따른다.

1. **가장 가까운 기존 화면의 규격을 그대로 가져온다.** 여백·크기·모서리·간격을 새로 정하지 않는다
2. 색·타이포·간격은 **반드시 토큰을 경유한다.** 값이 기존과 같아도 쓰임이 다르면 토큰을 나눈다
3. 외부 규격(제공자 브랜드 색 등)이 섞이면 **그 출처를 토큰 주석과 이 문서에 남긴다**
4. 이 문서의 컴포넌트 절에 **"Figma 명세 없음"**으로 표시하고 무엇을 준용했는지 적는다
5. 디자이너가 돌아오면 이 절이 리뷰 대상이 된다

## 구현 매핑

```
lib/core/theme/
├── app_colors.dart       # 위 색상 토큰
├── app_typography.dart    # 위 타이포 토큰 (TmoneyRoundWind)
├── app_spacing.dart       # 위 간격 토큰
└── app_theme.dart         # ThemeData 조립
```

## 미확정 사항

- 목표 칩 아이콘 SVG 에셋 (Figma `Group 5~8`) — 미추출
- 캐릭터 일러스트 SVG 에셋 (고양이 `187:853`, 여우 `217:1649`) — 미추출
- `Cloudsofa_namgim` 폰트 파일 확보 여부 (미확보 시 로고 이미지 에셋 유지)
- 다크모드 — Figma는 Light만 정의됨. 이번 범위에서 **제외**.
