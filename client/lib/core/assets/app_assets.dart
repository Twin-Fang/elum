import '../../shared/models/reward_character.dart';
import '../../shared/models/character.dart';

/// 에셋 경로 상수.
///
/// 위젯에 `'assets/images/...'` 문자열을 직접 쓰지 않는다.
/// 오타는 런타임에야 드러나고, 파일명이 바뀌면 어디를 고쳐야 할지 알 수 없다.
///
/// 에셋을 추가하면 (1) 이 파일 (2) pubspec.yaml `assets:` 를 함께 수정한다.
abstract final class AppAssets {
  static const _images = 'assets/images';

  /// 이룸이 칭찬 소리 (#777). 원본 생성: `tool/mix_praise_sounds.py`
  /// 효과음(반짝) + 서버 음성(Supertonic F1, 한국어) 한 파일, AAC 64kbps
  static const _sounds = 'assets/sounds';
  static const soundChimeCheck = '$_sounds/chime_check.m4a';
  static const soundPraiseCheck1 = '$_sounds/praise_check_1.m4a'; // 잘했어요!
  static const soundPraiseCheck2 = '$_sounds/praise_check_2.m4a'; // 멋져요!
  static const soundPraiseCheck3 = '$_sounds/praise_check_3.m4a'; // 최고예요!
  static const soundPraiseDone = '$_sounds/praise_done.m4a'; // 다 해냈어요! 정말 멋져요!

  /// 카드 그림 자리의 무료 픽토그램 — Mulberry Symbols v3.6.1 (CC BY-SA 4.0).
  ///
  /// [id] 는 서버가 내려주는 `pictogramId` (SVG 파일명 stem, 예 `get_dressed_,_to`).
  /// **원본 SVG 를 고치거나 다시 칠하지 않는다** — 라이선스가 변형을 막는다. 크기와 배치만 바꾼다.
  /// 허용 id 는 `PictogramCatalog` 가 걸러 준다.
  static String pictogram(String id) => 'assets/pictograms/$id.svg';

  /// 카드 그림 자리의 이모지 그림 — Twemoji v15.0.0 (CC BY 4.0, #1149).
  ///
  /// [id] 는 `emoji_` 로 시작하는 `pictogramId` (예 `emoji_toothbrush`). 원본 SVG 그대로 번들
  /// (server/tool/emoji 생성물). 허용 id 는 `PictogramCatalog` 가 걸러 준다.
  static String emoji(String id) => 'assets/emoji/$id.svg';

  /// 오픈소스 라이선스 전문 (#1046). Mulberry 는 그림과 같이 받은 원문을 그대로 씀
  static const licenseMulberrySymbols = 'assets/pictograms/LICENSE.txt';
  static const licenseTwemoji = 'assets/emoji/LICENSE.txt';
  static const licensePretendard = 'assets/licenses/pretendard_ofl.txt';
  static const licenseTmoneyRoundWind = 'assets/licenses/tmoney_round_wind.txt';

  /// 온보딩 예시 일과 카드 이미지 (루미, 512×512 투명 배경 WebP).
  ///
  /// [id] 는 서버가 내려주는 `exampleImageId` (파일명 stem, 예 `fold_blanket`).
  /// 허용 id 는 `ExampleCardImageCatalog` 가 걸러 준다.
  static String exampleRoutineImage(String id) =>
      '$_images/example_routines/$id.webp';

  /// 소셜 로그인 제공자 로고 (22×22). Figma `로그인`(238:1808)에서 받았다.
  ///
  /// **각 사의 브랜드 자산이다.** 색·비율을 바꾸면 제공자 검수·스토어 심사에서
  /// 지적받는다. 파일을 열어 색을 고치지 않는다.
  static const _loginIcons = 'assets/icon/login';
  static const loginKakao = '$_loginIcons/kakao.svg';
  static const loginNaver = '$_loginIcons/naver.svg';
  static const loginApple = '$_loginIcons/apple.svg';
  // 구글 G 로고 (공식 4색). 로그인 버튼엔 없고 내 정보 가입 방법 배지에만 씀 (#849)
  static const loginGoogle = '$_loginIcons/google.svg';

  /// 공통 팝업의 성공 아이콘 (40×40 원 + 흰 체크). Figma `채크_라운드`(726:4882).
  /// 원과 체크가 한 파일에 있어 크기만 바꿔 쓰면 된다.
  static const dialogCheck = 'assets/icon/dialog/check_round.svg';

  /// 공통 팝업의 삭제 아이콘 (40×40 붉은 원 + 흰 휴지통). Figma 931:4877.
  ///
  /// 이미 저장된 것을 지울 때만 쓴다. 그 밖의 주의·실패는 [dialogAlert] 다.
  static const dialogTrash = 'assets/icon/dialog/trash_round.svg';

  /// 주의·실패 팝업 — 붉은 원에 느낌표 (Figma `팝업` 1045:5212 · 1045:5098).
  ///
  /// 로그아웃·회원탈퇴·모든 실패가 같은 아이콘을 쓴다. 이룸이 화면도 같다 —
  /// 시안에 노란 경고가 없다.
  static const dialogAlert = 'assets/icon/dialog/alert_round.svg';

  /// 보호자 하단 바 아이콘 4개 (Flaticon bold rounded, 시안 `네비게이션바` 1666:7082, #835).
  /// 한 가지 색(#242634)으로 받아 두고 고른 칸 · 아닌 칸 색은 코드에서 입힌다
  static const _navIcons = 'assets/icon/nav';
  static const navHome = '$_navIcons/nav_home.svg';
  static const navFolder = '$_navIcons/nav_folder.svg';
  static const navComment = '$_navIcons/nav_comment.svg';
  static const navUser = '$_navIcons/nav_user.svg';

  /// 일과 관리 칸을 고를 때 폴더 안에 그려졌다 사라지는 체크. 폴더(24×22)와 같은 viewBox라 그대로 겹친다
  static const navFolderCheck = '$_navIcons/nav_folder_check.svg';

  /// 뒤로가기 (24×24). Figma `fi-br-angle-left`.
  /// Material 아이콘은 형태가 달라 쓰지 않는다.
  static const iconBack = '$_images/icon_back.svg';

  // --- 입력 필드 아이콘 ---

  /// 캐릭터 일러스트 (약 164×164). 카드 속 주인공으로도 쓰인다.
  static String character(CardCharacter character) => switch (character) {
        CardCharacter.cat => '$_images/character_cat.svg',
        CardCharacter.fox => '$_images/character_fox.svg',
      };

  // --- 보호자 홈 (Figma `보호자_홈` 217:2655) ---

  /// 상단 로고 (80×30). 시작 화면 로고(164×60)와 크기가 달라 따로 받았다.
  static const homeLogo = '$_images/logo_elum_home.svg';

  /// 섹션 제목 앞 반짝임 (15×18). Figma `sparkles`.
  static const iconSparkles = '$_images/icon_sparkles.svg';

  /// 홈으로 돌아가기 (24×24). Figma `fi-br-home`.
  /// 일과 만들기 흐름에서 뒤로가기 옆에 함께 놓인다.
  static const iconHome = '$_images/icon_home.svg';

  /// 카드 읽어주기 (25×25). Figma `fi-br-volume`.
  static const iconVolume = '$_images/icon_volume.svg';

  /// 카드확인의 카드 삭제 버튼 (30×30 — 흐린 원 + X).
  /// Figma 393:4010 (262:5124 이미지 우상단).
  static const iconCardDelete = '$_images/icon_card_delete.svg';

  /// 보상 화면의 포포 일러스트 (117×104). Figma 334:4433.
  static const rewardPopo = '$_images/reward_popo.svg';

  /// 보상 화면의 루미 일러스트 (124.7×114). Figma 309:4055.
  static const rewardLumi = '$_images/reward_lumi.svg';

  /// 보상 화면의 루루 일러스트 (122.7×97.6). Figma 343:4434.
  static const rewardRuru = '$_images/reward_ruru.svg';

  /// 보상 캐릭터 → 일러스트. switch라 새 캐릭터 추가 시 컴파일 에러로 잡힌다.
  static String rewardCharacter(RewardCharacter character) =>
      switch (character) {
        RewardCharacter.lumi => rewardLumi,
        RewardCharacter.popo => rewardPopo,
        RewardCharacter.ruru => rewardRuru,
      };

  /// 아이 홈 우측 상단 캐릭터 배지 (56×56). Figma 356:5106(고양이) · 382:3257(여우).
  ///
  /// 둥근 사각형 테두리 + 배경까지 포함한다. 캐릭터마다 **색이 다르다** —
  /// 고양이는 파랑(#9CADF1 / #CED8FF), 여우는 주황(#EB9B73 / #FFDAC7).
  static String characterBadgeFramed(CardCharacter character) =>
      switch (character) {
        CardCharacter.cat => '$_images/character_badge_framed_ruru.svg',
        CardCharacter.fox => '$_images/character_badge_framed_popo.svg',
      };

  /// 완료 체크 (10×10). Figma `fi-br-check`.
  /// 로딩 화면의 단계별 완료 표시에 쓴다.
  static const iconCheck = '$_images/icon_check.svg';

  /// 잠금 (24×24, `fi-br-lock` 결). Free 에게 잠긴 Pro 선택지의 라디오 자리 (#1286)
  static const iconLock = '$_images/icon_lock.svg';

  /// 동그란 체크 안의 **체크 표시만** (Figma `채크_라운드` 726:4866).
  ///
  /// `Icons.check` 글리프를 쓰면 안 된다 — 시안의 체크는 가로로 긴 벡터라
  /// 정사각 글리프와 모양이 다르다. 20 기준으로 10.91×8.13 이다.
  static const iconCheckMark = '$_images/icon_check_mark.svg';

  /// 일과 만들기 화면 상단의 큰 반짝임 (30×36).
  /// Figma `보호자_새로운 일과 만들기`(238:1643)의 `sparkles`(238:1784).
  /// [iconSparkles]와 크기·비율이 달라 따로 받았다.
  static const iconSparklesLarge = '$_images/icon_sparkles_large.svg';

  /// 보상 설정의 `보상이 왜 필요한가요?` 앞 물음표 원 (14×14, #74757D).
  /// Figma `1082:4792` — 시안은 SF Symbol `questionmark.circle` 글자라
  /// 안드로이드에 없다. 윤곽선으로 뽑아 받았다.
  static const iconQuestionCircle = '$_images/icon_question_circle.svg';

  /// 임시저장 (상단바, 디스켓 선 그림)
  static const iconDraftSave = '$_images/icon_draft_save.svg';

  /// 준비 로딩 화면의 루미 캐릭터 (Figma `262:4675` `Group 26`).
  ///
  /// **`prepare` 화면에만 있다** — 카드 생성 로딩(262:4703)에는 없다.
  /// 화면 왼쪽 밖(x=-48)에 걸쳐 몸통 일부만 보인다.
  ///
  /// **PNG다.** 더듬이 끝 민트 구슬의 빛이 SVG `<filter>`라 렌더러가 통째로
  /// 버려 납작한 점만 남았고, 몸통 방사형 그라데이션 셋에도 `gradientTransform`
  /// 행렬이 걸려 빛 자리가 어긋났다. 병아리 몸통·구슬과 같은 부류다.
  static const lumiThinking = '$_images/lumi_thinking.png';

  /// AI 메모리 위 카드 그림 (공책 든 루미, 투명 PNG 384)
  static const routineMemoryHero = '$_images/routine_memory_hero.png';

  /// 크레딧 그림 (투명 PNG 256): 정면 = 기본 · 주기 지급 / 보너스(주황) / 구매(보라) / 한 장(살짝 기움) / 여러 장.
  /// 별은 이룸이 보상 그림이라 크레딧에는 쓰지 않는다.
  static const creditTicket = '$_images/credit_ticket.png';
  static const creditTicketBonus = '$_images/credit_ticket_bonus.png';
  static const creditTicketPurchased = '$_images/credit_ticket_purchased.png';
  static const creditTicketTilted = '$_images/credit_ticket_tilted.png';
  static const creditTicketStack = '$_images/credit_ticket_stack.png';

  /// 크레딧 소진 팝업의 루미 (빈 주머니를 들고 앉음, 옆에 표 한 장, 투명 배경)
  static const creditEmptyLumi = '$_images/credit_empty_lumi.png';

  /// 광고 보상 받은 순간 큰 그림: 민트 표 + 반짝임 (투명 PNG 512, 튀어 오르고 둥실)
  static const creditRewardBurst = '$_images/credit_reward_burst.png';

  /// 일과 완료 화면 보상 선물 상자 (이미지 하네스 3D, 소개 사이트 보상 칸과 같은 그림)
  static const rewardGift = '$_images/reward_gift.png';

  /// 보상 안내 시트 단계 그림 3장 (이미지 하네스 3D 256, #1550): 끝나면 바로 · 작게 자주 · 칭찬
  static const rewardWhyRightAway = '$_images/reward_why_right_away.png';
  static const rewardWhySmallOften = '$_images/reward_why_small_often.png';
  static const rewardWhyPraise = '$_images/reward_why_praise.png';

  /// 일과 카드 생성 실패 화면의 루미 (빈 카드를 들고 고개를 기울임, 투명 배경).
  static const cardCreationFailedLumi = '$_images/card_creation_failed_lumi.png';

  /// 강제 업데이트 안내 카드의 루미 + 다운로드 화살표 (1536×1024, 투명 배경).
  static const updateLumi = '$_images/update_lumi.png';

  /// 업데이트 권유 안내의 루미 (윙크하며 손 흔듦, 768×768, 투명 배경).
  static const updateSuggestionLumi = '$_images/update_suggestion_lumi.png';

  /// 점검 안내 카드의 루미 + 톱니바퀴·렌치 (1536×1024, 투명 배경).
  static const maintenanceLumi = '$_images/maintenance_lumi.png';

  /// 보호자 프로필 자리 루미 얼굴 아이콘 (투명 배경 정사각형 PNG)
  static const guardianProfileLumi = '$_images/guardian_profile_lumi.png';

  /// 홈 머리 줄의 종 아이콘 (Figma `alarm` 1724:7739, 24×24). 색과 안 읽음 원은 코드에서 입힌다
  static const notificationBell = 'assets/icon/notification/notification_bell.svg';

  /// 알림 목록이 비었을 때의 루미 (400×400, 투명 배경)
  static const notificationsEmptyLumi = '$_images/notifications_empty_lumi.png';

  /// 홈 안내 카드 타일 그림 4종: 종(알림 꺼짐), 달력과 종이비행기(자동 보내기), 사진 액자(이야기 올리기), 크레용과 빈 카드(일과 더 만들기). 192×192, 투명 배경
  static const homeNoticeBell = '$_images/home_notice_bell.png';
  static const homeNoticeAutoSend = '$_images/home_notice_auto_send.png';
  static const homeNoticeTalkShare = '$_images/home_notice_talk_share.png';
  static const homeNoticeCreateMore = '$_images/home_notice_create_more.png';

  /// 그림 방식 선택의 `만화 그림` 예시: 서버 카드 그림 인물(만화 아이)이 이 닦는 장면 (280×280, #1258)
  static const imageStyleCartoon = '$_images/image_style_cartoon.webp';

  /// 온보딩 예시 분류 아이콘 4개 (192×192 투명 WebP, 이미지 하네스 3D 결, #1285)
  static const exampleCategoryMorning = '$_images/example_category_morning.webp';
  static const exampleCategorySchool = '$_images/example_category_school.webp';
  static const exampleCategoryChores = '$_images/example_category_chores.webp';
  static const exampleCategoryOutside = '$_images/example_category_outside.webp';

  /// 그림 방식 선택의 `실사` 예시 (레고 블록 사진, 70×70). Figma `1274:10043`.
  static const imageStyleRealistic = '$_images/image_style_realistic.png';

  /// 그림 방식 선택의 `그림 기호`·`이모지 그림` 예시. 그 방식의 카드에 실제로 들어가는 그림을 같은 장면(이 닦기)으로 보여 준다.
  static final imageStyleSymbol = pictogram('brush_teeth_,_to');
  static final imageStyleEmoji = emoji('emoji_toothbrush');

  // --- 요금제 화면 (#1189 시안 A) ---

  /// 머리 비교 Free 카드: 이모지 그림 방식 카드에 실제로 들어가는 그림 (그림 방식 예시와 같은 장면)
  static final planHeroFreePicture = imageStyleEmoji;

  /// 머리 비교 Pro 카드: 만화 그림 방식 예시와 같은 그림 (Pro 카드에 실제로 나오는 만화 아이)
  static const planHeroProPicture = imageStyleCartoon;

  /// 혜택 묶음 아이콘 4개 (Twemoji): 더 예쁜 카드 🎨 · 일과가 알아서 준비돼요 🗓️ · 한 주를 한눈에 📋 · 넉넉하게, 광고 없이 ✨
  static final planBenefitIconCards = emoji('emoji_artist_palette');
  static final planBenefitIconRoutines = emoji('emoji_spiral_calendar');
  static final planBenefitIconWeek = emoji('emoji_clipboard');
  static final planBenefitIconExtra = emoji('emoji_sparkles');

  /// 내 정보 내 요금제 카드 제목 끝 이모지 (Twemoji): Pro 🎉 · Pro 선물 🎁
  static final myPlanProEmoji = emoji('emoji_party_popper');
  static final myPlanGiftEmoji = emoji('emoji_wrapped_gift');

  /// 내 정보 Pro 카드 그림: 왕관 쓴 루미 (384×384, 투명)
  static const myPlanProLumi = '$_images/my_plan_pro_lumi.png';

  // --- 시작 화면 (Figma `시작` 238:1808) ---

  /// 이룸 로고 (164×60). Cloudsofa_namgim 폰트 대신 이 SVG를 쓴다.
  static const logo = '$_images/logo_elum.svg';

  /// 병아리 몸통 (393×439). 둥근 형태 + 방사형 그라데이션이 SVG에 포함되어 있다.
  /// 직접 그리지 않고 이 파일을 그대로 쓴다.
  /// 병아리 몸통 (Figma `726:4743` — 393×439).
  ///
  /// **PNG다.** 방사형 그라데이션에 `gradientTransform` 행렬이 걸려 있어
  /// 렌더러가 그대로 그리지 못한다 — 아래쪽 민트가 훨씬 옅게 나와 몸이
  /// 33 짧아 보였다. 필터를 버리는 것과 같은 부류다.
  static const splashChickBody = '$_images/splash_chick_body.png';

  /// 병아리 몸통 — **안드로이드 시안 전용** (Figma `1022:4386` — 393×481.5).
  ///
  /// iOS 것(439)보다 **43 크다.** 같은 그림을 늘려 쓰면 방사형 그라데이션이
  /// 세로로 늘어나 민트가 아래로 밀린다 — 그래서 따로 받았다.
  static const splashChickBodyAos = '$_images/splash_chick_body_aos.png';

  /// 새싹 줄기 (113×111) — iOS 시안(`726:4742`). 구슬이 **왼쪽** 끝에 달린다.
  static const splashHill = '$_images/splash_hill.svg';

  /// 새싹 줄기 — **안드로이드 시안 전용** (Figma `1022:4385` — 113×111).
  ///
  /// [splashHill]의 **거울상이다.** 병아리가 앞을 보는 배치라 줄기가 반대로
  /// 휘고 구슬이 오른쪽 끝에 달린다. 좌우 반전으로는 만들 수 없어 따로 받았다.
  static const splashHillAos = '$_images/splash_hill_aos.svg';

  /// 반짝이는 별 (36×34 영역)
  /// 새싹 줄기 끝 청록 구슬 (Figma `726:4744` — 본체 36×34 + 둘레 빛 blur 30).
  ///
  /// **PNG다.** 빛이 SVG `<filter>`라 렌더러가 통째로 버린다. 상자는 96×94이고
  /// 본체가 그 안 (30, 30)에 있다 — 본체를 시안 자리(67, 340)에 두려면
  /// 상자를 (37, 310)에 놓는다.
  static const splashOrb = '$_images/splash_orb.png';

  /// 병아리 **눈** (각 30×32) — **안드로이드 시안에만 있다.**
  ///
  /// iOS 시안(`726:4942`)에는 벡터가 셋뿐이다 — 줄기·몸통·구슬. 병아리가
  /// **뒤를 돌아본** 모습이라 얼굴이 없고 새싹도 반대쪽으로 갔다.
  /// 안드로이드 시안(`1022:4333`)은 앞을 보고 얼굴이 있다.
  ///
  /// 파일은 두 시안이 **똑같다**(md5 일치). 자리만 다르다 — 안드로이드는 `y=530`
  /// 이고 이전 시안은 573이다. 그리는 조건과 자리는 `LoginSceneLayout`이 정한다.
  static const splashCharLeft = '$_images/splash_char_left.svg';
  static const splashCharRight = '$_images/splash_char_right.svg';

  /// 병아리 **부리** (45×25). 눈 바로 아래. [splashCharLeft] 참조.
  static const splashCenter = '$_images/splash_center.svg';

  /// 이룸이 카드의 **체크 표시** (Figma `993:4331` — 48×35.76).
  ///
  /// `Icons.check_rounded`를 쓰고 있었는데 획이 훨씬 가늘다. 시안과 나란히 놓고
  /// 진한 픽셀을 세면 607 대 212였다. 색은 상태에 따라 바뀌므로 덧칠한다.
  static const childCheckMark = '$_images/child_check_mark.svg';

  /// 일과 시트 행의 **순서 바꾸기 손잡이** (Figma `963:4240` 순서변경 — 18×18).
  ///
  /// `Icons.drag_handle`을 쓰고 있었는데 그건 **줄이 둘**이다. 시안은 셋이고
  /// 색도 `#CACACA`로 더 진하다. 나란히 놓고 보기 전에는 안 드러났다.
  static const sheetReorderHandle = '$_images/sheet_reorder_handle.svg';

  // --- 홈 일과 목록 (Figma 356:4688 / 356:5079 / 343:4543 / 364:8219) ---

  /// 일과 접기/펼치기 화살표 (24×24). Figma `fi-br-angle-small-up`(356:4862).
  /// 원본이 아래 방향이다 — 펼침 상태에서는 180° 돌려 위를 향하게 한다.
  /// 아이 홈에서는 90° 돌려 `>`로 쓴다.
  static const iconAngleSmall = '$_images/icon_angle_small_up.svg';

  // --- 코치마크 (시안 1291:10801) ---

  /// 말풍선 위 점선 화살표 (12×31, 흰색). 시안 1291:10730 — 아래를 가리킨다.
  static const coachArrow = '$_images/coach_arrow.svg';

  /// 코치마크 닫기 ✕ (40×40 안에 20×20). 시안 1291:10802.
  static const coachClose = '$_images/coach_close.svg';

  /// 일과를 밀었을 때 나오는 삭제 아이콘 (24×24, 흰색). Figma `fi-br-trash`(384:3479).
  static const iconTrash = '$_images/icon_trash.svg';

  /// 같은 자리의 수정 아이콘 (24×24, 흰색). Figma `fi-br-pencil`(931:4364).
  static const iconPencil = '$_images/icon_pencil.svg';

  // --- 카드확인 도구 버튼·순서 변경 (시안 1173:5541 / 1197:5798) ---

  /// `카드 순서 변경` 버튼 아이콘 (16×16, 시안 1173:5577).
  static const iconInterlining = '$_images/icon_interlining.svg';

  /// 수정 연필 (16×16, 시안 931:4421). 도구 버튼에서는 원색, 보상 줄에서는 민트로 칠한다.
  static const iconPencilEdit = '$_images/icon_pencil_edit.svg';

  /// `카드 추가` 버튼 아이콘 (16×16, 시안 204:908).
  static const iconPlus = '$_images/icon_plus.svg';

  /// 순서 변경 모드의 닫기 ✕ (40×40 안에 20×20, 시안 1197:5917).
  static const iconClose = '$_images/icon_close.svg';

  /// 카드확인 머리의 회색 반짝임 (18×22, 시안 1173:5593).
  /// [iconSparklesLarge]는 30×36 이라 이 자리에 맞지 않는다.
  static const iconSparklesHead = '$_images/icon_sparkles_head.svg';

  /// `지난 일과` 섹션 제목 아이콘 (18×18). Figma `fi-br-time-forward`(931:3867).
  static const iconTimePast = '$_images/icon_time_past.svg';

  /// `오늘 일과` 섹션 제목 아이콘 (18×18). Figma `오늘일과`(931:3880).
  /// 색은 섹션 라벨과 같은 회색(#74757D)
  static const iconTodayRoutine = '$_images/icon_today_routine.svg';

  /// 홈 우상단 설정 톱니 (24×24). Figma `설정`(781:5992).
  ///
  /// **Material 아이콘으로 대신하지 않는다.** 시안의 톱니는 날이 8개고
  /// 가운데 구멍이 크다 — Material `settings_outlined`와 모양이 다르다.
  static const iconSettings = '$_images/icon_settings.svg';

  /// 이야기 카드 도움돼요 숫자 앞 (10×10 #CACACA). Figma `fi-br-thumbs-up`(1783:6318).
  /// 댓글 숫자 앞은 [navComment] 를 같은 크기·색으로 줄여 쓴다 (같은 `fi-br-comment`)
  static const iconThumbsUp = '$_images/icon_thumbs_up.svg';

  /// 이야기 카드 가져간 수 앞 · 일과 상세 받기 버튼 (10×10 #CACACA). Figma `fi-br-download`(1783:6306).
  static const iconDownload = '$_images/icon_download.svg';

  /// 이야기 상세 머리 줄 공유하기 (20×20 #74757D). Figma `fi-br-upload`(1877:9863).
  static const iconShare = '$_images/icon_share.svg';

  /// 이야기 상세 카드 수 칩 (10×10). Figma `fi-br-playing-cards`(1813:7668).
  static const iconPlayingCards = '$_images/icon_playing_cards.svg';

  /// 이야기 상세 보기 전환 칩: 한 눈에 보기 격자 (12×12, 시안 1813:7717 을 단순 사각형으로 다시 그림)
  static const iconViewGrid = '$_images/icon_view_grid.svg';

  /// 이야기 상세 보기 전환 칩: 크게 보기 겹친 카드 (10×12, 시안 1813:7839).
  /// 앞 카드 속이 바탕색(#F7F2EF)이라 색을 덧칠하지 않는다
  static const iconViewLarge = '$_images/icon_view_large.svg';

  /// 이야기 ⋯ 더보기 (글 머리 · 댓글). 시안 세트 `fi-br-menu-dots` — Figma 파일에 없어
  /// Flaticon UIcons Bold Rounded 3.3.1 글꼴에서 같은 글리프를 꺼냄 (#948)
  static const iconMenuDots = '$_images/icon_menu_dots.svg';

  /// 이야기 메뉴 신고하기. `fi-br-flag` (꺼낸 경로는 [iconMenuDots] 와 같다)
  static const iconFlag = '$_images/icon_flag.svg';

  /// 이야기 메뉴 이 보호자 글 숨기기. `fi-br-eye-crossed` (꺼낸 경로는 [iconMenuDots] 와 같다)
  static const iconEyeCrossed = '$_images/icon_eye_crossed.svg';

  /// 내 정보 가입일 달력 (20×20 #CACACA). Figma `fi-br-calendar`(1759:9582).
  static const iconCalendar = '$_images/icon_calendar.svg';

  /// 기기 알림 꺼짐 띠의 종+사선 (22×20 #74757D). Figma `1732:8559`.
  static const iconNotificationOff = '$_images/icon_notification_off.svg';

  /// 알림 줄 종류 아이콘 3개 (16×16, 흰색). Figma `1724:8346` 의 체크 · 종이비행기 · 사람 더하기.
  static const iconNotificationCheck = '$_images/icon_notification_check.svg';
  static const iconNotificationPaperPlane = '$_images/icon_notification_paper_plane.svg';
  static const iconNotificationUserAdd = '$_images/icon_notification_user_add.svg';

  /// 시안 세트(`fi-br-*`)인데 Figma 파일에 없는 아이콘. Flaticon UIcons Bold Rounded 3.3.1 글꼴에서
  /// 같은 글리프를 꺼냄 (24×24 · 남색, 쓰는 곳에서 colorFilter 로 칠한다). 꺼내는 법: docs/design-language.md §10
  static const iconCamera = '$_images/icon_camera.svg';
  static const iconPicture = '$_images/icon_picture.svg';
  static const iconRefresh = '$_images/icon_refresh.svg';
  static const iconFolder = '$_images/icon_folder.svg';
  static const iconFolderAdd = '$_images/icon_folder_add.svg';
  static const iconFolderMinus = '$_images/icon_folder_minus.svg';
  // 보호자 목소리 녹음 칸: 녹음 시작, 녹음 멈춤, 미리 듣기 (fi-br-microphone · stop · play)
  static const iconMicrophone = '$_images/icon_microphone.svg';
  static const iconStop = '$_images/icon_stop.svg';
  static const iconPlay = '$_images/icon_play.svg';
  static const iconCopy = '$_images/icon_copy.svg';
  static const iconEnvelope = '$_images/icon_envelope.svg';
  static const iconBook = '$_images/icon_book.svg';
  static const iconBell = '$_images/icon_bell.svg';
  static const iconBellSlash = '$_images/icon_bell_slash.svg';
  static const iconMinusSmall = '$_images/icon_minus_small.svg';
  static const iconComment = '$_images/icon_comment.svg';
  static const iconComments = '$_images/icon_comments.svg';
  static const iconCoins = '$_images/icon_coins.svg';
  static const iconPaperPlane = '$_images/icon_paper_plane.svg';

  /// 일과 만들기 `예시 일과 둘러보기` 아이콘: 겹친 그림 카드 3장 (128×128 투명 WebP, 이미지 하네스 3D 결, #1287)
  static const routineTemplateCards = '$_images/routine_template_cards.webp';

  /// 아이 홈 상단 별 배지 (50×48). Figma 364:8531 `Group 44`.
  /// 숫자는 SVG에 없다 — 코드에서 겹쳐 그린다.
  static const starBadge = '$_images/star_badge.svg';

  /// 일과 시트 보상 뱃지 안의 별 (Figma 963:4442, 25×24).
  static const rewardBadgeStar = '$_images/reward_badge_star.svg';

  /// 아이_별 화면 가운데 큰 별. Figma 364:8282 `Group 46` · 실제 264×255.
  ///
  /// **PNG인 이유** ⚠️ — 이 별은 세 겹(후광·그림자·안쪽 하이라이트)으로 되어 있고
  /// 세 겹이 전부 SVG `filter`다. **flutter_svg는 filter를 통째로 버린다**
  /// (`unhandled element <filter/>`). 그러면 맨 뒤의 후광용 반투명 별이 흐려지지
  /// 않고 그대로 깔려, 별 둘레에 탁한 올리브색 띠가 생긴다 — 시안의 흰빛 도는
  /// 얇은 테두리와 전혀 다르게 보인다. 필터가 구워진 PNG를 쓴다.
  ///
  /// Figma가 알려주는 배치 크기(299×299)는 **필터까지 포함한 상자**라 실제
  /// 그림보다 크다. 에셋을 늘리지 말고 원본 크기 그대로 놓는다.
  static const starBig = '$_images/star_big.png';

  /// 아이_별 화면 주변 작은 별 7개. Figma 364:8227~8228 `Star 4~10`.
  /// index는 1부터 — Figma 배치 좌표와 함께 쓴다.
  ///
  /// 큰 별과 같은 이유로 PNG다. **투명도가 이미 구워져 있다** — 시안이 0.3으로
  /// 둔 별은 알파가 76으로 나온다. 위에 `Opacity`를 한 번 더 씌우면 두 번
  /// 곱해져 시안보다 옅어진다.
  static String starDeco(int index) => '$_images/star_deco_$index.png';

  /// 보상 화면 큰 별 옆에 뜨는 작은 별 둘 (Figma `334:4293` 초록 · `334:4294` 보라).
  ///
  /// **별 모으기 화면의 `starDeco`와 다른 노드다.** 그쪽 초록별은 40%만 불투명해
  /// 어두운 보상 배경에 올리면 시커멓게 죽는다. 실제로 그걸 돌려 쓰고 있었다.
  /// 후광(`boxShadow 0 0 10px`)이 구워진 PNG라 렌더러가 버리지 않는다.
  static const rewardStarGreen = '$_images/reward_star_green.png';
  static const rewardStarPurple = '$_images/reward_star_purple.png';

  /// 일과완료 화면 (Figma `1274:9831`).
  ///
  /// 캐릭터와 별은 후광·그라디언트가 구워진 PNG다 — SVG 필터는 렌더러가 버린다.
  /// 별의 투명도(초록 50%, 분홍 30%)도 그림에 구워져 있어 코드에서 또 주지 않는다.
  static const routineDoneLumi = '$_images/routine_done_lumi.png';

  /// 행동카드를 든 루미 (512, 투명). ABA 소개 화면 그림 (#1277)
  static const abaIntroLumi = '$_images/aba_intro_lumi.png';
  static const routineDoneStarGreen = '$_images/routine_done_star_green.png';
  static const routineDoneStarOrange = '$_images/routine_done_star_orange.png';
  static const routineDoneStarRed = '$_images/routine_done_star_red.png';
  static const routineDoneStarPink = '$_images/routine_done_star_pink.png';
  static const routineDoneStarPurple = '$_images/routine_done_star_purple.png';

  /// ABA 소개 원리 칸 그림 4장 (256, 투명 · 소개 사이트 그림과 같은 원본)
  static const abaTileSteps = '$_images/aba_tile_steps.png';
  static const abaTileShow = '$_images/aba_tile_show.png';
  static const abaTileHelp = '$_images/aba_tile_help.png';
  static const abaTileReward = '$_images/aba_tile_reward.png';

  // --- 3D 그림 세트 (#1407, 이미지 하네스 docs/image-harness · 루미 규칙) ---
  // 빈 상태 6 · 축하 4: 512×512 투명 PNG / 기능 아이콘 12: 256×256 투명 PNG
  // 쓰는 곳: ElumInfoCard · ElumHighlight · AppCelebration (화면 적용은 개편 단계 1~5)
  static const emptyStateNoRoutines = '$_images/empty_state_no_routines.png';
  static const emptyStateNotLinked = '$_images/empty_state_not_linked.png';
  static const emptyStateReportWeek = '$_images/empty_state_report_week.png';
  static const emptyStateNoNotifications = '$_images/empty_state_no_notifications.png';
  static const emptyStateError = '$_images/empty_state_error.png';
  static const emptyStateOffline = '$_images/empty_state_offline.png';
  static const celebrationFirstRoutine = '$_images/celebration_first_routine.png';
  static const celebrationSentToDevice = '$_images/celebration_sent_to_device.png';
  static const celebrationElumiCompleted = '$_images/celebration_elumi_completed.png';
  static const celebrationStreak = '$_images/celebration_streak.png';
  static const featureIconSchedule = '$_images/feature_icon_schedule.png';
  static const featureIconNotification = '$_images/feature_icon_notification.png';
  static const featureIconReward = '$_images/feature_icon_reward.png';
  static const featureIconWeeklyReport = '$_images/feature_icon_weekly_report.png';
  static const featureIconGuide = '$_images/feature_icon_guide.png';
  static const featureIconLinkDevice = '$_images/feature_icon_link_device.png';
  static const featureIconStreak = '$_images/feature_icon_streak.png';
  static const featureIconStar = '$_images/feature_icon_star.png';
  static const featureIconCalendar = '$_images/feature_icon_calendar.png';
  static const featureIconLockScreen = '$_images/feature_icon_lock_screen.png';
  static const featureIconAdPlay = '$_images/feature_icon_ad_play.png';
  static const featureIconHelp = '$_images/feature_icon_help.png';
  static const featureIconFeedbackResolved = '$_images/feature_icon_feedback_resolved.png';

  // 설정·내 정보 줄 3D 그림 (#1463): 256×256 투명 PNG, 한 묶음 안 모든 줄이 그림을 씀
  static const featureIconPin = '$_images/feature_icon_pin.png';
  static const featureIconImageStyle = '$_images/feature_icon_image_style.png';
  static const featureIconAiMemory = '$_images/feature_icon_ai_memory.png';
  static const featureIconVibration = '$_images/feature_icon_vibration.png';
  static const featureIconPraiseSound = '$_images/feature_icon_praise_sound.png';
  static const featureIconScreenAwake = '$_images/feature_icon_screen_awake.png';
  static const featureIconDocument = '$_images/feature_icon_document.png';
  static const featureIconFeedback = '$_images/feature_icon_feedback.png';
  static const featureIconLicense = '$_images/feature_icon_license.png';
  static const featureIconAppInfo = '$_images/feature_icon_app_info.png';
  static const featureIconLogout = '$_images/feature_icon_logout.png';
  static const featureIconPeople = '$_images/feature_icon_people.png';
  static const featureIconDraft = '$_images/feature_icon_draft.png';
  static const featureIconHidden = '$_images/feature_icon_hidden.png';
  static const featureIconSwitchElumi = '$_images/feature_icon_switch_elumi.png';
  static const featureIconName = '$_images/feature_icon_name.png';
  static const featureIconCharacter = '$_images/feature_icon_character.png';

  /// 세트 목록 (개발자 도구 그림 미리 보기가 차례로 펼침)
  static const emptyStateIllustrations = [emptyStateNoRoutines, emptyStateNotLinked, emptyStateReportWeek, emptyStateNoNotifications, emptyStateError, emptyStateOffline];
  static const celebrationIllustrations = [celebrationFirstRoutine, celebrationSentToDevice, celebrationElumiCompleted, celebrationStreak];
  static const featureIcons = [
    featureIconSchedule, featureIconNotification, featureIconReward, featureIconWeeklyReport, featureIconGuide, featureIconLinkDevice,
    featureIconStreak, featureIconStar, featureIconCalendar, featureIconLockScreen, featureIconAdPlay, featureIconHelp,
    featureIconFeedbackResolved, featureIconPin, featureIconImageStyle, featureIconAiMemory,
    featureIconVibration, featureIconPraiseSound, featureIconScreenAwake, featureIconDocument, featureIconFeedback,
    featureIconLicense, featureIconAppInfo, featureIconLogout, featureIconPeople, featureIconDraft, featureIconHidden,
    featureIconSwitchElumi, featureIconName, featureIconCharacter,
  ];
}
