/// 로컬 저장 키 원본: 키 문자열과 범위 분류(계정 범위·기기 범위)
/// 새 키는 상수를 더하고 분류 목록 중 하나에 넣음 (tool/check_storage_scopes.dart 가 검사)
abstract final class StorageKeys {
  static const accountMemberId = 'accountMemberId';
  static const childNickname = 'childNickname';
  static const lastLoginProvider = 'lastLoginProvider';
  static const supportGoals = 'supportGoals';
  // 온보딩 예시 분류 대기값·실패 횟수 (#803)
  static const pendingExampleCategories = 'pendingExampleCategories';
  static const exampleSeedAttempts = 'exampleSeedAttempts';
  static const pendingExampleProfileId = 'pendingExampleProfileId';
  static const cardCharacter = 'cardCharacter';
  static const imageStyle = 'imageStyle';
  static const onboardingCompleted = 'onboardingCompleted';
  static const selectedProfileId = 'selectedProfileId';
  // 서버가 알려 준 가족 시간대 id (#1744)
  static const familyTimeZoneId = 'familyTimeZoneId';
  static const legacyGuardianPin = 'guardianPin';
  static const elumiDevice = 'isElumiDevice';
  static const elumiLinkLost = 'isElumiLinkLost';
  static const selectedRole = 'selectedRole';
  static const resumeOnElumiScreen = 'resumeOnElumiScreen';
  static const accessToken = 'accessToken';
  static const progressPrefix = 'progress.';
  static const pendingSyncRoutineIds = 'progress.pending';
  static const cachedTodayRoutines = 'cache.todayRoutines';
  // 오늘 일과 캐시를 받은 회원 id (다른 회원이면 캐시를 읽지 않음)
  static const cachedTodayRoutinesOwner = 'cache.todayRoutinesOwner';
  static const cachedConsentDocuments = 'cache.consentDocuments';
  static const cachedClientTuning = 'cache.clientTuning';
  // 서버 Pro 판매 여부 마지막 값 (#1132)
  static const cachedStoreSellingOpen = 'cache.storeSellingOpen';
  static const noticeHiddenPrefix = 'notice.hidden.';
  static const hasAskedPushPermission = 'push.hasAskedPermission';
  // 알림 켜기 안내 마지막 표시 시각 (ISO-8601)
  static const pushPermissionNudgedAt = 'push.permissionNudgedAt';
  // 알림 켜기 안내(홈 첫 진입·업데이트 뒤 한 번)를 이 기기에서 봤는가
  static const pushPermissionIntroSeen = 'push.permissionIntroSeen';
  // 업데이트 권유 마지막 표시: 최신 버전|yyyy-MM-dd
  static const updateSuggestionShown = 'updateSuggestionShown';
  static const homeCoachSeen = 'coach.homeSeen';
  // 보호자 홈 기기 연결 권유 닫음 (true 닫음)
  static const linkDeviceSuggestionDismissed = 'home.linkDeviceSuggestionDismissed';
  // 보호자 홈 첫 체험 권유를 닫은 시각 (ISO-8601, 7일 숨김)
  static const firstTryEncourageDismissedAt = 'home.firstTryEncourageDismissedAt';
  static const manageCoachSeen = 'coach.manageSeen';
  static const groupCoachSeen = 'coach.groupSeen';
  static const cardReviewCoachSeen = 'coach.cardReviewSeen';
  // 카드 검토 코치마크 예약 단계를 봤는가 (true 봄, 앞 단계를 본 사람에게 이 단계만 한 번 #1439)
  static const cardReviewScheduleCoachSeen = 'coach.cardReviewScheduleSeen';
  // 스토어 별점 요청: 끝난 일과를 본 날짜 목록 (yyyy-MM-dd)
  static const storeReviewCompletedDays = 'storeReview.completedDays';
  // 스토어 별점 창을 띄웠는가 (true 면 다시 묻지 않음)
  static const storeReviewRequested = 'storeReview.requested';
  static const childHapticOn = 'haptic.childOn';
  static const childPraiseSoundOn = 'sound.childPraiseOn';
  static const childSlowReadingOn = 'sound.childSlowReadingOn';
  static const childScreenAwakeOn = 'screen.childAwakeOn';
  // 일과 알림: {routineId: {hour, minute, isDaily, title}} JSON
  static const routineReminders = 'reminder.routines';
  // 이야기에서 가져온 일과 중 상세를 연 일과 id 목록
  static const talkImportedSeenRoutineIds = 'talkImportedSeenRoutineIds';
  static const talkShareHintDismissedRoutineIds =
      'talkShareHintDismissedRoutineIds';
  // 가이드 팁: 닫은 안내 글 slug 목록
  static const dismissedGuideTipSlugs = 'guideTip.dismissedSlugs';
  // 보호자 홈 권유: 종류별 마지막 표시 시각 {종류 이름: ISO-8601} JSON
  static const homeSuggestionShownAtByKind = 'homeSuggestion.shownAtByKind';
  // 보호자 홈 권유: 닫은 권유 `{종류 이름}:{일과 id}` 목록
  static const homeSuggestionDismissedKeys = 'homeSuggestion.dismissedKeys';
  // 보호자 홈 크레딧 부족 카드를 닫은 주기: 그 주기의 다음 초기화 시각 (ISO-8601)
  static const lowCreditNoticeDismissedPeriod = 'credit.lowNoticeDismissedPeriod';
  // 보호자 홈 자동 보내기 권유 카드: 처음 보인 날 (yyyy-MM-dd) · 닫음 여부
  static const homeAutoSendUpsellFirstShownDay = 'homeNotice.autoSendUpsellFirstShownDay';
  static const homeAutoSendUpsellClosed = 'homeNotice.autoSendUpsellClosed';
  // 보호자 홈 권유 카드 하루 1개: {yyyy-MM-dd}|{종류 이름}
  static const homeUpsellShownRecord = 'homeNotice.upsellShownRecord';
  // 첫 일과 보내기 축하 화면을 띄웠는가 (true 면 다음부터 가벼운 알림)
  static const firstSendCelebrated = 'celebration.firstSendShown';
  // 연속 기록 축하를 띄운 `{이룸이 id}:{일수}` 목록
  static const celebratedStreakMilestones = 'celebration.streakMilestones';
  // 이야기 상세 보기: true 한 눈에 보기, false 크게 보기
  static const talkGridView = 'talk.isGridView';

  // 키 범위 분류: 새 키는 아래 셋 중 하나에 반드시 넣음 (tool/check_storage_scopes.dart 가 검사)
  // 계정 범위: 로그아웃·다른 계정 로그인([clearAll]) 때 지움
  static const accountScopedKeys = [
    accountMemberId,
    childNickname,
    supportGoals,
    pendingExampleCategories,
    exampleSeedAttempts,
    pendingExampleProfileId,
    cardCharacter,
    imageStyle,
    onboardingCompleted,
    selectedProfileId,
    familyTimeZoneId,
    legacyGuardianPin,
    elumiDevice,
    elumiLinkLost,
    selectedRole,
    resumeOnElumiScreen,
    accessToken,
    pendingSyncRoutineIds,
    cachedTodayRoutines,
    cachedTodayRoutinesOwner,
    talkImportedSeenRoutineIds,
    talkShareHintDismissedRoutineIds,
    homeSuggestionShownAtByKind,
    homeSuggestionDismissedKeys,
    lowCreditNoticeDismissedPeriod,
    homeAutoSendUpsellFirstShownDay,
    homeAutoSendUpsellClosed,
    homeUpsellShownRecord,
    firstSendCelebrated,
    celebratedStreakMilestones,
    firstTryEncourageDismissedAt,
  ];
  static const accountScopedKeyPrefixes = [progressPrefix];
  // 계정 범위지만 기기 알림 예약과 묶여 [clearAll]·[clearAccountForElumiLink] 가 남김: 다른 계정 로그인·로그아웃·탈퇴·이룸이 기기 연결 때 알림 기능이 예약 취소와 함께 비움 (`routineReminderResetProvider`)
  static const accountScopedKeysClearedByFeature = [routineReminders];
  // 기기 범위: 계정이 바뀌어도 남김 (기기 설정·서버 설정 캐시·이 기기에서 본 안내)
  static const deviceScopedKeys = [
    lastLoginProvider,
    cachedConsentDocuments,
    cachedClientTuning,
    cachedStoreSellingOpen,
    hasAskedPushPermission,
    pushPermissionNudgedAt,
    pushPermissionIntroSeen,
    updateSuggestionShown,
    homeCoachSeen,
    linkDeviceSuggestionDismissed,
    manageCoachSeen,
    groupCoachSeen,
    cardReviewCoachSeen,
    cardReviewScheduleCoachSeen,
    storeReviewCompletedDays,
    storeReviewRequested,
    childHapticOn,
    childPraiseSoundOn,
    childSlowReadingOn,
    childScreenAwakeOn,
    talkGridView,
    dismissedGuideTipSlugs,
  ];
  static const deviceScopedKeyPrefixes = [noticeHiddenPrefix];
  // 계정 범위 중 이룸이 기기 연결([clearAccountForElumiLink]) 때 남김: 연결이 방금 쓴 표식·역할, 보호자 잠금
  static const keptOnElumiLinkKeys = [
    elumiDevice,
    elumiLinkLost,
    selectedRole,
    legacyGuardianPin,
  ];
}
