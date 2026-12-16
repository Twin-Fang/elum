/// 앱 라우트 경로 상수. 문자열을 화면마다 반복해 적지 않는다.
abstract final class Routes {
  static const splash = '/';

  /// 온보딩 맨 앞. 계정이 먼저 생기고 그 안에 당사자 프로필을 만든다.
  static const login = '/login';

  /// 약관 동의. 로그인 직후, 아이 정보를 받기 전에 선다.
  /// 동의 없이는 서비스를 쓸 수 없다.
  static const consent = '/consent';

  /// 약관 동의 뒤 보호자·이룸이가 갈라지는 지점 (명세 §4-3)
  static const roleSelect = '/role';

  /// 이룸 설계 원리(ABA) 소개. 역할 선택에서 보호자를 고른 뒤, 이름 입력 앞에 한 번 선다 (#1277)
  static const onboardingAbaIntro = '/onboarding/aba-intro';

  static const onboardingName = '/onboarding/name';
  static const onboardingExampleCategories = '/onboarding/example-categories';
  static const onboardingCharacter = '/onboarding/character';

  /// 카드 그림 방식. 캐릭터 다음, 비밀암호 앞. 건너뛸 수 있다.
  static const onboardingImageStyle = '/onboarding/image-style';
  static const onboardingPin = '/onboarding/pin';

  /// 이룸이 기기 연결 단계. 비밀암호(초대 합류) 뒤, 알림 켜기 안내 앞. 기기가 이미 붙어 있으면 서지 않음
  static const onboardingLinkDevice = '/onboarding/link-device';


  /// 보호자 하단 바(폰)·옆 메뉴(태블릿) 4칸: 홈 · 일과관리 · 이야기 · 내정보 (#798)
  /// 칸 순서와 아이콘은 `GuardianTab` 한 곳이 정한다.
  static const guardian = '/guardian';

  /// 일과관리 칸. 일과 묶음(#797)이 들어올 자리
  static const guardianManage = '/guardian/manage';

  /// 이야기 칸. 보호자 커뮤니티(#786)가 들어올 자리
  static const guardianTalk = '/guardian/talk';

  /// 이야기 글 상세. 탭 바를 덮는 화면이라 셸 밖에 둔다
  static const guardianTalkPost = '/guardian/talk/posts/:postId';

  /// 이야기 글 상세 경로: `/guardian/talk/posts/{postId}`
  static String guardianTalkPostOf(String postId) =>
      '/guardian/talk/posts/${Uri.encodeComponent(postId)}';

  /// 이야기 올리기 (일과 고르기 > 사진 > 한마디·분류)
  static const guardianTalkShare = '/guardian/talk/share';

  /// 일과를 링크로 보내기 (사진 > 링크 만들기 > 공유 시트). extra 는 [TalkLinkShareRouteArgs]
  static const guardianTalkLinkShare = '/guardian/talk/link';

  /// 이룸 설계 원리(ABA) 소개 다시 보기 (설정 > 약관 및 정보). 온보딩 소개와 같은 내용 (#1277)
  static const guardianAboutElum = '/guardian/about-elum';

  /// 보호자 가이드 목록 (설정 > 약관 및 정보, #1455)
  static const guardianGuides = '/guardian/guides';

  /// 가이드 글 앱 안 읽기: `?slug={GuideTip.slug}`
  static const guardianGuideArticle = '/guardian/guides/article';
  static const guideSlugQuery = 'slug';
  static String guardianGuideArticleOf(String slug) => '$guardianGuideArticle?$guideSlugQuery=$slug';

  /// 오픈소스 라이선스 (설정 > 약관 및 정보)
  static const guardianLicenses = '/guardian/licenses';

  /// 카드 저장하기 (#1073 · #1461). extra 로 Routine 을 넘긴다
  static const guardianCardExport = '/guardian/card-export';

  /// 결제 직전 보호자 암호 확인. 맞으면 true 로 닫힌다 (push 로 연다)
  static const guardianPlanPin = '/guardian/plan/pin';

  /// 약관 목록 (요금제 화면 `이용약관` 링크. 유료 약관 주소가 없을 때)
  static const guardianTerms = '/guardian/terms';

  /// 주간 리포트 (#1074, Pro). 내 정보 바로가기에서 연다
  static const guardianWeeklyReport = '/guardian/weekly-report';

  /// 주간 리포트의 그 주: `/guardian/weekly-report?weekStart=2026-11-02&from=notification`
  /// weekStart null 이면 이번 주. 알림에서 열면 from=notification (Free 에게 판매 판 대신 요약)
  static String guardianWeeklyReportOf(String? weekStart, {bool isFromNotification = false}) {
    final queryParameters = {
      'weekStart': ?weekStart,
      if (isFromNotification) weeklyReportFromQuery: weeklyReportFromNotificationValue,
    };
    return Uri(path: guardianWeeklyReport, queryParameters: queryParameters.isEmpty ? null : queryParameters).toString();
  }

  /// [guardianWeeklyReport] 의 진입 쿼리: `from=notification` 이면 알림에서 들어옴
  static const weeklyReportFromQuery = 'from';
  static const weeklyReportFromNotificationValue = 'notification';

  /// 주간 계획: 요일별 반복 일과 (#782)
  static const guardianWeeklyPlan = '/guardian/weekly-plan';

  /// 숨긴 보호자 목록 (내 정보 > 숨긴 보호자)
  static const guardianTalkBlocks = '/guardian/talk/blocks';

  /// 내가 쓴 글 목록 (내 정보 > 내가 쓴 글)
  static const guardianTalkMine = '/guardian/talk/mine';

  /// 내정보 칸 = 보호자 프로필 (#817). 오른쪽 위 설정 아이콘으로 [guardianSettings] 에 들어간다.
  static const guardianMyInfo = '/guardian/me';

  /// 보호자 설정. 내정보 칸 위에 열리는 화면이고 계정 정리(로그아웃·회원탈퇴)가 여기 있다.
  static const guardianSettings = '/guardian/settings';

  /// 알림·공지사항 화면. 홈 종 아이콘이 연다.
  static const guardianNotifications = '/guardian/notifications';

  /// [guardianNotifications] 의 처음 고를 탭 쿼리: `tab=notice` 면 공지사항 탭 (#660)
  static const notificationsTabQuery = 'tab';
  static const notificationsNoticeTabValue = 'notice';

  /// 알림 화면을 공지사항 탭으로 연다. 내정보 `공지사항` 줄이 연다 (#660)
  static const guardianNotices =
      '$guardianNotifications?$notificationsTabQuery=$notificationsNoticeTabValue';

  /// 알림 설정. 알림 화면 오른쪽 위에서 들어간다.
  static const guardianNotificationSettings =
      '/guardian/settings/notifications';

  /// 임시저장 — 만들다 만 일과.
  static const guardianDrafts = '/guardian/settings/drafts';

  /// 비밀암호 변경. 시안이 없어 온보딩 비밀번호 화면 모양을 쓴다.
  static const guardianPinChange = '/guardian/settings/pin';

  /// 의견 보내기. 시안이 없어 임시 화면이다.
  static const guardianFeedback = '/guardian/settings/feedback';

  /// 이룸이별 AI 메모 (Pro). 시안이 없어 설정 묶음 카드 모양을 따른다.
  static const guardianRoutineMemory = '/guardian/settings/routine-memory';

  /// 크레딧 사용 내역 (Figma `1589:8359`). 설정 크레딧 카드에서 들어온다.
  static const guardianCreditHistory = '/guardian/settings/credit-history';

  /// 내 크레딧: 종류별 잔액 · 구독 안내 · 꾸러미 구매
  static const guardianMyCredit = '/guardian/settings/my-credit';

  /// 함께하는 사람. 시안이 없어 임시 화면이다.
  static const guardianPeople = '/guardian/settings/people';

  /// 초대 코드 만들기. 시안이 없어 임시 화면이다.
  static const guardianInvite = '/guardian/settings/people/invite';

  /// 이룸이 바꾸기. 연결된 이룸이가 둘 이상일 때만 설정에 보인다. 임시 화면이다.
  static const guardianProfileSwitch = '/guardian/settings/profile';

  /// 이룸이 정보 고치기 (이름·캐릭터·그림 방식). 내정보 이룸이 줄의 연필에서 들어온다 (#660)
  /// 어느 이룸이인지는 `?id={profileId}` 로 넘긴다 — [guardianElumiInfoOf]
  static const guardianElumiInfo = '/guardian/settings/elumi';

  /// 이룸이 정보 고치기 경로: `/guardian/settings/elumi?id={profileId}`
  static String guardianElumiInfoOf(String profileId) => Uri(
    path: guardianElumiInfo,
    queryParameters: {'id': profileId},
  ).toString();

  /// [guardianElumiInfo] 의 이룸이 id 쿼리 이름
  static const elumiInfoProfileIdQuery = 'id';

  /// 초대 코드 넣기. **온보딩 아래에 둔 이유** — 새로 가입한 보호자는 이룸이 등록
  /// (온보딩)을 건너뛰고 들어오므로 온보딩을 마치기 전에도 열려야 한다. 이미 쓰는 보호자는
  /// 설정에서 들어온다. 임시 화면이다.
  static const inviteEnter = '/onboarding/invite';

  /// [inviteEnter] 의 진입 쿼리: `from=settings` 이면 설정 계열 머리(가운데 제목 · 뒤로가기 y67)
  static const inviteEnterFromQuery = 'from';
  static const inviteEnterFromSettingsValue = 'settings';

  /// 설정(함께하는 사람)에서 여는 초대 코드 넣기
  static const inviteEnterFromSettings = '$inviteEnter?$inviteEnterFromQuery=$inviteEnterFromSettingsValue';

  /// 이룸이 휴대폰 연결 상태·끊기 (명세 §8-5). 연결된 뒤에만 설정에서 들어온다.
  static const guardianLinkStatus = '/guardian/settings/link-status';
  static const routineInput = '/guardian/routine/input';

  /// DLP 마스킹 + 추가 질문 준비 로딩 (Figma 262:4569).
  /// 경로 이름은 DLP 시절 것을 유지한다 — 마스킹이 이 단계에서 일어나므로
  /// 의미가 어긋나지 않는다.
  static const routineMasking = '/guardian/routine/masking';
  static const routineQuestion = '/guardian/routine/question';

  /// 보상 정하기 — 일과 입력 **바로 다음**이다 (Figma 섹션 `1049:4654`).
  ///
  /// 시안 순서가 입력 → 보상 → 로딩 → 추가질문이다. 카드를 만든 뒤로 미루면
  /// "이미 다 끝났는데 왜 또"가 되므로 카드 생성 **전**이다. 건너뛸 수 있다.
  static const routineReward = '/guardian/routine/reward';

  /// 행동카드 생성 로딩 (Figma 262:4703).
  /// [routineMasking]과 화면은 같고 문구·진행률·다음 목적지가 다르다.
  static const routineGenerating = '/guardian/routine/generating';
  static const routineReview = '/guardian/routine/review';

  /// 첫 일과 보내기 축하 (카드 확인 저장 · 일과관리 보내기). extra 는 [RoutineSentRouteArgs]
  static const guardianRoutineSent = '/guardian/routine-sent';

  /// 이룸이가 끝낸 일과 축하: `?routineId=` (완료 알림이 연다)
  static const guardianRoutineDone = '/guardian/routine-done';

  /// [guardianRoutineDone] 의 일과 id 쿼리 이름
  static const routineDoneRoutineIdQuery = 'routineId';

  /// 끝낸 일과 축하 경로: `/guardian/routine-done?routineId={id}`
  static String guardianRoutineDoneOf(String routineId) => Uri(
    path: guardianRoutineDone,
    queryParameters: {routineDoneRoutineIdQuery: routineId},
  ).toString();

  /// 연결 암호 만들기 (보호자). 온보딩 직후와 설정에서 들어온다.
  static const linkCode = '/guardian/link';

  /// [linkCode] 의 진입 쿼리: `from=onboarding` 이면 `나중에 할게요` 가 있고 끝나면 온보딩을 이어 감
  static const linkCodeFromQuery = 'from';
  static const linkCodeFromOnboardingValue = 'onboarding';

  /// 온보딩 연결 단계에서 여는 연결 암호 화면
  static const linkCodeFromOnboarding = '$linkCode?$linkCodeFromQuery=$linkCodeFromOnboardingValue';

  /// 연결 암호 넣기 (이룸이 휴대폰). **로그인 전에 서는 화면이다.**
  static const linkEnter = '/link/enter';

  static const child = '/child';

  /// 일과 상세 — 카드 페이저 (Figma 309:3548). `extra`로 Routine을 넘긴다.
  static const childRoutineDetail = '/child/routine';

  /// 이룸이 휴대폰 설정 — 보호자 설정과 같은 페이지 모양
  static const childSettings = '/child/settings';

  /// 누적 별 (Figma 364:8219)
  static const childStars = '/child/stars';

  /// 아이 보상 (Figma 309:4055 등 3종 랜덤)
  static const childReward = '/child/reward';

  /// 일과를 다 끝냈을 때 한 번 뜨는 화면. 보상은 `extra`로 온다.
  static const childRoutineDone = '/child/routine-done';

  /// 모드 전환 PIN. `?to=child|guardian`으로 방향을 준다.
  static const modeSwitch = '/mode-switch';

  /// 잠금화면 카드 설정 (Android, 보호자 설정 · 이룸이 설정 공통, 카드 종류는 기기 역할로)
  static const lockScreenSettings = '/lock-screen';

  /// 이룸이 기기 잠금화면 카드 설정 전 보호자 암호 확인 (맞으면 true 로 닫힘, ModeSwitchTarget.lockScreen.name 과 같은 값)
  static const lockScreenGuardianCheck = '$modeSwitch?to=lockScreen';

  /// 이룸이 기기 연결 끊기 전 보호자 확인 (ModeSwitchTarget.disconnectDevice, 맞으면 true 로 닫힘, #1531)
  static const elumiDisconnectGuardianCheck = '$modeSwitch?to=disconnectDevice';
  static const createRoutineGuardianCheck = '$modeSwitch?to=createRoutine';

  /// 초대 코드로 합류한 직후의 비밀암호 만들기 (만든 뒤 온보딩 다음 자리로 이어짐)
  static const guardianPinFromJoinValue = 'join';
  static const guardianPinCreateAfterJoin = '$guardianPinChange?from=$guardianPinFromJoinValue';

  /// 이룸이 기기 설정을 열기 전 보호자 확인 (#1632)
  static const elumiSettingsGuardianCheck = '$modeSwitch?to=elumiSettings';

  /// 비밀암호를 잊어 다시 로그인 (`login?recover=1`, 뒤로가기 있음)
  static const loginRecoverQuery = 'recover';
  static const loginPinRecovery = '$login?$loginRecoverQuery=1';

  /// 잠금화면 카드 미리 보기 (견본 요약)
  static const lockScreenPreview = '/lock-screen/preview';
}

/// [Routes.guardianTalkLinkShare] 의 extra: 보낼 일과 id, 이미 켜진 링크가 있는가
typedef TalkLinkShareRouteArgs = ({String routineId, bool hasActiveLink});

/// [Routes.guardianRoutineSent] 의 extra: 보낸 일과 id (보낸 뒤 AI 메모 확인용, 없으면 null)
typedef RoutineSentRouteArgs = ({String? routineId});
