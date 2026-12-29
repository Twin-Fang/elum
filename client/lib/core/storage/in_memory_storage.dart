import 'local_storage.dart';

/// 메모리 구현. 테스트와 저장소 초기화 실패 시 대체용으로 쓴다.
class InMemoryStorage implements LocalStorage {
  InMemoryStorage({
    bool onboardingCompleted = false,
    String? pin,
    String? nickname,
    String? character,
    bool elumiDevice = false,
    // 기본은 "이미 봤다" — 홈을 띄우는 기존 테스트마다 코치마크가 화면을 덮으면 안 된다.
    // 코치마크를 검증하는 테스트만 false 를 준다. 실제 앱의 첫 실행 기본값은 false 다.
    bool homeCoachSeen = true,
    bool isManageCoachSeen = true,
    bool isGroupCoachSeen = true,
    bool isCardReviewCoachSeen = true,
    bool childHapticOn = true,
  }) : _childHapticOn = childHapticOn,
       _completed = onboardingCompleted,
       _homeCoachSeen = homeCoachSeen,
       _isManageCoachSeen = isManageCoachSeen,
       _isGroupCoachSeen = isGroupCoachSeen,
       _isCardReviewCoachSeen = isCardReviewCoachSeen,
       _pin = pin,
       _nickname = nickname,
       _character = character,
       _elumi = elumiDevice;

  String? _accountMemberId;

  @override
  String? get accountMemberId => _accountMemberId;

  @override
  Future<void> setAccountMemberId(String id) async => _accountMemberId = id;

  bool _elumi;
  bool _elumiLinkLost = false;
  bool _homeCoachSeen;
  bool _isManageCoachSeen;
  bool _isGroupCoachSeen;
  bool _isCardReviewCoachSeen;
  bool _isCardReviewScheduleCoachSeen = true;
  List<String> _talkImportedSeenRoutineIds = const [];
  List<String> _talkShareHintDismissedRoutineIds = const [];

  String? _nickname;
  List<String> _goals = const [];
  List<String> _pendingExampleCategories = const [];
  int _exampleSeedAttempts = 0;
  String? _pendingExampleProfileId;
  String? _character;
  String? _imageStyle;
  String? _pin;
  bool _completed;
  String? _selectedProfileId;
  String? _accessToken;
  final Map<String, String> _progress = {};
  List<String> _pendingSync = const [];
  String? _cachedToday;
  String? _cachedTodayOwner;
  String? _cachedConsent;

  @override
  String? get nickname => _nickname;

  @override
  Future<void> setNickname(String v) async => _nickname = v;

  String? _lastLoginProvider;

  @override
  String? get lastLoginProvider => _lastLoginProvider;

  @override
  Future<void> setLastLoginProvider(String v) async => _lastLoginProvider = v;

  @override
  Future<void> clearLastLoginProvider() async => _lastLoginProvider = null;

  @override
  List<String> get goals => _goals;

  @override
  Future<void> setGoals(List<String> v) async => _goals = v;

  @override
  List<String> get pendingExampleCategories => _pendingExampleCategories;

  @override
  Future<void> setPendingExampleCategories(List<String> v) async =>
      _pendingExampleCategories = v;

  @override
  String? get pendingExampleProfileId => _pendingExampleProfileId;

  @override
  Future<void> setPendingExampleProfileId(String? v) async =>
      _pendingExampleProfileId = v;

  @override
  int get exampleSeedAttempts => _exampleSeedAttempts;

  @override
  Future<void> setExampleSeedAttempts(int v) async => _exampleSeedAttempts = v;

  @override
  String? get character => _character;

  @override
  Future<void> setCharacter(String v) async => _character = v;

  @override
  String? get imageStyle => _imageStyle;

  @override
  Future<void> setImageStyle(String v) async => _imageStyle = v;

  @override
  bool get isOnboardingCompleted => _completed;

  @override
  Future<void> setOnboardingCompleted(bool v) async => _completed = v;

  @override
  String? get selectedProfileId => _selectedProfileId;

  @override
  Future<void> setSelectedProfileId(String v) async => _selectedProfileId = v;

  @override
  Future<void> clearSelectedProfileId() async => _selectedProfileId = null;

  String? _familyTimeZoneId;

  @override
  String? get familyTimeZoneId => _familyTimeZoneId;

  @override
  Future<void> setFamilyTimeZoneId(String v) async => _familyTimeZoneId = v;

  bool _childHapticOn;

  @override
  bool get isChildHapticOn => _childHapticOn;

  @override
  Future<void> setChildHapticOn(bool v) async => _childHapticOn = v;

  bool _childPraiseSoundOn = true;

  @override
  bool get isChildPraiseSoundOn => _childPraiseSoundOn;

  @override
  Future<void> setChildPraiseSoundOn(bool v) async => _childPraiseSoundOn = v;

  bool _childSlowReadingOn = false;

  @override
  bool get isChildSlowReadingOn => _childSlowReadingOn;

  @override
  Future<void> setChildSlowReadingOn(bool v) async => _childSlowReadingOn = v;

  bool _childScreenAwakeOn = true;

  @override
  bool get isChildScreenAwakeOn => _childScreenAwakeOn;

  @override
  Future<void> setChildScreenAwakeOn(bool v) async => _childScreenAwakeOn = v;

  String? _routineRemindersJson;

  @override
  String? get routineRemindersJson => _routineRemindersJson;

  @override
  Future<void> setRoutineRemindersJson(String json) async =>
      _routineRemindersJson = json;

  @override
  bool get isElumiDevice => _elumi;

  @override
  Future<void> setElumiDevice(bool v) async => _elumi = v;

  @override
  bool get isElumiLinkLost => _elumiLinkLost;

  @override
  Future<void> setElumiLinkLost(bool v) async => _elumiLinkLost = v;

  String? _role;

  @override
  String? get selectedRole => _role;

  @override
  Future<void> setSelectedRole(String v) async => _role = v;

  @override
  Future<void> clearSelectedRole() async => _role = null;

  bool _resumeElumiScreen = false;

  @override
  bool get resumeOnElumiScreen => _resumeElumiScreen;

  @override
  Future<void> setResumeOnElumiScreen(bool v) async => _resumeElumiScreen = v;

  @override
  Future<void> setPin(String v) async => _pin = v;

  @override
  Future<bool> hasPin() async => _pin?.isNotEmpty ?? false;

  @override
  Future<bool> verifyPin(String pin) async => await hasPin() && _pin == pin;

  @override
  Future<void> clearPin() async => _pin = null;

  @override
  String? get accessToken => _accessToken;

  @override
  Future<void> setAccessToken(String v) async => _accessToken = v;

  @override
  Future<void> clearAccessToken() async => _accessToken = null;

  @override
  String? getRoutineProgressJson(String routineId) => _progress[routineId];

  @override
  Future<void> setRoutineProgressJson(String routineId, String json) async =>
      _progress[routineId] = json;

  @override
  Future<void> removeRoutineProgress(String routineId) async =>
      _progress.remove(routineId);

  @override
  List<String> get pendingSyncRoutineIds => _pendingSync;

  @override
  Future<void> setPendingSyncRoutineIds(List<String> ids) async =>
      _pendingSync = ids;

  @override
  String? get cachedTodayRoutinesJson =>
      _cachedTodayOwner == _accountMemberId ? _cachedToday : null;

  @override
  Future<void> setCachedTodayRoutinesJson(
    String json, {
    required String? ownerMemberId,
  }) async {
    if (ownerMemberId != _accountMemberId) return;
    _cachedTodayOwner = ownerMemberId;
    _cachedToday = json;
  }

  @override
  Future<void> clearCachedTodayRoutines() async {
    _cachedToday = null;
    _cachedTodayOwner = null;
  }

  String? _cachedTuning;

  @override
  String? get cachedClientTuningJson => _cachedTuning;

  @override
  Future<void> setCachedClientTuningJson(String json) async =>
      _cachedTuning = json;

  bool? _isCachedStoreSellingOpen;

  @override
  bool? get isCachedStoreSellingOpen => _isCachedStoreSellingOpen;

  @override
  Future<void> setCachedStoreSellingOpen(bool isOpen) async =>
      _isCachedStoreSellingOpen = isOpen;

  @override
  String? get cachedConsentJson => _cachedConsent;

  @override
  Future<void> setCachedConsentJson(String json) async => _cachedConsent = json;

  final Map<String, String> _noticeHidden = {};

  @override
  String? getNoticeHiddenJson(String noticeId) => _noticeHidden[noticeId];

  @override
  Future<void> setNoticeHiddenJson(String noticeId, String json) async =>
      _noticeHidden[noticeId] = json;

  @override
  Future<void> clearNoticeHidden() async => _noticeHidden.clear();

  bool _hasAskedPushPermission = false;
  DateTime? _pushPermissionNudgedAt;
  bool _isPushPermissionIntroSeen = false;

  @override
  bool get isPushPermissionIntroSeen => _isPushPermissionIntroSeen;

  @override
  Future<void> setPushPermissionIntroSeen(bool isSeen) async =>
      _isPushPermissionIntroSeen = isSeen;

  bool _hasCelebratedFirstSend = false;

  @override
  bool get hasCelebratedFirstSend => _hasCelebratedFirstSend;

  @override
  Future<void> setHasCelebratedFirstSend(bool hasCelebrated) async =>
      _hasCelebratedFirstSend = hasCelebrated;

  Set<String> _celebratedStreakMilestoneKeys = const {};

  @override
  Set<String> get celebratedStreakMilestoneKeys => _celebratedStreakMilestoneKeys;

  @override
  Future<void> setCelebratedStreakMilestoneKeys(Set<String> celebratedKeys) async =>
      _celebratedStreakMilestoneKeys = celebratedKeys;
  String? _updateSuggestionShownRecord;

  @override
  String? get updateSuggestionShownRecord => _updateSuggestionShownRecord;

  @override
  Future<void> setUpdateSuggestionShownRecord(String record) async =>
      _updateSuggestionShownRecord = record;

  @override
  bool get hasAskedPushPermission => _hasAskedPushPermission;

  @override
  DateTime? get pushPermissionNudgedAt => _pushPermissionNudgedAt;

  @override
  Future<void> setPushPermissionNudgedAt(DateTime at) async =>
      _pushPermissionNudgedAt = at;

  @override
  Future<void> setHasAskedPushPermission(bool v) async =>
      _hasAskedPushPermission = v;

  @override
  bool get isHomeCoachSeen => _homeCoachSeen;

  @override
  Future<void> setHomeCoachSeen(bool v) async => _homeCoachSeen = v;

  bool _isLinkDeviceSuggestionDismissed = false;

  @override
  bool get isLinkDeviceSuggestionDismissed => _isLinkDeviceSuggestionDismissed;

  @override
  Future<void> setLinkDeviceSuggestionDismissed(bool isDismissed) async =>
      _isLinkDeviceSuggestionDismissed = isDismissed;

  DateTime? _firstTryEncourageDismissedAt;

  @override
  DateTime? get firstTryEncourageDismissedAt => _firstTryEncourageDismissedAt;

  @override
  Future<void> setFirstTryEncourageDismissedAt(DateTime at) async => _firstTryEncourageDismissedAt = at;

  List<String> _storeReviewCompletedDays = const [];
  bool _hasRequestedStoreReview = false;

  @override
  List<String> get storeReviewCompletedDays => _storeReviewCompletedDays;

  @override
  Future<void> setStoreReviewCompletedDays(List<String> days) async =>
      _storeReviewCompletedDays = List.unmodifiable(days);

  @override
  bool get hasRequestedStoreReview => _hasRequestedStoreReview;

  @override
  Future<void> setHasRequestedStoreReview(bool isRequested) async =>
      _hasRequestedStoreReview = isRequested;

  @override
  bool get isManageCoachSeen => _isManageCoachSeen;

  @override
  Future<void> setManageCoachSeen(bool isSeen) async =>
      _isManageCoachSeen = isSeen;

  @override
  List<String> get talkImportedSeenRoutineIds => _talkImportedSeenRoutineIds;

  @override
  Future<void> setTalkImportedSeenRoutineIds(List<String> routineIds) async =>
      _talkImportedSeenRoutineIds = routineIds;

  @override
  List<String> get talkShareHintDismissedRoutineIds =>
      _talkShareHintDismissedRoutineIds;

  @override
  Future<void> setTalkShareHintDismissedRoutineIds(
    List<String> routineIds,
  ) async => _talkShareHintDismissedRoutineIds = routineIds;

  // 기기 범위라 clearAll 이 지우지 않음
  List<String> _dismissedGuideTipSlugs = const [];

  @override
  List<String> get dismissedGuideTipSlugs => _dismissedGuideTipSlugs;

  @override
  Future<void> setDismissedGuideTipSlugs(List<String> slugs) async => _dismissedGuideTipSlugs = slugs;

  Map<String, DateTime> _homeSuggestionShownAtByKind = const {};

  @override
  Map<String, DateTime> get homeSuggestionShownAtByKind => _homeSuggestionShownAtByKind;

  @override
  Future<void> setHomeSuggestionShownAtByKind(Map<String, DateTime> shownAtByKind) async =>
      _homeSuggestionShownAtByKind = shownAtByKind;

  Set<String> _homeSuggestionDismissedKeys = const {};

  @override
  Set<String> get homeSuggestionDismissedKeys => _homeSuggestionDismissedKeys;

  @override
  Future<void> setHomeSuggestionDismissedKeys(Set<String> dismissedKeys) async =>
      _homeSuggestionDismissedKeys = dismissedKeys;

  String? _lowCreditNoticeDismissedPeriod;

  @override
  String? get lowCreditNoticeDismissedPeriod => _lowCreditNoticeDismissedPeriod;

  @override
  Future<void> setLowCreditNoticeDismissedPeriod(String period) async =>
      _lowCreditNoticeDismissedPeriod = period;

  String? _homeAutoSendUpsellFirstShownDay;

  @override
  String? get homeAutoSendUpsellFirstShownDay => _homeAutoSendUpsellFirstShownDay;

  @override
  Future<void> setHomeAutoSendUpsellFirstShownDay(String day) async => _homeAutoSendUpsellFirstShownDay = day;

  bool _isHomeAutoSendUpsellClosed = false;

  @override
  bool get isHomeAutoSendUpsellClosed => _isHomeAutoSendUpsellClosed;

  @override
  Future<void> setHomeAutoSendUpsellClosed(bool isClosed) async => _isHomeAutoSendUpsellClosed = isClosed;

  String? _homeUpsellShownRecord;

  @override
  String? get homeUpsellShownRecord => _homeUpsellShownRecord;

  @override
  Future<void> setHomeUpsellShownRecord(String record) async => _homeUpsellShownRecord = record;

  bool _isTalkGridView = true;

  @override
  bool get isTalkGridView => _isTalkGridView;

  @override
  Future<void> setTalkGridView(bool isGridView) async =>
      _isTalkGridView = isGridView;

  @override
  bool get isGroupCoachSeen => _isGroupCoachSeen;

  @override
  Future<void> setGroupCoachSeen(bool isSeen) async =>
      _isGroupCoachSeen = isSeen;

  @override
  bool get isCardReviewCoachSeen => _isCardReviewCoachSeen;

  @override
  Future<void> setCardReviewCoachSeen(bool isSeen) async =>
      _isCardReviewCoachSeen = isSeen;

  @override
  bool get isCardReviewScheduleCoachSeen => _isCardReviewScheduleCoachSeen;

  @override
  Future<void> setCardReviewScheduleCoachSeen(bool isSeen) async =>
      _isCardReviewScheduleCoachSeen = isSeen;

  @override
  Future<void> resetCoachMarks() async {
    _homeCoachSeen = false;
    _isManageCoachSeen = false;
    _isGroupCoachSeen = false;
    _isCardReviewCoachSeen = false;
    _isCardReviewScheduleCoachSeen = false;
  }

  @override
  Future<void> clearChildProfile() async {
    _nickname = null;
    _goals = const [];
    _pendingExampleCategories = const [];
    _exampleSeedAttempts = 0;
    _pendingExampleProfileId = null;
    _character = null;
    _imageStyle = null;
    _completed = false;
    _selectedProfileId = null;
    _familyTimeZoneId = null;
    _progress.clear();
    _cachedToday = null;
    _cachedTodayOwner = null;
  }

  @override
  Future<void> clearAll() async {
    // 연결 때 남기는 표식·역할·잠금까지 지움
    _pin = null;
    _elumi = false;
    _elumiLinkLost = false;
    _role = null;
    await clearAccountForElumiLink();
  }

  @override
  Future<void> clearAccountForElumiLink() async {
    _accountMemberId = null;
    _nickname = null;
    _goals = const [];
    _pendingExampleCategories = const [];
    _exampleSeedAttempts = 0;
    _pendingExampleProfileId = null;
    _character = null;
    _imageStyle = null;
    _completed = false;
    _selectedProfileId = null;
    _familyTimeZoneId = null;
    _accessToken = null;
    _resumeElumiScreen = false;
    _progress.clear();
    _pendingSync = const [];
    _cachedToday = null;
    _cachedTodayOwner = null;
    _talkImportedSeenRoutineIds = const [];
    _talkShareHintDismissedRoutineIds = const [];
    _homeSuggestionShownAtByKind = const {};
    _homeSuggestionDismissedKeys = const {};
    _lowCreditNoticeDismissedPeriod = null;
    _homeAutoSendUpsellFirstShownDay = null;
    _isHomeAutoSendUpsellClosed = false;
    _homeUpsellShownRecord = null;
    _celebratedStreakMilestoneKeys = const {};
    _firstTryEncourageDismissedAt = null;
  }
}
