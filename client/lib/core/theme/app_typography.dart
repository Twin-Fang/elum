import 'package:flutter/material.dart';

/// 앱 전역 타이포그래피 토큰.
///
/// 폰트는 Figma 기준 `TmoneyRoundWind` (둥근 고딕 — 아동 친화적).
/// `Cloudsofa_namgim`(로고 64px)은 파일 미확보라 여기 없다 — 로고는 이미지 에셋으로 처리한다.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.title,
    required this.button,
    required this.headline,
    required this.subtitle,
    required this.input,
    required this.body,
    required this.greeting,
    required this.cardTitle,
    required this.cardBody,
    required this.sectionTitle,
    required this.tileLabel,
    required this.caption,
    required this.promptTitle,
    required this.promptBody,
    required this.chipLabel,
    required this.stageLabel,
    required this.cardHeadline,
    required this.cardDescription,
    required this.reviewTitle,
    required this.pinTitle,
    required this.docSection,
    required this.docBody,
    required this.linkCode,
    required this.weeklyReportHeroNumber,
    required this.imageStyleOptionTitle,
    required this.imageStyleOptionBody,
    required this.imageStyleCreditBar,
    required this.linkTimer,
    required this.linkRetryChip,
    required this.dialogTitle,
    required this.dialogSentence,
    required this.dialogAction,
    required this.linkLater,
    required this.helpLink,
    required this.loginProvider,
    required this.consentAllAgree,
    required this.consentBadge,
    required this.consentLabel,
    required this.bodySmall,
    required this.childTileTitle,
    required this.ringPercent,
    required this.routineTileTitle,
    required this.routineTileMeta,
    required this.routineTileReward,
    required this.routineSectionLabel,
    required this.routineCreateLabel,
    required this.libraryTitle,
    required this.libraryTileLabel,
    required this.talkSectionTitle,
    required this.talkPopularTitle,
    required this.talkPostTitle,
    required this.talkPostNote,
    required this.talkMeta,
    required this.talkStatLabel,
    required this.talkCategoryLabel,
    required this.floatingPillLabel,
    required this.talkDetailTitle,
    required this.talkDetailNote,
    required this.talkImportLabel,
    required this.talkDetailStatLabel,
    required this.talkCommentsHeader,
    required this.talkFormLabel,
    required this.talkGuide,
    required this.talkChoiceLabel,
    required this.talkCommentBody,
    required this.talkCommentField,
    required this.talkEmptyTitle,
    required this.talkEmptyBody,
    required this.talkRuleText,
    required this.talkShareStepTitle,
    required this.talkShareTitleInput,
    required this.talkShareGuide,
    required this.talkShareSectionLabel,
    required this.talkCategoryPickerLabel,
    required this.talkNoteInput,
    required this.talkNoteCounter,
    required this.talkBlurChoiceLabel,
    required this.routineEmptyTitle,
    required this.coachMessage,
    required this.routineEmptyPast,
    required this.starsCount,
    required this.stepBadgeNumber,
    required this.sheetTitle,
    required this.sheetDescription,
    required this.settingsGroupLabel,
    required this.segmentedTabSelected,
    required this.segmentedTabUnselected,
    required this.sheetStepTitle,
    required this.sheetStepBody,
    required this.sheetActionLabel,
    required this.floatingActionLabel,
    required this.editChipLabel,
    required this.bottomNavLabel,
    required this.topBarAction,
    required this.sheetFieldText,
    required this.sheetFieldLabel,
    required this.sheetHeading,
    required this.reorderTitle,
    required this.rewardLine,
    required this.childDetailTitle,
    required this.childGreeting,
    required this.rewardChipLabel,
    required this.promptPlaceholder,
    required this.promptCaption,
    required this.lastLoginBadge,
    required this.appVersionTag,
    required this.libraryNewChipLabel,
    required this.settingsTileLabel,
    required this.creditTitle,
    required this.creditNumber,
    required this.creditBody,
    required this.creditCaption,
    required this.creditUnit,
    required this.creditReset,
    required this.creditHistoryDate,
    required this.creditHistoryRowTitle,
    required this.creditHistoryRowDetail,
    required this.creditHistoryRowReason,
    required this.notificationRowText,
    required this.notificationRowTime,
    required this.notificationBannerButton,
    required this.peopleHeading,
    required this.peopleCaption,
    required this.peopleSectionLabel,
    required this.peopleRowName,
    required this.peopleChipLabel,
    required this.myInfoNickname,
    required this.myInfoElumiName,
    required this.myInfoMeta,
    required this.peopleRenameLabel,
    required this.peopleEditDescription,
    required this.peopleEditChipLabel,
    required this.navTitle,
    required this.contactSheetTitle,
    required this.contactSheetEmail,
    required this.actionCardTitle,
    required this.defaultCardTitle,
    required this.noticeTitle,
    required this.noticeBody,
    required this.noticeHideLabel,
    required this.printPageTitle,
    required this.printCardTitle,
    required this.printCardTitleLarge,
    required this.printCardDescription,
    required this.printCardNumber,
    required this.printFooter,
    required this.proPlanBadgeLabel,
    required this.proPlanHeadline,
    required this.proPlanSubline,
    required this.proPlanCompareTitle,
    required this.proPlanCompareTag,
    required this.proPlanBenefitTitle,
    required this.proPlanBenefitDetail,
    required this.proPlanOptionName,
    required this.proPlanOptionCaption,
    required this.proPlanOptionPrice,
    required this.proPlanRibbon,
    required this.proPlanCtaLabel,
    required this.proPlanFinePrint,
    required this.proPlanTeaserTitle,
    required this.proPlanTeaserBody,
  });

  static const fontFamily = 'TmoneyRoundWind';

  /// 일과 만들기 흐름 전용 폰트.
  /// Figma가 이 화면군만 Pretendard로 그렸다 — 섞어 쓰는 게 아니라 화면군이 다르다.
  static const promptFontFamily = 'Pretendard';

  /// 언어별 대체 글꼴 — 주 글꼴에 없는 글자가 이 순서로 떨어진다.
  ///
  /// 실측(fontTools 로 cmap 조회): `TmoneyRoundWind` 에는 스페인어 악센트 문자(á é í ó ú ñ ü)가
  /// 없고, `Pretendard` 에는 있다. 둘 다 한자가 없다(가나는 있다).
  /// - `ko`: 비운다. 기존 화면이 한 픽셀도 달라지면 안 된다.
  /// - `en`·`es`: Pretendard.
  /// - `ja`·`zh`: Pretendard(가나) 다음에 시스템 글꼴. 한자 자형이 일본어/중국어로 갈려서
  ///   언어마다 이름이 다르다. 이름이 기기에 없으면 Flutter 가 건너뛰고 엔진 기본 대체로 간다.
  static List<String> fontFamilyFallbackFor(Locale locale) =>
      switch (locale.languageCode) {
        'ko' => const [],
        'ja' => const ['Pretendard', 'Hiragino Sans', 'Noto Sans CJK JP'],
        'zh' => const ['Pretendard', 'PingFang SC', 'Noto Sans CJK SC'],
        _ => const ['Pretendard'],
      };

  /// 화면 제목 (2줄)
  final TextStyle title;

  /// 하단 CTA 버튼
  final TextStyle button;

  final TextStyle headline;
  final TextStyle subtitle;

  /// 입력 필드 텍스트
  final TextStyle input;

  /// 설명 문구·선택 항목 텍스트
  final TextStyle body;

  // --- 보호자 홈 (Figma `보호자_홈` 217:2655) ---
  // title(28)/headline(26)과 크기가 겹치지 않아 별도 토큰으로 둔다.
  // 화면에서 copyWith(fontSize:)로 덮어쓰면 Figma가 바뀔 때 추적이 불가능하다.

  /// 인사말 "안녕하세요,\n○○ 보호자님" (24/w800, 2줄)
  final TextStyle greeting;

  /// 카드 제목 "새로운 일과 만들기" (17/w800)
  final TextStyle cardTitle;

  /// 카드 본문 — 목록 항목 제목·빈 상태 문구 (15/w400)
  final TextStyle cardBody;

  /// 섹션 제목 "추천 일과"·"최근 일과" (14/w800)
  final TextStyle sectionTitle;

  /// 추천 타일 라벨 (13/w400, 2줄)
  final TextStyle tileLabel;

  /// 보조 설명 — 카드 부제·"카드 N장" (12/w400)
  final TextStyle caption;

  // --- 일과 만들기 흐름 (Figma 238:1643 등) ---
  // 이 화면군만 Pretendard다. 디자이너가 화면군을 나눴다.

  /// 화면 제목 "오늘은 어떤 준비가 필요한가요?" (30/w600, 중앙정렬)
  final TextStyle promptTitle;

  /// 설명·입력 텍스트 (16)
  final TextStyle promptBody;

  /// 추천 문구 칩 (14/w500)
  final TextStyle chipLabel;

  /// 로딩 화면 단계 문구 (18/w500)
  final TextStyle stageLabel;

  // --- 행동 카드 (Figma 262:5124 / 309:3548) ---
  // 아동이 읽는 문구라 크다. TmoneyRoundWind를 쓴다.

  /// 카드 제목·번호 (30/w800)
  final TextStyle cardHeadline;

  /// 카드 설명 (20/w400, 2줄)
  final TextStyle cardDescription;

  /// 카드확인 화면 제목 "카드 N개가 생성되었어요" (24/w600 Pretendard)
  final TextStyle reviewTitle;

  /// PIN 화면 제목 (28/w800). title(28)과 크기는 같지만 줄간격이 다르다.
  final TextStyle pinTitle;

  /// 약관 전문의 섹션 제목 `0. 누가 입력하고…` (16/w700 Pretendard).
  ///
  /// 긴 글이라 제목용 둥근 폰트(Tmoney)를 쓰지 않는다 — 글자가 뭉쳐 읽기 어렵다.
  final TextStyle docSection;

  /// 약관 전문 본문 (14/w400 Pretendard). 화면 본문(`body`, 16 Tmoney)보다 작다.
  final TextStyle docBody;

  /// 연결 암호 여섯 글자 (40/w800). 이 화면에서 가장 큰 글자다.
  final TextStyle linkCode;

  /// 주간 리포트 첫 카드의 끝낸 일과 수 (40/w800 티머니)
  final TextStyle weeklyReportHeroNumber;

  /// 그림 방식 선택 카드의 제목 (18/w800 Tmoney, Figma `1274:9973`).
  final TextStyle imageStyleOptionTitle;

  /// 그림 방식 선택 카드의 설명 (14/w400 Tmoney, Figma `1274:9982`).
  final TextStyle imageStyleOptionBody;

  /// 그림 방식 목록 위 크레딧 띠 `크레딧` · `일과 1개` (14/w600). 시안에 없는 임시 모양이다.
  final TextStyle imageStyleCreditBar;

  /// 연결 암호 남은 시간 `09:59` (16/w500 Pretendard).
  final TextStyle linkTimer;

  /// `코드 다시 만들기` 칩 (14/w600 Pretendard).
  ///
  /// 추천 문구 칩(`chipLabel`, 14/w500)과 **굵기가 다르다.** 합치면 한쪽만
  /// 못 바꾼다.
  final TextStyle linkRetryChip;

  /// 팝업 제목 (18/w500 Pretendard).
  final TextStyle dialogTitle;

  /// 두 줄로 말하는 팝업 문장 (18/w500 · 줄 21.6). 시안 `팝업` 변형 `로그인실패`
  /// (1045:5079). [dialogTitle] 과 크기·굵기가 같지만 두 줄이라 줄 간격이 120% 다.
  final TextStyle dialogSentence;

  /// 팝업 버튼 문구 (18/w600 Pretendard).
  final TextStyle dialogAction;

  /// `나중에 할게요` (16/w600 Pretendard).
  final TextStyle linkLater;

  /// 도움말 줄 — `보상이 왜 필요한가요?` (14/w400 Pretendard · 시안 `1082:4768`).
  final TextStyle helpLink;

  /// 소셜 로그인 버튼 문구 (18/w700 Pretendard).
  ///
  /// 앱 CTA(`button`, 22/w800 Tmoney)와 다르다 — 제공자 버튼은 카카오·네이버·Apple
  /// 브랜드 가이드의 리듬을 따르므로 시안 그대로 둔다.
  final TextStyle loginProvider;

  /// 약관 화면 전체 동의 버튼 문구 "서비스 이용약관 전체 동의" (20/w600 Pretendard).
  ///
  /// 이 화면군만 Pretendard다 — 제목·CTA는 Tmoney RoundWind 그대로다.
  final TextStyle consentAllAgree;

  /// 약관 항목 앞 `필수`/`선택` 배지 (16/w600 Pretendard).
  final TextStyle consentBadge;

  /// 약관 항목 제목 (16/w400 Pretendard).
  final TextStyle consentLabel;

  /// 본문보다 한 단계 작은 설명 (14/w400).
  /// DLP 배지·일과 입력 요약처럼 좁은 폭에 들어가는 문구.
  /// [sectionTitle]과 크기는 같지만 굵기가 달라 별개 토큰이다.
  final TextStyle bodySmall;

  // --- 홈 일과 목록 (Figma 356:4688 / 356:5079 / 364:8219) ---

  /// 아이 홈 일과 타일 제목 (18/w400).
  final TextStyle childTileTitle;

  /// 진행률 링 중앙 퍼센트 "50%" (12/w800).
  /// caption(12/w400)과 크기는 같지만 굵기가 다르다.
  final TextStyle ringPercent;

  /// 일과 카드 제목 (Pretendard 600/16).
  /// cardTitle(Tmoney 800/17)과 다르다 — 목록에서 여러 줄이 겹치므로
  /// 둥근 폰트보다 좁고 또렷한 쪽이 읽힌다.
  final TextStyle routineTileTitle;

  /// 일과 카드의 `완료 시` 라벨과 날짜 (Pretendard 400/13).
  final TextStyle routineTileMeta;

  /// 일과 카드의 보상 문구 (Pretendard 500/13). 라벨과 같은 줄에 서므로
  /// 크기는 같고 굵기로만 값임을 드러낸다.
  final TextStyle routineTileReward;

  /// `오늘 일과` · `지난 일과` 섹션 제목 (Pretendard 600/14).
  /// sectionTitle(Tmoney 800/14)을 쓰지 않는다 — 개편 시안에서 섹션 제목이
  /// 본문 폰트로 바뀌고 색도 옅어졌다.
  final TextStyle routineSectionLabel;

  /// `새로운 일과 만들기` 버튼 문구 (Pretendard 500/17).
  final TextStyle routineCreateLabel;

  /// 일과관리 화면 제목 (Tmoney 800/22, 시안 1664:6876)
  final TextStyle libraryTitle;

  /// 일과관리 칸 이름 (Pretendard 400/12, 줄 높이 12 — 두 줄 24, 시안 1664:6876)
  final TextStyle libraryTileLabel;

  /// 섹션 제목 `이번 주에 많이 가져간 일과예요` (Pretendard 600/16, 시안 1783:6663)
  final TextStyle talkSectionTitle;

  /// 인기 카드 제목, 두 줄 (Pretendard 500/14 · 줄 높이 1.2, 시안 1783:6671)
  final TextStyle talkPopularTitle;

  /// 최신 글 카드 제목 (Pretendard 500/16, 시안 1783:6728)
  final TextStyle talkPostTitle;

  /// 최신 글 카드 한마디 (Pretendard 400/13, 시안 1783:6729)
  final TextStyle talkPostNote;

  /// 시간·숫자·작성자 (Pretendard 400/12, 시안 1783:6725)
  final TextStyle talkMeta;

  /// 피드 카드 숫자 줄 `도움돼요 2 · 댓글 1 · 2명 가져감` (Pretendard 500/13). 시안 12 숫자만으로는 뜻을 몰라 글자를 붙이고 키움 (#1301)
  final TextStyle talkStatLabel;

  /// 최신 글 카드 분류 칩 (Pretendard 500/12, 시안 1783:6727)
  final TextStyle talkCategoryLabel;

  /// 떠 있는 알약 버튼 `+ 새로 만들기` · `+ 올리기` (Pretendard 500/16, 시안 1783:6846)
  final TextStyle floatingPillLabel;

  /// 상세 글 제목 (Pretendard 700/20, 시안 1806:7483)
  final TextStyle talkDetailTitle;

  /// 상세 한마디 (Pretendard 400/14, 시안 1813:7495). 여러 줄이라 줄 높이를 띄운다
  final TextStyle talkDetailNote;

  /// 상세 `일과로 가져오기` 버튼 (Pretendard 800/22, 시안 1813:7660 — 기본 버튼은 Tmoney)
  final TextStyle talkImportLabel;

  /// 상세 `도움돼요 13` 칩 · 가져감 숫자 (Pretendard 500/16, 시안 1813:7887)
  final TextStyle talkDetailStatLabel;

  /// 상세 댓글 머리 `댓글  3` (Pretendard 600/16, 시안 1830:7916)
  final TextStyle talkCommentsHeader;

  /// 이야기 폼 · 시트 구역 이름 (Pretendard 600/14, 일과 구역 이름과 같은 결)
  final TextStyle talkFormLabel;

  /// 이야기 안내 한 줄 · 글자 수 (Pretendard 400/13)
  final TextStyle talkGuide;

  /// 이야기 고르기 줄 이름 (Pretendard 500/16)
  final TextStyle talkChoiceLabel;

  /// 댓글 본문 (Pretendard 400/14, 시안 1860:7925)
  final TextStyle talkCommentBody;

  /// 댓글 입력 글자 (Pretendard 400/16, 시안 1806:7486)
  final TextStyle talkCommentField;

  /// 이야기 빈 상태 · 안내 제목 (Pretendard 600/16)
  final TextStyle talkEmptyTitle;

  /// 이야기 빈 상태 · 안내 설명 (Pretendard 400/14)
  final TextStyle talkEmptyBody;

  /// 이용 규칙 한 줄 (Pretendard 500/15)
  final TextStyle talkRuleText;

  /// 올리기 단계 제목 `어떤 일과를 나눌까요?` · `사진을 어떻게 올릴까요?` (Pretendard 600/18, 시안 1870:9066 · 1877:10504)
  final TextStyle talkShareStepTitle;

  /// 올리기 `일과 제목` 입력칸 글자 (Pretendard 600/18, 시안 1931:7183)
  final TextStyle talkShareTitleInput;

  /// 올리기 단계 제목 아래 안내 (Pretendard 400/14 · 줄 높이 1.2, 시안 1877:10505)
  final TextStyle talkShareGuide;

  /// 올리기 · 고치기 구역 이름 `내용` · `분류` · `이렇게 보여요` (Pretendard 500/16, 시안 1870:9448)
  final TextStyle talkShareSectionLabel;

  /// 분류 고르기 칩 글자 (Pretendard 500/16, 시안 1870:9476). 목록 분류 칩(14)보다 크다
  final TextStyle talkCategoryPickerLabel;

  /// 한마디 입력 · 안내 글자 (Pretendard 400/14 · 줄 높이 1.2, 시안 1870:9451)
  final TextStyle talkNoteInput;

  /// 한마디 글자 수 `0/300` (Pretendard 400/13, 시안 1870:9456)
  final TextStyle talkNoteCounter;

  /// 사진 `흐리게` · `그대로` 버튼 글자 (Pretendard 500/14, 시안 1877:10590)
  final TextStyle talkBlurChoiceLabel;



  /// 빈 상태 첫 줄 (Pretendard 500/16). 일과 카드 제목(600)보다 얇다 —
  /// 진짜 일과가 아니라 자리를 지키는 문구다.
  final TextStyle routineEmptyTitle;

  /// 코치마크 말풍선 글 (Pretendard 500 · 20 · 줄 높이 1.2, 시안 1274:10400).
  final TextStyle coachMessage;

  /// `지난 일과가 없어요` (Pretendard 500/15). 오늘 쪽(16)보다 1 작다 — 시안 그대로다.
  final TextStyle routineEmptyPast;

  /// 아이_별 화면 누적 별 숫자 (80/w800).
  final TextStyle starsCount;

  /// 일과 시트의 단계 번호 뱃지 (30/w800, Figma 956:4084 `style_H23PME`).
  ///
  /// **[starsCount](80)를 빌려 쓰지 않는다.** 이름이 비슷해 한 번 그렇게 썼다가
  /// 40×68 뱃지 안에서 숫자가 잘렸다. 쓰임이 다르면 크기도 다르다.
  final TextStyle stepBadgeNumber;

  /// 일과 시트 제목 (Figma 956:4084 `타이틀` — Pretendard 20).
  ///
  /// `reviewTitle`(24)을 쓰지 않는다 — 그건 다른 화면도 함께 쓰므로 여기서 크기를
  /// 바꾸면 손대지 않은 화면까지 딸려 바뀐다. 시안이 이 화면군만 Pretendard로
  /// 그렸기에 글꼴도 다르다.
  final TextStyle sheetTitle;

  /// 시트 제목 아래 안내 (Pretendard 400/16 · 줄 1.2, 검정). 시안 1759:9649 · 1869:8838
  final TextStyle sheetDescription;

  /// 설정 묶음 머리 글 (Pretendard 600/14). 시안 1589:8359 · 1274:9315
  final TextStyle settingsGroupLabel;

  /// 상단 탭 고른 칸 (Pretendard 600/16). 시안 1724:8346
  final TextStyle segmentedTabSelected;

  /// 상단 탭 안 고른 칸 (Pretendard 500/16). 시안 1724:8346
  final TextStyle segmentedTabUnselected;

  /// 일과 시트의 단계 제목 (Figma `963:4236` — Pretendard 16/600).
  /// `cardTitle`(Tmoney 17/800)과 다르다.
  final TextStyle sheetStepTitle;

  /// 일과 시트의 단계 설명 (Figma `963:4237` — Pretendard 13/400).
  /// `cardBody`(15)와 다르다.
  final TextStyle sheetStepBody;
  final TextStyle sheetActionLabel;

  /// 화면 위에 떠 있는 알약 버튼 글자 (일과관리 `+ 일과 만들기`, 16/800).
  /// 바닥 꽉 찬 버튼(`button` 22)보다 작게 — 격자 이름·제목보다 튀지 않게 (#807)
  final TextStyle floatingActionLabel;

  // --- 카드확인·이룸이 상세 (Figma 262:5124 / 309:3548) ---

  /// 카드확인 도구 버튼 3개의 라벨 (14/w500 Pretendard, 시안 1173:5575).
  final TextStyle editChipLabel;

  /// 폰 보호자 하단 바 칸 이름 (14/w500 Pretendard · 줄 1.0, 시안 1666:7082, #835).
  final TextStyle bottomNavLabel;

  /// 상단바 오른쪽 `임시저장` (16/w600, 시안 1173:5591).
  final TextStyle topBarAction;

  /// 시트 입력칸 글자 (Tmoney 16/w400, 줄 1.2, 시안 1197:6042).
  final TextStyle sheetFieldText;

  /// 시트의 `제목`·`설명` 라벨 (16/w400, 시안 1197:6027).
  final TextStyle sheetFieldLabel;

  /// 카드 수정·추가 시트 제목 (20/w700, 시안 1197:6030).
  final TextStyle sheetHeading;

  /// 순서 변경 모드 상단 제목 `카드 순서 변경` (18/w600, 시안 1197:5895).
  final TextStyle reorderTitle;

  /// 카드확인 보상 줄 (14/w600 Pretendard, 시안 1173:5544). 색은 부분마다 다르다.
  final TextStyle rewardLine;

  /// 아이 상세 상단바의 일과 제목 (18/w800).
  /// childTileTitle(18/w400)과 굵기가 달라 별개 토큰이다.
  final TextStyle childDetailTitle;

  /// 아이 홈 인사말 (22/w800, 줄 높이 1.2). Figma 1197:6810.
  /// [greeting](24)보다 작다 — 빈 상태 제목만 24 를 쓴다.
  final TextStyle childGreeting;

  /// 이룸이 화면 보상 칩 문구 (16/w600 Pretendard). Figma 1197:6775 · 1197:6942.
  final TextStyle rewardChipLabel;

  // --- 일과 입력 (Figma 238:1846) ---

  /// 일과 입력창 플레이스홀더 (16/w400 Pretendard, style_7YRXS7).
  /// promptBody(16/w500)와 굵기가 달라 별개 토큰이다.
  final TextStyle promptPlaceholder;

  /// 일과 입력칸 아래 개인정보 안내 (14/w500 Pretendard). 시안(style_H3KJNZ) 12는 50대 보호자에게 작아 14 (#1297).
  /// caption(12/w400 TmoneyRoundWind)과 폰트·굵기가 달라 별개 토큰이다.
  final TextStyle promptCaption;

  /// 로그인 버튼의 `최근 로그인` 알약 (12/w500 Pretendard, Figma `238:1808`).
  /// promptCaption과 값은 같지만 쓰임이 달라 따로 둔다 — 한쪽을 고칠 때
  /// 다른 쪽이 딸려 바뀌면 안 된다.
  final TextStyle lastLoginBadge;

  /// 로그인 화면 구석의 앱 버전 `v1.44.0` (10/w400 Pretendard).
  /// **시안이 없는 개발 쪽 임시값이다.** 알고 찾아야 보일 만큼 작게 둔다 —
  /// caption(12)보다 작은 글자는 이것뿐이다.
  final TextStyle appVersionTag;

  /// 일과 관리 격자 `새 일과` 칩 글자 (시안 1931:6929, Pretendard 10/w500)
  final TextStyle libraryNewChipLabel;

  /// 설정 목록 한 줄의 라벨 (16/w400 Pretendard, Figma `1022:4467`).
  ///
  /// `tileLabel`(13/w400 TmoneyRoundWind)과 크기·폰트가 모두 다르다.
  /// 회원탈퇴만 같은 크기에 w500 을 쓴다 — 굵기는 쓰는 쪽에서 얹는다.
  final TextStyle settingsTileLabel;

  /// AI 크레딧 카드 제목 `이번 주 AI 생성` (17/w700 Pretendard).
  final TextStyle creditTitle;

  /// AI 크레딧 남은 숫자 (32/w800 Pretendard). 시안은 37 이지만 설정 목록 폭(361)에 맞춰 줄였다.
  final TextStyle creditNumber;

  /// AI 크레딧 본문 (14/w400 Pretendard). 줄이 꺾일 수 있어 줄 높이를 준다.
  final TextStyle creditBody;

  /// AI 크레딧 작은 안내 (12/w400 Pretendard).
  final TextStyle creditCaption;

  /// 크레딧 단위 `/ 100 크레딧 남음` (14/w600, Figma `1532:7501`).
  final TextStyle creditUnit;

  /// 크레딧 `10월 19일(월) 0시에 다시 채워져요` (12/w500).
  final TextStyle creditReset;

  /// 크레딧 사용 내역의 날짜 머리글 `10월 1일` (14/w600, Figma `1589:8359`).
  final TextStyle creditHistoryDate;

  /// 크레딧 사용 내역 줄의 제목과 증감 값 (16/w600).
  final TextStyle creditHistoryRowTitle;

  /// 크레딧 사용 내역 줄의 부제 `카드 그림 4장・오전 11:23` (13/w400).
  final TextStyle creditHistoryRowDetail;

  /// 크레딧 사용 내역 줄의 이유 한 줄 `안 쓴 주간 크레딧은 넘어가지 않아요` (13/w500, 큰 글자에서 꺾여도 줄 간격 유지).
  final TextStyle creditHistoryRowReason;

  /// 알림 줄 문장 (14/w400 Pretendard, 두 줄일 때 줄 높이 1.2 — 시안 1724:8346).
  final TextStyle notificationRowText;

  /// 알림 줄 시각 `오전 11:23` (12/w400 Pretendard, 시안 1724:8346).
  final TextStyle notificationRowTime;

  /// 기기 알림 꺼짐 띠의 `켜기` 버튼 글자 (14/w600 Pretendard, 시안 1732:8433).
  final TextStyle notificationBannerButton;
  /// 함께하는 사람 머리 제목 `함께 돌보는 사람 N명` (18/w600 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleHeading;

  /// 머리 설명 · 그만두기 보조 글 (14/w400 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleCaption;

  /// 카드 위 제목 `초대` (16/w600 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleSectionLabel;

  /// 사람 이름 · 그만두기 줄 제목 (16/w500 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleRowName;

  /// `나` 배지 · 구분 칩 글자 (12/w500 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleChipLabel;

  /// 내 정보 닉네임 (18/w600 Pretendard, 시안 1736:8780).
  final TextStyle myInfoNickname;

  /// 내 정보 이룸이 카드 이름 (16/w600 Pretendard, 시안 1736:8780).
  final TextStyle myInfoElumiName;

  /// 내 정보 이메일·가입일 (13/w400 Pretendard, 시안 1736:8780).
  final TextStyle myInfoMeta;

  /// `이름 변경` 버튼 글자 (14/w600 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleRenameLabel;

  /// 이름 변경 시트 설명 (16/w400 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleEditDescription;

  /// 이름 변경 시트 구분 칩 글자 (18/w500 Pretendard, 시안 1027:4617 · 1532:6877).
  final TextStyle peopleEditChipLabel;

  /// 뒤로가기와 같은 줄에 서는 가운데 제목 (18/w600 Pretendard, Figma `1022:4467`).
  ///
  /// 본문 맨 위 큰 제목(`pinTitle` 28/w800 Tmoney)과 **크기·폰트·굵기가 모두 다르다.**
  /// 한쪽을 다른 쪽으로 쓰면 화면 성격이 바뀐다 — 네비게이션 제목과 페이지 제목이다.
  final TextStyle navTitle;

  /// 문의하기 시트 제목 (20/w700 Pretendard, Figma `1045:5005`).
  final TextStyle contactSheetTitle;

  /// 문의하기 시트의 메일 주소 (20/w400 Pretendard).
  /// 제목과 크기가 같지만 굵기가 달라 별개 토큰이다.
  final TextStyle contactSheetEmail;

  /// 행동 카드 제목 (25/w800, style_GKEQ8F).
  /// 순서 배지 숫자용 cardHeadline(30/w800)과 크기가 달라 별개 토큰이다.
  final TextStyle actionCardTitle;

  /// 그림 없는 카드(이룸이 화면)의 그림 자리 제목 (44/w800 · 임시 시안).
  /// 글자가 곧 그림 노릇을 하므로 [actionCardTitle](25)보다 아주 크게 둔다.
  final TextStyle defaultCardTitle;

  // --- 공지 팝업 (시안 `팝업` 1090:4922 `방침`) ---
  // 공통 팝업의 변형이다. 버튼 문구는 공통 팝업 `dialogAction` 을 그대로 쓴다.
  // 관리자 미리보기(`notice-preview.js` 맨 위 `APP`)가 같은 값으로 그리므로
  // 여기를 바꾸면 그쪽도 바꾼다 — 어긋나면 미리보기와 앱의 줄바꿈이 달라진다.
  //
  // **자간 0 을 적어 둔다.** 안 적으면 테마 기본 글자(Material 3 bodyMedium)의 자간 0.25 를
  // 물려받아 글이 시안보다 3% 넓어지고, 미리보기(자간 0)와 다른 자리에서 꺾인다.

  /// 공지 제목 (18/w500 Pretendard · 줄 19.8). `dialogTitle` 과 크기·굵기가 같지만
  /// 줄 간격이 다르다 — 공지 제목은 두 줄이 기본이라 시안이 110% 로 벌렸다.
  final TextStyle noticeTitle;

  /// 공지 본문 (16/w400 Pretendard · 줄 19.2).
  final TextStyle noticeBody;

  /// `일주일간 보지 않기` (14/w400 Pretendard). 설명 최소 14 (docs/08 §7-2).
  final TextStyle noticeHideLabel;

  // 인쇄 지면 (#1073): 시스템 글자 크기와 무관한 A4 포인트 크기, 앱 밖으로 나가 Pretendard(OFL)

  /// 인쇄 지면 제목 (일과 이름) (32/w700 Pretendard)
  final TextStyle printPageTitle;

  /// 인쇄 카드 제목 (20/w700 Pretendard)
  final TextStyle printCardTitle;

  /// 인쇄 카드 제목 · 큰 글자 테마 (32/w700 Pretendard)
  final TextStyle printCardTitleLarge;

  /// 인쇄 카드 설명 (카드 한 장 이미지) (14/w400 Pretendard)
  final TextStyle printCardDescription;

  /// 인쇄 카드 번호 배지 (18/w700 Pretendard)
  final TextStyle printCardNumber;

  /// 인쇄 지면 아래 띠 (이룸 로고 옆 문구 · 그림 출처) (12/w500 Pretendard)
  final TextStyle printFooter;

  // --- Pro 요금제 화면 · PRO 배지 · Pro 미리보기 (#1189, 디자이너 시안 전 임시 값) ---

  /// PRO 배지 글자 (12/w800 티머니, 대문자 자간 넓게)
  final TextStyle proPlanBadgeLabel;

  /// 요금제 화면 머리 제목 (24/w800 티머니)
  final TextStyle proPlanHeadline;

  /// 요금제 화면 머리 설명 (14/w400 Pretendard)
  final TextStyle proPlanSubline;

  /// 머리 비교 카드 일과 이름 (16/w800 티머니)
  final TextStyle proPlanCompareTitle;

  /// 머리 비교 카드 `Free · 이모지` (12/w400 Pretendard)
  final TextStyle proPlanCompareTag;

  /// 혜택 묶음 제목 (16/w800 티머니)
  final TextStyle proPlanBenefitTitle;

  /// 혜택 묶음 한 줄 (13/w400 Pretendard)
  final TextStyle proPlanBenefitDetail;

  /// 기간 카드 이름 `1년` (16/w800 티머니)
  final TextStyle proPlanOptionName;

  /// 기간 카드 설명 · 가격 단위 (12/w400 Pretendard)
  final TextStyle proPlanOptionCaption;

  /// 기간 카드 가격 (18/w800 티머니)
  final TextStyle proPlanOptionPrice;

  /// `N% 아껴요` 띠 (12/w800 티머니)
  final TextStyle proPlanRibbon;

  /// 요금제 화면 하단 버튼 · 미리보기 버튼 글자 (18/w800 티머니)
  final TextStyle proPlanCtaLabel;

  /// 버튼 아래 한 줄 · 법적 안내 (12/w400 Pretendard)
  final TextStyle proPlanFinePrint;

  /// Pro 미리보기 카드 제목 (18/w800 티머니)
  final TextStyle proPlanTeaserTitle;

  /// Pro 미리보기 카드 한 줄 (13/w400 Pretendard)
  final TextStyle proPlanTeaserBody;

  static const standard = AppTypography(
    title: TextStyle(
      fontFamily: fontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    button: TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    headline: TextStyle(
      fontFamily: fontFamily,
      fontSize: 26,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    subtitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    input: TextStyle(
      fontFamily: fontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    body: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    greeting: TextStyle(
      fontFamily: fontFamily,
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    cardTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    cardBody: TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    sectionTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    tileLabel: TextStyle(
      fontFamily: fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    caption: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    promptTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 30,
      fontWeight: FontWeight.w600,
      height: 1.1,
    ),
    promptBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.1,
    ),
    chipLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    stageLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    cardHeadline: TextStyle(
      fontFamily: fontFamily,
      fontSize: 30,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    cardDescription: TextStyle(
      fontFamily: fontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    reviewTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.1,
    ),
    pinTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    // 약관 전문. 시안(`1027:4831`)이 본문을 **12/w400 · 줄높이 120%** 로 잡는다.
    // 섹션은 시안에 따로 없어 본문과 같은 폭만큼만 내렸다 (16→14).
    docSection: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ),
    docBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    linkCode: TextStyle(
      fontFamily: fontFamily,
      fontSize: 40,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    weeklyReportHeroNumber: TextStyle(
      fontFamily: fontFamily,
      fontSize: 40,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    imageStyleOptionTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    imageStyleOptionBody: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    imageStyleCreditBar: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    linkTimer: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    linkRetryChip: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    dialogTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    dialogSentence: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    dialogAction: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    linkLater: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    helpLink: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    loginProvider: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.0,
    ),
    consentAllAgree: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    consentBadge: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    consentLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    bodySmall: TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    childTileTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    ringPercent: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    routineTileTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    routineTileMeta: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    routineTileReward: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    routineSectionLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    routineCreateLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 17,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    libraryTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    libraryTileLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    talkSectionTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    talkPopularTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    talkPostTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    talkPostNote: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    talkMeta: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    talkStatLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    talkCategoryLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    floatingPillLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    talkDetailTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ),
    talkDetailNote: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    talkImportLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    talkDetailStatLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    talkCommentsHeader: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    talkFormLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    talkGuide: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    talkChoiceLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    talkCommentBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    talkCommentField: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.3,
    ),
    talkEmptyTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ),
    talkEmptyBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    talkRuleText: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.4,
    ),
    talkShareStepTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    talkShareTitleInput: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    talkShareGuide: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    talkShareSectionLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    talkCategoryPickerLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    talkNoteInput: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    talkNoteCounter: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    talkBlurChoiceLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    coachMessage: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w500,
      height: 1.2,
    ),
    routineEmptyTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    routineEmptyPast: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    starsCount: TextStyle(
      fontFamily: fontFamily,
      fontSize: 80,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    stepBadgeNumber: TextStyle(
      fontFamily: fontFamily,
      fontSize: 30,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    sheetTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      // 시안(980:4892)은 700 이다. 600 으로 두면 제목이 눈에 띄게 얇다.
      fontWeight: FontWeight.w700,
      height: 1,
    ),
    sheetDescription: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.2,
      letterSpacing: 0,
    ),
    settingsGroupLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    segmentedTabSelected: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    segmentedTabUnselected: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    sheetStepTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1,
    ),
    sheetStepBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1,
    ),
    /// 시트 아래 큰 버튼 글자 (시안 963:4448 `편집하기`).
    ///
    /// **`button`(TmoneyRoundWind)과 다르다.** 같은 버튼 컴포넌트를 쓰는데도
    /// 시안이 시트에서만 Pretendard 로 덮어썼다. 공용 토큰을 고치면 보상 화면
    /// 같은 다른 버튼까지 바뀌므로 시트 전용으로 둔다.
    sheetActionLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      height: 1,
    ),
    floatingActionLabel: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w800,
      height: 1,
    ),
    editChipLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    bottomNavLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    topBarAction: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    sheetFieldText: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    sheetFieldLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    sheetHeading: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.0,
    ),
    reorderTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    rewardLine: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    childDetailTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    childGreeting: TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    rewardChipLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    promptPlaceholder: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      // Figma는 1em이지만 promptBody(1.1)와 다르면 힌트→입력 전환 때 높이가 튄다
      height: 1.1,
    ),
    promptCaption: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.3,
    ),
    contactSheetTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.0,
    ),
    contactSheetEmail: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    navTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    creditTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.2,
    ),
    creditNumber: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1.0,
    ),
    creditBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    creditReset: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    creditHistoryDate: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    creditHistoryRowTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    creditHistoryRowDetail: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    creditHistoryRowReason: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 1.3,
    ),
    notificationRowText: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.2,
    ),
    notificationRowTime: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    notificationBannerButton: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.0,
    ),
    creditUnit: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      // 시안 글자 상자 높이 17 (`1579:8121`)
      height: 17 / 14,
    ),
    creditCaption: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
    ),
    peopleHeading: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.0,
    ),
    peopleCaption: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.0,
    ),
    peopleSectionLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.0,
    ),
    peopleRowName: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.0,
    ),
    peopleChipLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.0,
    ),
    myInfoNickname: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.0,
    ),
    myInfoElumiName: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.0,
    ),
    myInfoMeta: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.0,
    ),
    peopleRenameLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.0,
    ),
    peopleEditDescription: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.2,
    ),
    peopleEditChipLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      // 테마 기본 자간(0.25)을 물려받지 않게 0 으로 고정
      letterSpacing: 0,
      height: 1.0,
    ),
    settingsTileLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    lastLoginBadge: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    appVersionTag: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 10,
      fontWeight: FontWeight.w400,
      height: 1.0,
    ),
    libraryNewChipLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 10,
      fontWeight: FontWeight.w500,
      height: 1.0,
    ),
    actionCardTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 25,
      fontWeight: FontWeight.w800,
      height: 1.0,
    ),
    defaultCardTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 44,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    noticeTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      height: 1.1,
      letterSpacing: 0,
    ),
    noticeBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.2,
      letterSpacing: 0,
    ),
    noticeHideLabel: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.0,
      letterSpacing: 0,
    ),
    printPageTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: 0,
    ),
    printCardTitle: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: 0,
    ),
    printCardTitleLarge: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: 0,
    ),
    printCardDescription: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.3,
      letterSpacing: 0,
    ),
    printCardNumber: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.0,
      letterSpacing: 0,
    ),
    printFooter: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.2,
      letterSpacing: 0,
    ),
    proPlanBadgeLabel: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w800,
      height: 1.0,
      letterSpacing: 0.7,
    ),
    proPlanHeadline: TextStyle(
      fontFamily: fontFamily,
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.35,
      letterSpacing: 0,
    ),
    proPlanSubline: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.4,
      letterSpacing: 0,
    ),
    proPlanCompareTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w800,
      height: 1.2,
      letterSpacing: 0,
    ),
    proPlanCompareTag: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.2,
      letterSpacing: 0,
    ),
    proPlanBenefitTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w800,
      height: 1.3,
      letterSpacing: 0,
    ),
    proPlanBenefitDetail: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: 0,
    ),
    proPlanOptionName: TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w800,
      height: 1.2,
      letterSpacing: 0,
    ),
    proPlanOptionCaption: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.3,
      letterSpacing: 0,
    ),
    proPlanOptionPrice: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      height: 1.2,
      letterSpacing: 0,
    ),
    proPlanRibbon: TextStyle(
      fontFamily: fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w800,
      height: 1.0,
      letterSpacing: 0,
    ),
    proPlanCtaLabel: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      height: 1.2,
      letterSpacing: 0,
    ),
    proPlanFinePrint: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.45,
      letterSpacing: 0,
    ),
    proPlanTeaserTitle: TextStyle(
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w800,
      height: 1.4,
      letterSpacing: 0,
    ),
    proPlanTeaserBody: TextStyle(
      fontFamily: promptFontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: 0,
    ),
  );

  /// 표준 Material 슬롯에 매핑한다.
  /// 기본 Flutter 위젯이 별도 설정 없이도 올바른 스타일로 렌더링되게 하기 위함.
  TextTheme toTextTheme(Color primary, Color secondary) => TextTheme(
        headlineLarge: title.copyWith(color: primary),
        headlineMedium: headline.copyWith(color: primary),
        titleMedium: subtitle.copyWith(color: primary),
        bodyLarge: input.copyWith(color: primary),
        bodyMedium: body.copyWith(color: secondary),
        labelLarge: button,
      );

  @override
  AppTypography copyWith({
    TextStyle? title,
    TextStyle? button,
    TextStyle? headline,
    TextStyle? subtitle,
    TextStyle? input,
    TextStyle? body,
    TextStyle? greeting,
    TextStyle? cardTitle,
    TextStyle? cardBody,
    TextStyle? sectionTitle,
    TextStyle? tileLabel,
    TextStyle? caption,
    TextStyle? promptTitle,
    TextStyle? promptBody,
    TextStyle? chipLabel,
    TextStyle? stageLabel,
    TextStyle? cardHeadline,
    TextStyle? cardDescription,
    TextStyle? reviewTitle,
    TextStyle? pinTitle,
    TextStyle? docSection,
    TextStyle? docBody,
    TextStyle? linkCode,
    TextStyle? weeklyReportHeroNumber,
    TextStyle? imageStyleOptionTitle,
    TextStyle? imageStyleOptionBody,
    TextStyle? imageStyleCreditBar,
    TextStyle? linkTimer,
    TextStyle? linkRetryChip,
    TextStyle? dialogTitle,
    TextStyle? dialogSentence,
    TextStyle? dialogAction,
    TextStyle? linkLater,
    TextStyle? helpLink,
    TextStyle? loginProvider,
    TextStyle? consentAllAgree,
    TextStyle? consentBadge,
    TextStyle? consentLabel,
    TextStyle? bodySmall,
    TextStyle? childTileTitle,
    TextStyle? ringPercent,
    TextStyle? routineTileTitle,
    TextStyle? routineTileMeta,
    TextStyle? routineTileReward,
    TextStyle? routineSectionLabel,
    TextStyle? routineCreateLabel,
    TextStyle? libraryTitle,
    TextStyle? libraryTileLabel,
    TextStyle? talkSectionTitle,
    TextStyle? talkPopularTitle,
    TextStyle? talkPostTitle,
    TextStyle? talkPostNote,
    TextStyle? talkMeta,
    TextStyle? talkStatLabel,
    TextStyle? talkCategoryLabel,
    TextStyle? floatingPillLabel,
    TextStyle? talkDetailTitle,
    TextStyle? talkDetailNote,
    TextStyle? talkImportLabel,
    TextStyle? talkDetailStatLabel,
    TextStyle? talkCommentsHeader,
    TextStyle? talkFormLabel,
    TextStyle? talkGuide,
    TextStyle? talkChoiceLabel,
    TextStyle? talkCommentBody,
    TextStyle? talkCommentField,
    TextStyle? talkEmptyTitle,
    TextStyle? talkEmptyBody,
    TextStyle? talkRuleText,
    TextStyle? talkShareStepTitle,
    TextStyle? talkShareTitleInput,
    TextStyle? talkShareGuide,
    TextStyle? talkShareSectionLabel,
    TextStyle? talkCategoryPickerLabel,
    TextStyle? talkNoteInput,
    TextStyle? talkNoteCounter,
    TextStyle? talkBlurChoiceLabel,
    TextStyle? routineEmptyTitle,
    TextStyle? coachMessage,
    TextStyle? routineEmptyPast,
    TextStyle? starsCount,
    TextStyle? stepBadgeNumber,
    TextStyle? sheetTitle,
    TextStyle? sheetDescription,
    TextStyle? settingsGroupLabel,
    TextStyle? segmentedTabSelected,
    TextStyle? segmentedTabUnselected,
    TextStyle? sheetStepTitle,
    TextStyle? sheetStepBody,
    TextStyle? sheetActionLabel,
    TextStyle? floatingActionLabel,
    TextStyle? editChipLabel,
    TextStyle? bottomNavLabel,
    TextStyle? topBarAction,
    TextStyle? sheetFieldText,
    TextStyle? sheetFieldLabel,
    TextStyle? sheetHeading,
    TextStyle? reorderTitle,
    TextStyle? rewardLine,
    TextStyle? childDetailTitle,
    TextStyle? childGreeting,
    TextStyle? rewardChipLabel,
    TextStyle? promptPlaceholder,
    TextStyle? promptCaption,
    TextStyle? lastLoginBadge,
    TextStyle? appVersionTag,
    TextStyle? libraryNewChipLabel,
    TextStyle? settingsTileLabel,
    TextStyle? creditTitle,
    TextStyle? creditNumber,
    TextStyle? creditBody,
    TextStyle? creditCaption,
    TextStyle? creditUnit,
    TextStyle? creditReset,
    TextStyle? creditHistoryDate,
    TextStyle? creditHistoryRowTitle,
    TextStyle? creditHistoryRowDetail,
    TextStyle? creditHistoryRowReason,
    TextStyle? notificationRowText,
    TextStyle? notificationRowTime,
    TextStyle? notificationBannerButton,
    TextStyle? peopleHeading,
    TextStyle? peopleCaption,
    TextStyle? peopleSectionLabel,
    TextStyle? peopleRowName,
    TextStyle? peopleChipLabel,
    TextStyle? myInfoNickname,
    TextStyle? myInfoElumiName,
    TextStyle? myInfoMeta,
    TextStyle? peopleRenameLabel,
    TextStyle? peopleEditDescription,
    TextStyle? peopleEditChipLabel,
    TextStyle? navTitle,
    TextStyle? contactSheetTitle,
    TextStyle? contactSheetEmail,
    TextStyle? actionCardTitle,
    TextStyle? defaultCardTitle,
    TextStyle? noticeTitle,
    TextStyle? noticeBody,
    TextStyle? noticeHideLabel,
    TextStyle? printPageTitle,
    TextStyle? printCardTitle,
    TextStyle? printCardTitleLarge,
    TextStyle? printCardDescription,
    TextStyle? printCardNumber,
    TextStyle? printFooter,
    TextStyle? proPlanBadgeLabel,
    TextStyle? proPlanHeadline,
    TextStyle? proPlanSubline,
    TextStyle? proPlanCompareTitle,
    TextStyle? proPlanCompareTag,
    TextStyle? proPlanBenefitTitle,
    TextStyle? proPlanBenefitDetail,
    TextStyle? proPlanOptionName,
    TextStyle? proPlanOptionCaption,
    TextStyle? proPlanOptionPrice,
    TextStyle? proPlanRibbon,
    TextStyle? proPlanCtaLabel,
    TextStyle? proPlanFinePrint,
    TextStyle? proPlanTeaserTitle,
    TextStyle? proPlanTeaserBody,
  }) {
    return AppTypography(
      title: title ?? this.title,
      button: button ?? this.button,
      headline: headline ?? this.headline,
      subtitle: subtitle ?? this.subtitle,
      input: input ?? this.input,
      body: body ?? this.body,
      greeting: greeting ?? this.greeting,
      cardTitle: cardTitle ?? this.cardTitle,
      cardBody: cardBody ?? this.cardBody,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      tileLabel: tileLabel ?? this.tileLabel,
      caption: caption ?? this.caption,
      promptTitle: promptTitle ?? this.promptTitle,
      promptBody: promptBody ?? this.promptBody,
      chipLabel: chipLabel ?? this.chipLabel,
      stageLabel: stageLabel ?? this.stageLabel,
      cardHeadline: cardHeadline ?? this.cardHeadline,
      cardDescription: cardDescription ?? this.cardDescription,
      reviewTitle: reviewTitle ?? this.reviewTitle,
      pinTitle: pinTitle ?? this.pinTitle,
      docSection: docSection ?? this.docSection,
      docBody: docBody ?? this.docBody,
      linkCode: linkCode ?? this.linkCode,
      weeklyReportHeroNumber: weeklyReportHeroNumber ?? this.weeklyReportHeroNumber,
      imageStyleOptionTitle:
          imageStyleOptionTitle ?? this.imageStyleOptionTitle,
      imageStyleOptionBody: imageStyleOptionBody ?? this.imageStyleOptionBody,
      imageStyleCreditBar: imageStyleCreditBar ?? this.imageStyleCreditBar,
      linkTimer: linkTimer ?? this.linkTimer,
      linkRetryChip: linkRetryChip ?? this.linkRetryChip,
      dialogTitle: dialogTitle ?? this.dialogTitle,
      dialogSentence: dialogSentence ?? this.dialogSentence,
      dialogAction: dialogAction ?? this.dialogAction,
      linkLater: linkLater ?? this.linkLater,
      helpLink: helpLink ?? this.helpLink,
      loginProvider: loginProvider ?? this.loginProvider,
      consentAllAgree: consentAllAgree ?? this.consentAllAgree,
      consentBadge: consentBadge ?? this.consentBadge,
      consentLabel: consentLabel ?? this.consentLabel,
      bodySmall: bodySmall ?? this.bodySmall,
      childTileTitle: childTileTitle ?? this.childTileTitle,
      ringPercent: ringPercent ?? this.ringPercent,
      routineTileTitle: routineTileTitle ?? this.routineTileTitle,
      routineTileMeta: routineTileMeta ?? this.routineTileMeta,
      routineTileReward: routineTileReward ?? this.routineTileReward,
      routineSectionLabel: routineSectionLabel ?? this.routineSectionLabel,
      routineCreateLabel: routineCreateLabel ?? this.routineCreateLabel,
      libraryTitle: libraryTitle ?? this.libraryTitle,
      libraryTileLabel: libraryTileLabel ?? this.libraryTileLabel,
      talkSectionTitle: talkSectionTitle ?? this.talkSectionTitle,
      talkPopularTitle: talkPopularTitle ?? this.talkPopularTitle,
      talkPostTitle: talkPostTitle ?? this.talkPostTitle,
      talkPostNote: talkPostNote ?? this.talkPostNote,
      talkMeta: talkMeta ?? this.talkMeta,
      talkStatLabel: talkStatLabel ?? this.talkStatLabel,
      talkCategoryLabel: talkCategoryLabel ?? this.talkCategoryLabel,
      floatingPillLabel: floatingPillLabel ?? this.floatingPillLabel,
      talkDetailTitle: talkDetailTitle ?? this.talkDetailTitle,
      talkDetailNote: talkDetailNote ?? this.talkDetailNote,
      talkImportLabel: talkImportLabel ?? this.talkImportLabel,
      talkDetailStatLabel: talkDetailStatLabel ?? this.talkDetailStatLabel,
      talkCommentsHeader: talkCommentsHeader ?? this.talkCommentsHeader,
      talkFormLabel: talkFormLabel ?? this.talkFormLabel,
      talkGuide: talkGuide ?? this.talkGuide,
      talkChoiceLabel: talkChoiceLabel ?? this.talkChoiceLabel,
      talkCommentBody: talkCommentBody ?? this.talkCommentBody,
      talkCommentField: talkCommentField ?? this.talkCommentField,
      talkEmptyTitle: talkEmptyTitle ?? this.talkEmptyTitle,
      talkEmptyBody: talkEmptyBody ?? this.talkEmptyBody,
      talkRuleText: talkRuleText ?? this.talkRuleText,
      talkShareStepTitle: talkShareStepTitle ?? this.talkShareStepTitle,
      talkShareTitleInput: talkShareTitleInput ?? this.talkShareTitleInput,
      talkShareGuide: talkShareGuide ?? this.talkShareGuide,
      talkShareSectionLabel: talkShareSectionLabel ?? this.talkShareSectionLabel,
      talkCategoryPickerLabel: talkCategoryPickerLabel ?? this.talkCategoryPickerLabel,
      talkNoteInput: talkNoteInput ?? this.talkNoteInput,
      talkNoteCounter: talkNoteCounter ?? this.talkNoteCounter,
      talkBlurChoiceLabel: talkBlurChoiceLabel ?? this.talkBlurChoiceLabel,
      routineEmptyTitle: routineEmptyTitle ?? this.routineEmptyTitle,
      coachMessage: coachMessage ?? this.coachMessage,
      routineEmptyPast: routineEmptyPast ?? this.routineEmptyPast,
      starsCount: starsCount ?? this.starsCount,
      stepBadgeNumber: stepBadgeNumber ?? this.stepBadgeNumber,
      sheetTitle: sheetTitle ?? this.sheetTitle,
      sheetDescription: sheetDescription ?? this.sheetDescription,
      settingsGroupLabel: settingsGroupLabel ?? this.settingsGroupLabel,
      segmentedTabSelected: segmentedTabSelected ?? this.segmentedTabSelected,
      segmentedTabUnselected: segmentedTabUnselected ?? this.segmentedTabUnselected,
      sheetStepTitle: sheetStepTitle ?? this.sheetStepTitle,
      sheetStepBody: sheetStepBody ?? this.sheetStepBody,
      sheetActionLabel: sheetActionLabel ?? this.sheetActionLabel,
      floatingActionLabel: floatingActionLabel ?? this.floatingActionLabel,
      editChipLabel: editChipLabel ?? this.editChipLabel,
      bottomNavLabel: bottomNavLabel ?? this.bottomNavLabel,
      topBarAction: topBarAction ?? this.topBarAction,
      sheetFieldText: sheetFieldText ?? this.sheetFieldText,
      sheetFieldLabel: sheetFieldLabel ?? this.sheetFieldLabel,
      sheetHeading: sheetHeading ?? this.sheetHeading,
      reorderTitle: reorderTitle ?? this.reorderTitle,
      rewardLine: rewardLine ?? this.rewardLine,
      childDetailTitle: childDetailTitle ?? this.childDetailTitle,
      childGreeting: childGreeting ?? this.childGreeting,
      rewardChipLabel: rewardChipLabel ?? this.rewardChipLabel,
      promptPlaceholder: promptPlaceholder ?? this.promptPlaceholder,
      promptCaption: promptCaption ?? this.promptCaption,
      lastLoginBadge: lastLoginBadge ?? this.lastLoginBadge,
      appVersionTag: appVersionTag ?? this.appVersionTag,
      libraryNewChipLabel: libraryNewChipLabel ?? this.libraryNewChipLabel,
      settingsTileLabel: settingsTileLabel ?? this.settingsTileLabel,
      creditTitle: creditTitle ?? this.creditTitle,
      creditNumber: creditNumber ?? this.creditNumber,
      creditBody: creditBody ?? this.creditBody,
      creditCaption: creditCaption ?? this.creditCaption,
      creditUnit: creditUnit ?? this.creditUnit,
      creditReset: creditReset ?? this.creditReset,
      creditHistoryDate: creditHistoryDate ?? this.creditHistoryDate,
      creditHistoryRowTitle: creditHistoryRowTitle ?? this.creditHistoryRowTitle,
      creditHistoryRowDetail: creditHistoryRowDetail ?? this.creditHistoryRowDetail,
      creditHistoryRowReason: creditHistoryRowReason ?? this.creditHistoryRowReason,
      notificationRowText: notificationRowText ?? this.notificationRowText,
      notificationRowTime: notificationRowTime ?? this.notificationRowTime,
      notificationBannerButton: notificationBannerButton ?? this.notificationBannerButton,
      peopleHeading: peopleHeading ?? this.peopleHeading,
      peopleCaption: peopleCaption ?? this.peopleCaption,
      peopleSectionLabel: peopleSectionLabel ?? this.peopleSectionLabel,
      peopleRowName: peopleRowName ?? this.peopleRowName,
      peopleChipLabel: peopleChipLabel ?? this.peopleChipLabel,
      myInfoNickname: myInfoNickname ?? this.myInfoNickname,
      myInfoElumiName: myInfoElumiName ?? this.myInfoElumiName,
      myInfoMeta: myInfoMeta ?? this.myInfoMeta,
      peopleRenameLabel: peopleRenameLabel ?? this.peopleRenameLabel,
      peopleEditDescription: peopleEditDescription ?? this.peopleEditDescription,
      peopleEditChipLabel: peopleEditChipLabel ?? this.peopleEditChipLabel,
      navTitle: navTitle ?? this.navTitle,
      contactSheetTitle: contactSheetTitle ?? this.contactSheetTitle,
      contactSheetEmail: contactSheetEmail ?? this.contactSheetEmail,
      actionCardTitle: actionCardTitle ?? this.actionCardTitle,
      defaultCardTitle: defaultCardTitle ?? this.defaultCardTitle,
      noticeTitle: noticeTitle ?? this.noticeTitle,
      noticeBody: noticeBody ?? this.noticeBody,
      noticeHideLabel: noticeHideLabel ?? this.noticeHideLabel,
      printPageTitle: printPageTitle ?? this.printPageTitle,
      printCardTitle: printCardTitle ?? this.printCardTitle,
      printCardTitleLarge: printCardTitleLarge ?? this.printCardTitleLarge,
      printCardDescription: printCardDescription ?? this.printCardDescription,
      printCardNumber: printCardNumber ?? this.printCardNumber,
      printFooter: printFooter ?? this.printFooter,
      proPlanBadgeLabel: proPlanBadgeLabel ?? this.proPlanBadgeLabel,
      proPlanHeadline: proPlanHeadline ?? this.proPlanHeadline,
      proPlanSubline: proPlanSubline ?? this.proPlanSubline,
      proPlanCompareTitle: proPlanCompareTitle ?? this.proPlanCompareTitle,
      proPlanCompareTag: proPlanCompareTag ?? this.proPlanCompareTag,
      proPlanBenefitTitle: proPlanBenefitTitle ?? this.proPlanBenefitTitle,
      proPlanBenefitDetail: proPlanBenefitDetail ?? this.proPlanBenefitDetail,
      proPlanOptionName: proPlanOptionName ?? this.proPlanOptionName,
      proPlanOptionCaption: proPlanOptionCaption ?? this.proPlanOptionCaption,
      proPlanOptionPrice: proPlanOptionPrice ?? this.proPlanOptionPrice,
      proPlanRibbon: proPlanRibbon ?? this.proPlanRibbon,
      proPlanCtaLabel: proPlanCtaLabel ?? this.proPlanCtaLabel,
      proPlanFinePrint: proPlanFinePrint ?? this.proPlanFinePrint,
      proPlanTeaserTitle: proPlanTeaserTitle ?? this.proPlanTeaserTitle,
      proPlanTeaserBody: proPlanTeaserBody ?? this.proPlanTeaserBody,
    );
  }

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      title: TextStyle.lerp(title, other.title, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      headline: TextStyle.lerp(headline, other.headline, t)!,
      subtitle: TextStyle.lerp(subtitle, other.subtitle, t)!,
      input: TextStyle.lerp(input, other.input, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      greeting: TextStyle.lerp(greeting, other.greeting, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      cardBody: TextStyle.lerp(cardBody, other.cardBody, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      tileLabel: TextStyle.lerp(tileLabel, other.tileLabel, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      promptTitle: TextStyle.lerp(promptTitle, other.promptTitle, t)!,
      promptBody: TextStyle.lerp(promptBody, other.promptBody, t)!,
      chipLabel: TextStyle.lerp(chipLabel, other.chipLabel, t)!,
      stageLabel: TextStyle.lerp(stageLabel, other.stageLabel, t)!,
      cardHeadline: TextStyle.lerp(cardHeadline, other.cardHeadline, t)!,
      cardDescription: TextStyle.lerp(cardDescription, other.cardDescription, t)!,
      reviewTitle: TextStyle.lerp(reviewTitle, other.reviewTitle, t)!,
      pinTitle: TextStyle.lerp(pinTitle, other.pinTitle, t)!,
      docSection: TextStyle.lerp(docSection, other.docSection, t)!,
      docBody: TextStyle.lerp(docBody, other.docBody, t)!,
      linkCode: TextStyle.lerp(linkCode, other.linkCode, t)!,
      weeklyReportHeroNumber: TextStyle.lerp(weeklyReportHeroNumber, other.weeklyReportHeroNumber, t)!,
      imageStyleOptionTitle: TextStyle.lerp(
        imageStyleOptionTitle,
        other.imageStyleOptionTitle,
        t,
      )!,
      imageStyleOptionBody: TextStyle.lerp(
        imageStyleOptionBody,
        other.imageStyleOptionBody,
        t,
      )!,
      imageStyleCreditBar: TextStyle.lerp(
        imageStyleCreditBar,
        other.imageStyleCreditBar,
        t,
      )!,
      linkTimer: TextStyle.lerp(linkTimer, other.linkTimer, t)!,
      linkRetryChip:
          TextStyle.lerp(linkRetryChip, other.linkRetryChip, t)!,
      dialogTitle: TextStyle.lerp(dialogTitle, other.dialogTitle, t)!,
      dialogSentence:
          TextStyle.lerp(dialogSentence, other.dialogSentence, t)!,
      dialogAction: TextStyle.lerp(dialogAction, other.dialogAction, t)!,
      linkLater: TextStyle.lerp(linkLater, other.linkLater, t)!,
      helpLink: TextStyle.lerp(helpLink, other.helpLink, t)!,
      loginProvider: TextStyle.lerp(loginProvider, other.loginProvider, t)!,
      consentAllAgree:
          TextStyle.lerp(consentAllAgree, other.consentAllAgree, t)!,
      consentBadge: TextStyle.lerp(consentBadge, other.consentBadge, t)!,
      consentLabel: TextStyle.lerp(consentLabel, other.consentLabel, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      childTileTitle: TextStyle.lerp(childTileTitle, other.childTileTitle, t)!,
      ringPercent: TextStyle.lerp(ringPercent, other.ringPercent, t)!,
      routineTileTitle: TextStyle.lerp(routineTileTitle, other.routineTileTitle, t)!,
      routineTileMeta: TextStyle.lerp(routineTileMeta, other.routineTileMeta, t)!,
      routineTileReward: TextStyle.lerp(routineTileReward, other.routineTileReward, t)!,
      routineSectionLabel: TextStyle.lerp(routineSectionLabel, other.routineSectionLabel, t)!,
      routineCreateLabel: TextStyle.lerp(routineCreateLabel, other.routineCreateLabel, t)!,
      libraryTitle: TextStyle.lerp(libraryTitle, other.libraryTitle, t)!,
      libraryTileLabel: TextStyle.lerp(libraryTileLabel, other.libraryTileLabel, t)!,
      talkSectionTitle: TextStyle.lerp(talkSectionTitle, other.talkSectionTitle, t)!,
      talkPopularTitle: TextStyle.lerp(talkPopularTitle, other.talkPopularTitle, t)!,
      talkPostTitle: TextStyle.lerp(talkPostTitle, other.talkPostTitle, t)!,
      talkPostNote: TextStyle.lerp(talkPostNote, other.talkPostNote, t)!,
      talkMeta: TextStyle.lerp(talkMeta, other.talkMeta, t)!,
      talkStatLabel: TextStyle.lerp(talkStatLabel, other.talkStatLabel, t)!,
      talkCategoryLabel: TextStyle.lerp(talkCategoryLabel, other.talkCategoryLabel, t)!,
      floatingPillLabel: TextStyle.lerp(floatingPillLabel, other.floatingPillLabel, t)!,
      talkDetailTitle: TextStyle.lerp(talkDetailTitle, other.talkDetailTitle, t)!,
      talkDetailNote: TextStyle.lerp(talkDetailNote, other.talkDetailNote, t)!,
      talkImportLabel: TextStyle.lerp(talkImportLabel, other.talkImportLabel, t)!,
      talkDetailStatLabel: TextStyle.lerp(talkDetailStatLabel, other.talkDetailStatLabel, t)!,
      talkCommentsHeader: TextStyle.lerp(talkCommentsHeader, other.talkCommentsHeader, t)!,
      talkFormLabel: TextStyle.lerp(talkFormLabel, other.talkFormLabel, t)!,
      talkGuide: TextStyle.lerp(talkGuide, other.talkGuide, t)!,
      talkChoiceLabel: TextStyle.lerp(talkChoiceLabel, other.talkChoiceLabel, t)!,
      talkCommentBody: TextStyle.lerp(talkCommentBody, other.talkCommentBody, t)!,
      talkCommentField: TextStyle.lerp(talkCommentField, other.talkCommentField, t)!,
      talkEmptyTitle: TextStyle.lerp(talkEmptyTitle, other.talkEmptyTitle, t)!,
      talkEmptyBody: TextStyle.lerp(talkEmptyBody, other.talkEmptyBody, t)!,
      talkRuleText: TextStyle.lerp(talkRuleText, other.talkRuleText, t)!,
      talkShareStepTitle: TextStyle.lerp(talkShareStepTitle, other.talkShareStepTitle, t)!,
      talkShareTitleInput: TextStyle.lerp(talkShareTitleInput, other.talkShareTitleInput, t)!,
      talkShareGuide: TextStyle.lerp(talkShareGuide, other.talkShareGuide, t)!,
      talkShareSectionLabel: TextStyle.lerp(talkShareSectionLabel, other.talkShareSectionLabel, t)!,
      talkCategoryPickerLabel: TextStyle.lerp(talkCategoryPickerLabel, other.talkCategoryPickerLabel, t)!,
      talkNoteInput: TextStyle.lerp(talkNoteInput, other.talkNoteInput, t)!,
      talkNoteCounter: TextStyle.lerp(talkNoteCounter, other.talkNoteCounter, t)!,
      talkBlurChoiceLabel: TextStyle.lerp(talkBlurChoiceLabel, other.talkBlurChoiceLabel, t)!,
      routineEmptyTitle: TextStyle.lerp(routineEmptyTitle, other.routineEmptyTitle, t)!,
      coachMessage: TextStyle.lerp(coachMessage, other.coachMessage, t)!,
      routineEmptyPast: TextStyle.lerp(routineEmptyPast, other.routineEmptyPast, t)!,
      starsCount: TextStyle.lerp(starsCount, other.starsCount, t)!,
      stepBadgeNumber: TextStyle.lerp(stepBadgeNumber, other.stepBadgeNumber, t)!,
      sheetTitle: TextStyle.lerp(sheetTitle, other.sheetTitle, t)!,
      sheetDescription: TextStyle.lerp(
        sheetDescription,
        other.sheetDescription,
        t,
      )!,
      settingsGroupLabel: TextStyle.lerp(settingsGroupLabel, other.settingsGroupLabel, t)!,
      segmentedTabSelected: TextStyle.lerp(segmentedTabSelected, other.segmentedTabSelected, t)!,
      segmentedTabUnselected: TextStyle.lerp(segmentedTabUnselected, other.segmentedTabUnselected, t)!,
      sheetStepTitle: TextStyle.lerp(sheetStepTitle, other.sheetStepTitle, t)!,
      sheetStepBody: TextStyle.lerp(sheetStepBody, other.sheetStepBody, t)!,
      sheetActionLabel: TextStyle.lerp(
        sheetActionLabel,
        other.sheetActionLabel,
        t,
      )!,
      floatingActionLabel: TextStyle.lerp(
        floatingActionLabel,
        other.floatingActionLabel,
        t,
      )!,
      editChipLabel: TextStyle.lerp(editChipLabel, other.editChipLabel, t)!,
      bottomNavLabel: TextStyle.lerp(bottomNavLabel, other.bottomNavLabel, t)!,
      topBarAction: TextStyle.lerp(topBarAction, other.topBarAction, t)!,
      sheetFieldText: TextStyle.lerp(sheetFieldText, other.sheetFieldText, t)!,
      sheetFieldLabel: TextStyle.lerp(sheetFieldLabel, other.sheetFieldLabel, t)!,
      sheetHeading: TextStyle.lerp(sheetHeading, other.sheetHeading, t)!,
      reorderTitle: TextStyle.lerp(reorderTitle, other.reorderTitle, t)!,
      rewardLine: TextStyle.lerp(rewardLine, other.rewardLine, t)!,
      childDetailTitle:
          TextStyle.lerp(childDetailTitle, other.childDetailTitle, t)!,
      childGreeting: TextStyle.lerp(childGreeting, other.childGreeting, t)!,
      rewardChipLabel:
          TextStyle.lerp(rewardChipLabel, other.rewardChipLabel, t)!,
      promptPlaceholder:
          TextStyle.lerp(promptPlaceholder, other.promptPlaceholder, t)!,
      promptCaption: TextStyle.lerp(promptCaption, other.promptCaption, t)!,
      lastLoginBadge: TextStyle.lerp(lastLoginBadge, other.lastLoginBadge, t)!,
      appVersionTag: TextStyle.lerp(appVersionTag, other.appVersionTag, t)!,
      libraryNewChipLabel: TextStyle.lerp(
        libraryNewChipLabel,
        other.libraryNewChipLabel,
        t,
      )!,
      settingsTileLabel:
          TextStyle.lerp(settingsTileLabel, other.settingsTileLabel, t)!,
      creditTitle: TextStyle.lerp(creditTitle, other.creditTitle, t)!,
      creditNumber: TextStyle.lerp(creditNumber, other.creditNumber, t)!,
      creditBody: TextStyle.lerp(creditBody, other.creditBody, t)!,
      creditCaption: TextStyle.lerp(creditCaption, other.creditCaption, t)!,
      creditUnit: TextStyle.lerp(creditUnit, other.creditUnit, t)!,
      creditReset: TextStyle.lerp(creditReset, other.creditReset, t)!,
      creditHistoryDate: TextStyle.lerp(creditHistoryDate, other.creditHistoryDate, t)!,
      creditHistoryRowTitle: TextStyle.lerp(creditHistoryRowTitle, other.creditHistoryRowTitle, t)!,
      creditHistoryRowDetail: TextStyle.lerp(creditHistoryRowDetail, other.creditHistoryRowDetail, t)!,
      creditHistoryRowReason: TextStyle.lerp(creditHistoryRowReason, other.creditHistoryRowReason, t)!,
      notificationRowText: TextStyle.lerp(notificationRowText, other.notificationRowText, t)!,
      notificationRowTime: TextStyle.lerp(notificationRowTime, other.notificationRowTime, t)!,
      notificationBannerButton: TextStyle.lerp(notificationBannerButton, other.notificationBannerButton, t)!,
      peopleHeading: TextStyle.lerp(peopleHeading, other.peopleHeading, t)!,
      peopleCaption: TextStyle.lerp(peopleCaption, other.peopleCaption, t)!,
      peopleSectionLabel: TextStyle.lerp(peopleSectionLabel, other.peopleSectionLabel, t)!,
      peopleRowName: TextStyle.lerp(peopleRowName, other.peopleRowName, t)!,
      peopleChipLabel: TextStyle.lerp(peopleChipLabel, other.peopleChipLabel, t)!,
      myInfoNickname: TextStyle.lerp(myInfoNickname, other.myInfoNickname, t)!,
      myInfoElumiName: TextStyle.lerp(myInfoElumiName, other.myInfoElumiName, t)!,
      myInfoMeta: TextStyle.lerp(myInfoMeta, other.myInfoMeta, t)!,
      peopleRenameLabel: TextStyle.lerp(peopleRenameLabel, other.peopleRenameLabel, t)!,
      peopleEditDescription: TextStyle.lerp(peopleEditDescription, other.peopleEditDescription, t)!,
      peopleEditChipLabel: TextStyle.lerp(peopleEditChipLabel, other.peopleEditChipLabel, t)!,
      navTitle: TextStyle.lerp(navTitle, other.navTitle, t)!,
      contactSheetTitle:
          TextStyle.lerp(contactSheetTitle, other.contactSheetTitle, t)!,
      contactSheetEmail:
          TextStyle.lerp(contactSheetEmail, other.contactSheetEmail, t)!,
      actionCardTitle:
          TextStyle.lerp(actionCardTitle, other.actionCardTitle, t)!,
      defaultCardTitle:
          TextStyle.lerp(defaultCardTitle, other.defaultCardTitle, t)!,
      noticeTitle: TextStyle.lerp(noticeTitle, other.noticeTitle, t)!,
      noticeBody: TextStyle.lerp(noticeBody, other.noticeBody, t)!,
      noticeHideLabel:
          TextStyle.lerp(noticeHideLabel, other.noticeHideLabel, t)!,
      printPageTitle: TextStyle.lerp(printPageTitle, other.printPageTitle, t)!,
      printCardTitle: TextStyle.lerp(printCardTitle, other.printCardTitle, t)!,
      printCardTitleLarge: TextStyle.lerp(printCardTitleLarge, other.printCardTitleLarge, t)!,
      printCardDescription: TextStyle.lerp(printCardDescription, other.printCardDescription, t)!,
      printCardNumber: TextStyle.lerp(printCardNumber, other.printCardNumber, t)!,
      printFooter: TextStyle.lerp(printFooter, other.printFooter, t)!,
      proPlanBadgeLabel: TextStyle.lerp(proPlanBadgeLabel, other.proPlanBadgeLabel, t)!,
      proPlanHeadline: TextStyle.lerp(proPlanHeadline, other.proPlanHeadline, t)!,
      proPlanSubline: TextStyle.lerp(proPlanSubline, other.proPlanSubline, t)!,
      proPlanCompareTitle: TextStyle.lerp(proPlanCompareTitle, other.proPlanCompareTitle, t)!,
      proPlanCompareTag: TextStyle.lerp(proPlanCompareTag, other.proPlanCompareTag, t)!,
      proPlanBenefitTitle: TextStyle.lerp(proPlanBenefitTitle, other.proPlanBenefitTitle, t)!,
      proPlanBenefitDetail: TextStyle.lerp(proPlanBenefitDetail, other.proPlanBenefitDetail, t)!,
      proPlanOptionName: TextStyle.lerp(proPlanOptionName, other.proPlanOptionName, t)!,
      proPlanOptionCaption: TextStyle.lerp(proPlanOptionCaption, other.proPlanOptionCaption, t)!,
      proPlanOptionPrice: TextStyle.lerp(proPlanOptionPrice, other.proPlanOptionPrice, t)!,
      proPlanRibbon: TextStyle.lerp(proPlanRibbon, other.proPlanRibbon, t)!,
      proPlanCtaLabel: TextStyle.lerp(proPlanCtaLabel, other.proPlanCtaLabel, t)!,
      proPlanFinePrint: TextStyle.lerp(proPlanFinePrint, other.proPlanFinePrint, t)!,
      proPlanTeaserTitle: TextStyle.lerp(proPlanTeaserTitle, other.proPlanTeaserTitle, t)!,
      proPlanTeaserBody: TextStyle.lerp(proPlanTeaserBody, other.proPlanTeaserBody, t)!,
    );
  }
}

/// 두 줄 이상 흐르는 안내 문단의 줄 높이.
///
/// 토큰은 시안의 한 줄 자리에 맞춘 값(height 1.0)이라, 여러 줄로 흐르면 위아래 줄이 붙어 답답하게 읽힌다.
/// 문단에만 붙이고 한 줄 라벨에는 쓰지 않는다 — 고정 높이로 놓인 줄의 자리가 바뀐다.
extension ParagraphTextStyle on TextStyle {
  TextStyle get paragraph => copyWith(height: 1.45);
}
