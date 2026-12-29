import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 로컬 저장소.
///
/// 인터페이스로 두는 이유: 테스트에서 SharedPreferences(플랫폼 채널)를 타지 않고
/// 메모리 구현으로 바꿔 끼우기 위함이다.
///
/// 보호자가 입력한 일과 원문은 어디에도 저장하지 않는다 (docs 원칙 5번).
/// 저장되는 것은 온보딩 결과 4개(호칭·목표·캐릭터·PIN)뿐이다.
abstract interface class LocalStorage {
  /// 로컬 프로필·진행 큐의 소유자다. 권한 판정은 서버 인증이 담당한다.
  String? get accountMemberId;
  Future<void> setAccountMemberId(String id);

  String? get nickname;
  Future<void> setNickname(String v);

  /// 마지막으로 성공한 로그인 수단(kakao·naver·google·apple).
  ///
  /// 소셜 로그인이 넷이면 사용자는 자기가 뭘 썼는지 잊는다. 다른 것으로 들어오면
  /// **별개 계정이 생겨** "내 아이 정보가 사라졌다"가 된다. 지난 수단을 표시해
  /// 이를 막는다. 민감한 값이 아니라 일반 저장소에 둔다.
  String? get lastLoginProvider;
  Future<void> setLastLoginProvider(String v);

  /// 지난 로그인 수단 지우기 (회원탈퇴 뒤 `최근 로그인` 배지가 지운 계정을 가리키지 않게, #1303)
  Future<void> clearLastLoginProvider();

  List<String> get goals;
  Future<void> setGoals(List<String> v);

  /// 아직 서버에 만들지 못한 온보딩 예시 분류 (`RoutineExampleCategory.apiValue`, #803).
  /// 비어 있으면 만들 것 없음. 홈 진입 시 생성 요청 후 비운다.
  List<String> get pendingExampleCategories;
  Future<void> setPendingExampleCategories(List<String> v);

  /// 예시를 넣을 이룸이 id — 온보딩을 마친 순간 선택된 이룸이. 선택이 바뀌면 보내지 않는다
  String? get pendingExampleProfileId;
  Future<void> setPendingExampleProfileId(String? v);

  /// 예시 생성 실패 횟수. 2번째 실패면 대기 분류를 비운다 (무한 재시도 방지)
  int get exampleSeedAttempts;
  Future<void> setExampleSeedAttempts(int v);

  String? get character;
  Future<void> setCharacter(String v);

  /// 카드 그림 방식 (`ImageStyle.apiValue`). 고른 적이 없으면 null —
  /// 기존 설치 앱을 올렸을 때가 그렇고, 읽는 쪽이 만화로 처리한다.
  ///
  /// `character`와 같은 이유로 enum 이 아니라 문자열이다 (core 가 feature 를 모른다).
  String? get imageStyle;
  Future<void> setImageStyle(String v);

  bool get isOnboardingCompleted;
  Future<void> setOnboardingCompleted(bool v);

  /// 보호자가 지금 보고 있는 이룸이 id.
  ///
  /// 모든 요청에 `X-Profile-Id` 로 실린다. 비어 있으면 서버가 "가장 먼저 합류한 이룸이"를
  /// 쓴다. **이 로그인 세션에만 속한다** — 다른 계정으로 들어왔을 때 남아 있으면 서버가
  /// 403 을 주므로 로그아웃·새 계정 정리가 함께 지운다.
  String? get selectedProfileId;
  Future<void> setSelectedProfileId(String v);
  Future<void> clearSelectedProfileId();

  /// 마지막으로 받은 가족 시간대 id (서버에 닿기 전의 "오늘" 계산용, #1744)
  String? get familyTimeZoneId;
  Future<void> setFamilyTimeZoneId(String v);

  /// 이 휴대폰이 이룸이(당사자) 것인가.
  ///
  /// 연결 암호로 붙은 휴대폰에는 로그인할 계정이 없다. 세션이 끊겼을 때
  /// 보호자 로그인 화면으로 보내면 누를 것이 하나도 없는 막다른 길이 된다.
  bool get isElumiDevice;

  Future<void> setElumiDevice(bool v);

  /// 이 이룸이 휴대폰의 연결이 **밖에서 끊겼다** — 보호자가 끊었거나 세션이 끝났다.
  ///
  /// 연결 암호 넣기 화면이 `연결이 끊어졌어요`를 말하는 근거다. 앱이 꺼져 있는 사이에 끊겨도
  /// 다음에 열 때 알 수 있어야 해서 저장한다. 스스로 끊은 것(로그아웃)에는 세우지 않고,
  /// 새로 연결에 성공하면 내린다.
  bool get isElumiLinkLost;

  Future<void> setElumiLinkLost(bool v);

  /// 약관 동의 뒤에 고른 역할 (`AppRole.storageValue`).
  ///
  /// enum이 아니라 문자열로 주고받는다 — core가 feature의 `AppRole`을 알면
  /// 의존 방향이 뒤집힌다 (`character`도 같은 이유로 문자열이다).
  ///
  /// ⚠️ [isElumiDevice]와 다르다. 역할은 **고른 순간** 정해지고, 이룸이 휴대폰
  /// 여부는 **연결에 성공한 순간** 정해진다. 둘을 같이 세우면 역할만 고르고
  /// 연결 전인 사람이 라우터 가드에 붙잡혀 뒤로 갈 수 없게 된다.
  String? get selectedRole;

  Future<void> setSelectedRole(String v);

  Future<void> clearSelectedRole();

  /// 보호자 휴대폰이 마지막에 **이룸이 화면**에 있었는가.
  ///
  /// 한 휴대폰을 보호자와 이룸이가 같이 쓰면, 보호자가 이룸이 화면으로 넘겨 준 뒤 휴대폰을
  /// 껐다 켜도 이룸이 화면이어야 한다. 이 값이 없으면 시작 화면이 매번 보호자 홈을 열어
  /// 이룸이가 암호 없이 보호자 화면을 보게 된다.
  ///
  /// ⚠️ [isElumiDevice]와 다르다. 그쪽은 연결로 붙은 **이룸이 전용 휴대폰**이고,
  /// 이 값은 보호자 휴대폰이 지금 어느 화면을 띄우고 있는지다.
  bool get resumeOnElumiScreen;

  Future<void> setResumeOnElumiScreen(bool v);

  Future<void> setPin(String v);
  Future<bool> hasPin();
  Future<bool> verifyPin(String pin);

  /// 이 휴대폰의 비밀암호를 지움 (잊었을 때 다시 로그인이 성공한 뒤)
  Future<void> clearPin();

  // --- 인증 ---
  // Figma에 로그인 화면이 없어 아이 이름을 아이디로 쓴다.
  // 자격증명은 nickname + 고정 비밀번호에서 나오므로 따로 보관하지 않는다.
  // 원문(rawInputText)은 여전히 저장하지 않는다 (docs 원칙 5번).

  /// 서버 accessToken. 만료(1시간)되면 재발급해 덮어쓴다.
  String? get accessToken;
  Future<void> setAccessToken(String v);

  /// 토큰을 지운다. 로그아웃·계정 전환에 쓴다.
  Future<void> clearAccessToken();

  // --- 아동 카드 진행 (오프라인 퍼스트) ---
  // 일과별 완료·보상 기록과 서버 반영 대기열, 오늘 일과 캐시.
  // JSON 문자열로만 주고받는다 — core가 feature 모델(RoutineProgressRecord)을
  // 알면 의존 방향이 뒤집힌다. 직렬화는 feature 쪽 ProgressStore가 한다.

  String? getRoutineProgressJson(String routineId);
  Future<void> setRoutineProgressJson(String routineId, String json);
  Future<void> removeRoutineProgress(String routineId);

  /// 서버 반영이 아직 안 끝난 일과 id 목록.
  List<String> get pendingSyncRoutineIds;
  Future<void> setPendingSyncRoutineIds(List<String> ids);

  /// 마지막으로 성공한 `/api/routines/today` 응답. 오프라인에서 목록을 띄우는 데 쓴다.
  ///
  /// 받은 회원([accountMemberId])에 묶음: 지금 회원과 다르면 읽기는 null, 쓰기는 건너뜀.
  String? get cachedTodayRoutinesJson;

  /// [ownerMemberId]: 요청을 보낸 시점의 [accountMemberId] (응답 사이 계정이 바뀌면 버리려고)
  Future<void> setCachedTodayRoutinesJson(
    String json, {
    required String? ownerMemberId,
  });

  /// 오늘 일과 캐시만 지운다. 이룸이를 바꿀 때 쓴다 (E44).
  ///
  /// 오프라인이면 이 캐시를 보여 주는데, 바꾸기 전 이룸이의 일과가 남아 있으면
  /// 다른 이룸이의 일과가 이 이룸이 것처럼 뜬다.
  Future<void> clearCachedTodayRoutines();

  /// 마지막으로 서버에서 받은 약관 전문.
  ///
  /// 약관은 서버가 원본을 들고 있지만 **서버를 못 봐도 읽을 수 있어야 한다** —
  /// 읽을 수 없는 상태에서 받은 동의는 고지로 성립하지 않는다. 그래서 받은 것을
  /// 여기 담아 두고, 이것도 없으면 앱에 박힌 기본값으로 떨어진다.
  String? get cachedConsentJson;
  Future<void> setCachedConsentJson(String json);

  /// 마지막으로 서버에서 받은 대기·연출 시간값 (`ClientTuning`).
  ///
  /// 앱이 뜰 때 서버에 닿기 전 첫 요청부터 이 값으로 돈다. 없으면 코드 기본값이다.
  String? get cachedClientTuningJson;
  Future<void> setCachedClientTuningJson(String json);

  /// 마지막으로 서버에서 받은 Pro 판매 여부 (`/api/app/status` 의 `sales`, #1132). 받은 적 없으면 null
  ///
  /// 로그아웃해도 지우지 않음 (계정이 아니라 이 기기의 서버 설정)
  bool? get isCachedStoreSellingOpen;
  Future<void> setCachedStoreSellingOpen(bool isOpen);

  // --- 공지 "보지 않기" 기록 ---
  // 공지마다 `{revision, until}` JSON 한 줄. 판단은 feature 쪽 NoticeHideStore 가 한다 —
  // 진행 기록과 같은 이유로 core 는 문자열만 주고받는다.
  //
  // ⚠️ [clearAll]·[clearChildProfile] 이 **지우지 않는다.** 숨김은 계정이 아니라
  // 이 휴대폰에서 이미 본 공지에 대한 것이다. 로그아웃했다 들어왔다고 방금 숨긴
  // 공지가 다시 뜨면 보지 않기를 누른 뜻이 사라진다.

  String? getNoticeHiddenJson(String noticeId);
  Future<void> setNoticeHiddenJson(String noticeId, String json);

  /// 공지 숨김 기록 전부 지우기 (개발자 도구: 숨긴 공지 다시 보기)
  Future<void> clearNoticeHidden();

  /// 알림 권한 안내 시트를 이 휴대폰에서 이미 보여 줬는가 (첫 일과를 보낸 뒤 한 번만).
  ///
  /// 시스템 권한이 휴대폰 단위라 [clearAll] 이 지우지 않는다.
  bool get hasAskedPushPermission;
  Future<void> setHasAskedPushPermission(bool v);

  /// 알림 켜기 안내 시트를 마지막으로 띄운 시각. 없으면 null
  ///
  /// 알림이 꺼진 기기에 7일마다 다시 권하려고 둔다. 기기에 속하고 [clearAll] 이 지우지 않는다
  DateTime? get pushPermissionNudgedAt;
  Future<void> setPushPermissionNudgedAt(DateTime at);

  /// 알림 켜기 안내 화면(온보딩 끝, 이미 가입한 보호자는 업데이트 뒤 한 번)을 이 기기에서 봤는가
  ///
  /// 시스템 권한이 기기 단위라 [clearAll] 이 지우지 않는다
  bool get isPushPermissionIntroSeen;
  Future<void> setPushPermissionIntroSeen(bool isSeen);

  /// 첫 일과 보내기 축하 화면을 이 계정에서 띄웠는가 (두 번째부터는 가벼운 알림만)
  ///
  /// 계정에 속해 [clearAll] 이 지운다
  bool get hasCelebratedFirstSend;
  Future<void> setHasCelebratedFirstSend(bool hasCelebrated);

  /// 연속 기록 축하를 띄운 기록 `{이룸이 id}:{일수}` (같은 이룸이·같은 일수는 한 번만). 계정에 속해 [clearAll] 이 지운다
  Set<String> get celebratedStreakMilestoneKeys;
  Future<void> setCelebratedStreakMilestoneKeys(Set<String> celebratedKeys);

  /// 홈 `크레딧이 조금 남았어요` 카드를 닫은 크레딧 주기 (그 주기의 다음 초기화 시각 ISO-8601). 없으면 null
  ///
  /// 계정에 속하고 [clearAll] 이 지움
  String? get lowCreditNoticeDismissedPeriod;
  Future<void> setLowCreditNoticeDismissedPeriod(String period);

  /// 홈 `자동으로 보내 볼까요?` 카드(#1284)를 처음 보인 날 `yyyy-MM-dd`. 그날만 보이고 다음 날부터 안 보임. 없으면 null
  ///
  /// 계정에 속하고 [clearAll] 이 지움
  String? get homeAutoSendUpsellFirstShownDay;
  Future<void> setHomeAutoSendUpsellFirstShownDay(String day);

  /// 홈 `자동으로 보내 볼까요?` 카드를 닫았거나 눌렀는가 (다시 안 보임). 계정에 속하고 [clearAll] 이 지움
  bool get isHomeAutoSendUpsellClosed;
  Future<void> setHomeAutoSendUpsellClosed(bool isClosed);

  /// 홈에 저절로 보인 권유 카드 기록 `{yyyy-MM-dd}|{종류 이름}` (하루 1개 제한, #1284). 없으면 null
  ///
  /// 계정에 속하고 [clearAll] 이 지움
  String? get homeUpsellShownRecord;
  Future<void> setHomeUpsellShownRecord(String record);

  /// 업데이트 권유를 마지막으로 띄운 기록 `{최신 버전}|{yyyy-MM-dd}`. 없으면 null
  ///
  /// 하루 한 번만 띄우려고 둔다. 기기에 속하고 [clearAll] 이 지우지 않는다
  String? get updateSuggestionShownRecord;
  Future<void> setUpdateSuggestionShownRecord(String record);

  /// 보호자 홈 코치마크를 이 휴대폰에서 이미 봤는가.
  ///
  /// 공지 숨김과 같은 이유로 **계정이 아니라 휴대폰에 속한다.** [clearAll] 이 지우지 않는다 —
  /// 로그아웃했다 들어왔다고 안내를 처음부터 다시 보여 주면 귀찮기만 하다.
  bool get isHomeCoachSeen;
  Future<void> setHomeCoachSeen(bool v);

  /// 보호자 홈 「다음에 할 일」 기기 연결 권유를 닫았는가 (기기 범위, [clearAll] 이 지우지 않음, #1435)
  bool get isLinkDeviceSuggestionDismissed;
  Future<void> setLinkDeviceSuggestionDismissed(bool isDismissed);

  /// 보호자 홈 첫 체험 권유(보내고 하루 지나도 체크 없음)를 닫은 시각. 7일 숨김 (계정 범위, 없으면 null)
  DateTime? get firstTryEncourageDismissedAt;
  Future<void> setFirstTryEncourageDismissedAt(DateTime at);

  /// 스토어 별점 요청: 보호자 홈에서 끝난 일과를 본 날짜들 (yyyy-MM-dd, 기기 범위, #1352)
  List<String> get storeReviewCompletedDays;
  Future<void> setStoreReviewCompletedDays(List<String> days);

  /// 스토어 별점 창을 이 기기에서 이미 띄웠는가 (한 번만 요청)
  bool get hasRequestedStoreReview;
  Future<void> setHasRequestedStoreReview(bool isRequested);

  /// 일과관리 코치마크(누르기·길게 누르기·보낸 뒤 ✓)를 봤는가. 계정이 아니라 기기에 속한다
  bool get isManageCoachSeen;
  Future<void> setManageCoachSeen(bool isSeen);

  /// 일과관리 묶음 코치마크(끌어서 묶기)를 봤는가
  bool get isGroupCoachSeen;
  Future<void> setGroupCoachSeen(bool isSeen);

  /// 카드 검토 코치마크(수정·순서 변경·저장)를 봤는가
  bool get isCardReviewCoachSeen;
  Future<void> setCardReviewCoachSeen(bool isSeen);

  /// 카드 검토 코치마크 예약 단계를 봤는가 (앞 단계를 이미 본 사람에게 이 단계만 한 번)
  bool get isCardReviewScheduleCoachSeen;
  Future<void> setCardReviewScheduleCoachSeen(bool isSeen);

  /// 코치마크(홈·일과관리·묶음·카드 검토·카드 검토 예약 단계)의 본 표시를 지운다. 온보딩을 새로 마친 보호자에게 안내를 다시 보이기
  Future<void> resetCoachMarks();


  /// 이룸이 화면의 카드 진동을 켜 두었는가. **기본은 켜짐**이라 저장된 적이 없으면 true.
  ///
  /// 코치마크와 같은 이유로 **계정이 아니라 휴대폰에 속한다.** [clearAll] 이 지우지 않는다 —
  /// 진동에 예민한 이룸이가 쓰는 휴대폰이 로그아웃 한 번에 다시 울리면 안 된다.
  bool get isChildHapticOn;
  Future<void> setChildHapticOn(bool v);

  /// 이룸이가 카드를 체크할 때 칭찬 소리를 낼지. 진동과 같은 이유로 휴대폰에 속하고 기본은 켜짐 (#777)
  bool get isChildPraiseSoundOn;
  Future<void> setChildPraiseSoundOn(bool v);

  /// 카드를 느리게 읽어 줄지. 칭찬 소리와 같은 이유로 휴대폰에 속하고 기본은 꺼짐(보통 속도)
  bool get isChildSlowReadingOn;
  Future<void> setChildSlowReadingOn(bool v);

  /// 일과 진행(카드) 화면이 떠 있는 동안 기기 화면을 켜 둘지. 진동과 같은 이유로 기기에 속하고 기본은 켜짐 (#970)
  bool get isChildScreenAwakeOn;
  Future<void> setChildScreenAwakeOn(bool v);

  /// 이야기에서 가져온 일과 중 상세를 한 번이라도 연 일과 id. 목록 칸의 `새 일과` 칩을 끄는 근거
  ///
  /// 일과 id 는 계정 안에서만 뜻이 있어 휴대폰에 속하고 [clearAll] 이 지우지 않는다
  List<String> get talkImportedSeenRoutineIds;
  Future<void> setTalkImportedSeenRoutineIds(List<String> routineIds);

  /// 홈 `이야기에 공유해 보기` 링크를 닫은 원본 일과 id. 닫은 일과에는 다시 띄우지 않는다
  ///
  /// 일과 id 는 계정 안에서만 뜻이 있어 휴대폰에 속하고 [clearAll] 이 지우지 않는다
  List<String> get talkShareHintDismissedRoutineIds;
  Future<void> setTalkShareHintDismissedRoutineIds(List<String> routineIds);

  /// 보호자 화면 가이드 팁을 닫은 안내 글 주소 조각(slug) 목록. 닫은 팁은 다시 안 보임
  ///
  /// 이 기기에서 본 안내라 [clearAll] 이 지우지 않는다
  List<String> get dismissedGuideTipSlugs;
  Future<void> setDismissedGuideTipSlugs(List<String> slugs);

  /// 보호자 홈 권유 카드: 종류 이름 > 마지막으로 보인 시각 (같은 종류는 한 달에 한 번까지)
  ///
  /// 일과·계정에 묶인 값이라 [clearAll] 이 지운다
  Map<String, DateTime> get homeSuggestionShownAtByKind;
  Future<void> setHomeSuggestionShownAtByKind(Map<String, DateTime> shownAtByKind);

  /// 보호자 홈 권유 카드를 닫은 기록 `{종류 이름}:{일과 id}` (다시 나오지 않음). [clearAll] 이 지운다
  Set<String> get homeSuggestionDismissedKeys;
  Future<void> setHomeSuggestionDismissedKeys(Set<String> dismissedKeys);

  /// 이야기 상세를 한 눈에 보기로 여는지. 마지막 선택을 기억하고 기본은 한 눈에 보기 (#959, 전체 단계를 먼저 보이게 #1301)
  ///
  /// 보기 취향이라 휴대폰에 속하고 [clearAll] 이 지우지 않는다
  bool get isTalkGridView;
  Future<void> setTalkGridView(bool isGridView);

  /// 일과 알림 설정 JSON (#777). 없으면 null
  ///
  /// 일과 제목이 들어 있어 계정 범위다. 예약과 함께 지워야 하므로 [clearAll] 이 남기고,
  /// 다른 계정이 로그인하면 알림 기능이 예약 취소와 함께 비운다.
  String? get routineRemindersJson;
  Future<void> setRoutineRemindersJson(String json);

  /// 계정 범위 값 전부 지우기: 로그아웃·탈퇴·다른 계정 로그인
  ///
  /// 지우는 키는 `StorageKeys.accountScopedKeys` 분류표 한 곳이 정한다.
  /// 기기 범위(언어·소리·안내 본 기록·서버 설정 캐시)는 남긴다.
  Future<void> clearAll();

  /// 이룸이 기기로 연결된 직후 연결 전 계정 범위 값 지우기
  ///
  /// [clearAll] 과 같은 분류표를 쓰되 남기는 것 4개: 이룸이 기기 표식·연결 끊김 표식·역할(연결이 방금 씀),
  /// 보호자 잠금(이룸이 기기에는 보호자 화면이 없음, 다른 계정 로그인 때 [clearAll] 이 지움)
  Future<void> clearAccountForElumiLink();

  /// 아이 정보만 지운다. 토큰은 건드리지 않는다.
  ///
  /// 새 계정으로 막 로그인한 직후에 쓴다 — 그 계정에는 아직 아이 정보가 없는데
  /// 이전 계정의 이름이 남아 있으면 입력칸에 남의 이름이 미리 채워진다.
  /// [clearAll]은 토큰까지 지워 방금 받은 세션이 날아가므로 여기서는 쓸 수 없다.
  Future<void> clearChildProfile();
}

/// LocalStorage 주입 지점. main에서 초기화된 인스턴스로 override한다.
final localStorageProvider = Provider<LocalStorage>(
  (ref) => throw UnimplementedError('main에서 override해야 한다'),
);
