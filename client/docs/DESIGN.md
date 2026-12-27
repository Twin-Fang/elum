# 이룸 디자인 값 (가장 먼저 읽는 문서)

공용 앱 디자인 기준(`app-design-system.md`) 위에 **이룸만의 값과 다르게 가는 것**을 적는다.
값의 원본은 코드(`client/lib/core/theme/`)다. 시안 근거는 [design-language.md](./design-language.md), 흐름 기준은 [ux-standard.md](./ux-standard.md).

한 줄: 아이보리 종이 위의 큰 판에, 보호자에게는 한 줄만, 이룸이에게는 그림 먼저.

## 색 · 글꼴 · 캐릭터

| 자리 | 값 |
|---|---|
| 바탕 / 판 / 웜그레이 면 | `#F7F2EF` / `#FFFFFF` / `#EEE9E6` |
| 주 버튼 | 남색 `#242634` + 흰 글 |
| 강조 (다 했다 · 켜짐 · 선택) | 민트 `#55CFBA` |
| 민트 버튼 위 글자 | 남색 `#242634` (흰 글은 대비 1.9 라 쓰지 않음) |
| 읽는 보조 글 | `#66686F` (`AppColors.readableMutedText`). 40% 남색은 입력 안내 글에만 |
| 상단 원형 버튼 테두리 | `circleButtonBorder` 1px |
| 하단 바 안 고른 칸 | `navItemUnselected` (고른 칸은 남색 + 굵은 글자) |
| 글꼴 | 말 거는 큰 글 · 이룸이 화면 TmoneyRoundWind, 보호자 도구 Pretendard |
| 캐릭터 | 루미, 루루, 포포 |
| 모드 | 라이트만 |

## 간격과 좌우 선 (`AppSpacing`)

| 자리 | 토큰 | 값 |
|---|---|---|
| 판 바깥선 (화면 좌우 · 큰 화면 제목 · 로고 · 인사말) | `screenH` | 16 |
| 판 안 여백 | `cardInset` | 20 |
| 글선: 판 안 글 · 구역 제목 · 꼬리말 | `textLineH` | 36 |
| 판 사이 | `cardGap` | 12 |
| 구역 사이 | `sectionGap` | 32 |
| 구역 제목 > 판 | `sectionLabelGap` | 12 |

## 모서리

| 대상 | 값 |
|---|---|
| 판 · 팝업 · 입력칸 | 24 (`cardRadius`) |
| 판 안의 판 | 20 (`innerRadius`) |
| 시트 위 모서리 | 32 (`sheetRadius`) |
| 글자 버튼 · 칩 · 검색창 | 알약 (`pillRadius`) |
| 썸네일 · 진행 막대 | 4 ~ 16 (크기에 맞춤) |

## 버튼

| 단 | 높이 | 부품 | 쓰임 |
|---|---|---|---|
| 주 | 66 | `ElumButton` | 화면 아래 행동 하나 |
| 보조 · 팝업 · 카드 안 | 52 | `ElumSecondaryButton`, `ElumButton(size: small)`, `ElumDialogButton`, `MintGradientButton` | 주 버튼 아래, 팝업 |
| 줄 안 | 44 | `ElumInlineButton`, `ElumSecondaryButton(isCompact: true)` | 목록 줄 오른쪽, 흐르는 글 사이 |
| 칩 | 36 | `ElumChoiceChip`, `ElumRowCardChip` | 필터 · 분류 (누름 영역은 48) |
| 상단 아이콘 | 원 48 | `ElumCircleIconButton`, `ElumBackButton` | 뒤로 · 설정 · 닫기 · 알림 · 더보기 |

예외: AI 일과 만들기 버튼(브랜드 알약 68), 카드 검토 도구 칸(아이콘 + 글자 타일). 이룸이 화면의 누름 영역은 최소 64.

## 상단 바

- 하위 화면 · 온보딩: `ElumScaffold`. 원형 뒤로가기 x=16, 중심 y=87, 제목 가운데, 오른쪽 버튼은 `trailing`.
- 상단 바 아래 첫 내용은 24 (`ElumScaffold.topBarToContent`). 큰 질문 제목은 `subPageTitleY`.
- 하단 바 첫 화면(일과 관리 · 이야기 · 내 정보): 왼쪽 큰 제목(x=16), 오른쪽 원형 버튼 또는 캐릭터 배지.

## 누름과 등장

| 대상 | 값 (`AppMotion`) |
|---|---|
| 버튼 / 카드 · 줄 / 아이콘 | 0.96 / 0.98 / 0.88 |
| 복귀 | spring 질량 1 · 강성 400 · 감쇠 18 (감쇠비 0.45) |
| 동작 줄이기 | 크기 대신 옅어짐 0.7 |
| 시트 | 350ms, 아래 버튼은 뒤따라 떠오름 |
| 팝업 | 0.94 > 1 로 커지며 올라옴 |

누를 수 있는 것은 전부 `AppPressable`(또는 그 위의 공통 부품)을 거친다.

## 말

- 제목이나 버튼이 이미 말한 설명 줄은 두지 않는다. 지워도 같은 행동을 하면 지운다.
- 지우지 않는 것: 약관 · 동의 · 결제와 탈퇴 고지 · 개인정보를 적지 말라는 안내 · 낭독 라벨 · 이룸이 행동 안내.
- 용어와 말투의 원본은 저장소 루트 `CLAUDE.md` 「용어 규칙」.

## 아직 안 정한 것

| 항목 | 지금 | 공용 기준 |
|---|---|---|
| 설정 줄 아이콘 | 모든 줄에 3D | 줄은 단색 선 |
