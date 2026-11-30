// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get notificationOffValue => '꺼짐';

  @override
  String get appTitle => '이룸';

  @override
  String get commonConfirm => '확인';

  @override
  String get commonCancel => '취소';

  @override
  String get commonClose => '닫기';

  @override
  String get commonNext => '다음';

  @override
  String get commonRetry => '다시 시도';

  @override
  String dateYearMonthDay(int year, int month, int day) {
    return '$year년 $month월 $day일';
  }

  @override
  String dateMonthDay(int month, int day) {
    return '$month월 $day일';
  }

  @override
  String dateMonthDaySince(int month, int day) {
    return '$month월 $day일부터';
  }

  @override
  String weekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      'mon': '월',
      'tue': '화',
      'wed': '수',
      'thu': '목',
      'fri': '금',
      'sat': '토',
      'sun': '일',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String creditResetAt(int month, int day, String weekday, int hour) {
    return '$month월 $day일($weekday) $hour시';
  }

  @override
  String creditResetAtMinute(
    int month,
    int day,
    String weekday,
    int hour,
    int minute,
  ) {
    return '$month월 $day일($weekday) $hour시 $minute분';
  }

  @override
  String get creditResetFallback => '다음 주 월요일 0시';

  @override
  String get creditResetFallbackMonth => '다음 달 1일 0시';

  @override
  String get creditBlockedBusy => '이미 일과를 만들고 있어요.\n다 만든 뒤에 새 일과를 만들 수 있어요';

  @override
  String get adRewardPreparing => '광고를 준비하고 있어요';

  @override
  String get adRewardConfirming => '크레딧을 확인하고 있어요';

  @override
  String get adRewardLoadFailed => '지금은 광고를 불러올 수 없어요.\n잠시 후 다시 해주세요';

  @override
  String get adRewardNotWatched => '광고를 끝까지 봐야 크레딧을 받을 수 있어요.\n처음부터 다시 해주세요';

  @override
  String get adRewardSlow =>
      '크레딧 확인이 늦어지고 있어요.\n광고는 다시 안 봐도 돼요. 내 정보 → 내 크레딧 보기에서 확인해 주세요';

  @override
  String get adRewardDailyLimit => '오늘은 광고로 받을 수 있는 크레딧을 모두 받았어요.\n내일 다시 해주세요';

  @override
  String get adRewardCheckAccount => '지금은 광고로 크레딧을 받을 수 없어요.\n계정 상태를 확인해주세요';

  @override
  String get adRewardUnavailable => '지금은 광고로 크레딧을 받을 수 없어요.';

  @override
  String get adRewardUnavailableRetry => '지금은 광고로 크레딧을 받을 수 없어요.\n잠시 후 다시 해주세요';

  @override
  String get adRewardFailed => '크레딧을 받지 못했어요.\n잠시 후 다시 해주세요';

  @override
  String get commonPopupClose => '팝업 닫기';

  @override
  String get commonBack => '뒤로 가기';

  @override
  String get commonScreenNotFound => '화면을 찾을 수 없어요';

  @override
  String get commonRetryLater => '잠시 후 다시 해 주세요';

  @override
  String get sentenceStop => '.';

  @override
  String get failureHintOffline => '인터넷 연결을 확인해주세요';

  @override
  String get failureHintTimeout => '연결이 느려요. 잠시 후 다시 해주세요';

  @override
  String get failureHintBadCertificate => '안전하지 않은 연결이에요. 다른 망에서 해주세요';

  @override
  String coachStepLabel(int index, int total, String message) {
    return '안내 $index/$total. $message';
  }

  @override
  String get commonAd => '광고';

  @override
  String get commonAppInfo => '앱 정보';

  @override
  String get coachCloseHint => '안내 닫기';

  @override
  String get coachNextHint => '다음 안내';

  @override
  String get coachTapToClose => '화면을 누르면 닫혀요';

  @override
  String get coachTapToNext => '화면을 누르면 다음으로 넘어가요';

  @override
  String get loginSceneEyebrow => '오늘의 하루,';

  @override
  String get loginSceneTitle => '차근차근 함께해요';

  @override
  String get appStatusStoreOpenFailedTitle => '스토어를 열지 못했어요';

  @override
  String get appStatusStoreOpenFailedFallback => '스토어에서 이룸을 찾아 업데이트해주세요';

  @override
  String get appStatusMaintenanceTitle => '지금 점검 중이에요';

  @override
  String get appStatusMaintenanceBody => '점검이 끝나면 다시 쓸 수 있어요.\n조금 뒤에 확인해주세요';

  @override
  String get appStatusRecheck => '다시 확인하기';

  @override
  String get appStatusUpdateTitle => '지금 업데이트하고\n새로워진 이룸을 이용해보세요!';

  @override
  String get appStatusUpdated => '업데이트했어요';

  @override
  String get appStatusGoUpdate => '업데이트하러 가기';

  @override
  String routineForeignCreator(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이', 'other': '가'});
    return '$name$_temp0 만든 일과예요';
  }

  @override
  String get routineForeignCreatorUnknown => '다른 보호자가 만든 일과예요';

  @override
  String get routineDefaultTitle => '오늘의 일과';

  @override
  String get rewardPresetSnack => '좋아하는 간식';

  @override
  String get rewardPresetVideo => '유튜브 10분';

  @override
  String get rewardPresetPlay => '좋아하는 놀이';

  @override
  String get rewardPresetWalk => '산책';

  @override
  String get rewardPresetCustom => '직접 입력';

  @override
  String get roleGuardianWord => '보호자';

  @override
  String get roleElumiWord => '이룸이';

  @override
  String get roleLabelSuffix => '가 사용해요';

  @override
  String get roleGuardianDescription => '일과를 만들고 관리해요';

  @override
  String get roleElumiDescription => '일과를 실천해요';

  @override
  String get roleSelectTitle => '이 기기는 누가\n사용하나요?';

  @override
  String get roleSelectDescription => '보호자모드와 이룸이모드가 나눠져 있어요';

  @override
  String get loginKakaoButton => '카카오로 로그인';

  @override
  String get loginNaverButton => '네이버로 로그인';

  @override
  String get loginAppleButton => 'Apple로 로그인';

  @override
  String get loginConnecting => '연결하고 있어요';

  @override
  String get loginLastUsed => '최근 로그인';

  @override
  String get loginDuplicateTitle => '이미 가입된 계정이에요';

  @override
  String get loginDuplicateFallback => '처음 쓰신 방법으로 로그인해 주세요';

  @override
  String get loginOfflineTitle => '인터넷 연결을 확인해 주세요';

  @override
  String get loginOfflineFallback => '연결한 뒤 다시 해 주세요';

  @override
  String get loginFailedTitle => '로그인하지 못했어요';

  @override
  String get loginFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get consentTitle => '약관에 동의해 주세요';

  @override
  String get consentLoading => '약관을 불러오고 있어요';

  @override
  String get consentSaving => '저장하고 있어요';

  @override
  String get consentSaveFailed => '동의를 저장하지 못했어요. 다시 해 주세요';

  @override
  String get consentDescriptionReady => '항목을 눌러 상세 내용을 볼 수 있어요';

  @override
  String get consentDescriptionNeeded => '서비스 사용을 위해 약관 동의가 필요해요';

  @override
  String get consentAllAgree => '서비스 이용약관 전체 동의';

  @override
  String get consentRequiredTag => '필수';

  @override
  String get consentOptionalTag => '선택';

  @override
  String consentDocumentMeta(String label, String version) {
    return '$label · 버전 $version';
  }

  @override
  String get consentListTitle => '약관 및 개인정보처리방침';

  @override
  String get consentGroupRequired => '필수항목';

  @override
  String get consentGroupOptional => '선택항목';

  @override
  String get commonElumiName => '이룸이';

  @override
  String get characterCatLabel => '고양이';

  @override
  String get characterCatName => '루루';

  @override
  String get characterFoxLabel => '여우';

  @override
  String get characterFoxName => '포포';

  @override
  String get imageStyleEmojiLabel => '이모지 그림';

  @override
  String get imageStyleEmojiDescription => '귀여운 이모지로 물건을 보여줘요';

  @override
  String get imageStyleSymbolLabel => '그림 기호';

  @override
  String get imageStyleSymbolDescription => '하는 동작을 선 그림으로 보여줘요';

  @override
  String get imageStyleCharacterLabel => '만화 그림';

  @override
  String get imageStyleCharacterDescription => '만화 속 친구가 직접 해 보여요';

  @override
  String get imageStyleRealisticLabel => '사진 같은 그림';

  @override
  String get imageStyleRealisticDescription => '실제 물건처럼 보여요';

  @override
  String imageStyleCreditRoutine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일과 하나에 $count개',
    );
    return '$_temp0';
  }

  @override
  String get imageStyleCreditRoutineFree => '일과 글은 크레딧 없이';

  @override
  String imageStyleCreditImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그림 한 장에 $count개',
    );
    return '$_temp0';
  }

  @override
  String get imageStyleCurrentMark => '지금 쓰는 방식';

  @override
  String get imageStyleChangeConfirm => '이 방식으로 바꾸기';

  @override
  String get imageStyleSummaryKeepCurrent => '지금 쓰는 방식이에요';

  @override
  String imageStyleSummaryImageCost(int perImage, int maxTotal) {
    return '그림 한 장에 $perImage개, 일과 하나에 최대 $maxTotal개';
  }

  @override
  String get imageStyleSummaryImageFree => '그림은 크레딧 없이 넣어요';

  @override
  String imageStyleSummaryAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '지금 $count개 있어요',
    );
    return '$_temp0';
  }

  @override
  String imageStyleSummaryChangeSemantics(String from, String to) {
    return '지금 $from, 바꿀 방식 $to';
  }

  @override
  String get imageStyleCostNoteFree => '일과 글은 크레딧 없이 만들어요';

  @override
  String imageStyleCostNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일과 하나에 크레딧 $count개를 써요',
    );
    return '$_temp0';
  }

  @override
  String get goalStepByStep => '해야 할 일을 순서대로 이해해요';

  @override
  String get goalPrepareItems => '필요한 준비물을 스스로 챙겨요';

  @override
  String get goalPrepareNew => '새로운 상황을 미리 준비해요';

  @override
  String get goalIndependent => '혼자 끝까지 해내는 경험을 만들어요';

  @override
  String onboardingCharacterTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이의', 'other': '의'});
    return '$name$_temp0 하루를 함께할\n친구를 골라 주세요';
  }

  @override
  String get onboardingCharacterDescription => '선택한 친구가 홈과 보상 화면에서 함께해요';

  @override
  String get onboardingImageStyleTitle => '카드 그림은 어떤 방식으로\n만들까요?';

  @override
  String get onboardingImageStyleDescription => '나중에 설정에서 바꿀 수 있어요';

  @override
  String onboardingImageStyleCreditIntroWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '크레딧은 매주 $count개 받아요. 일과와 그림을 만들 때 써요',
    );
    return '$_temp0';
  }

  @override
  String onboardingImageStyleCreditIntroMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '크레딧은 매달 $count개 받아요. 일과와 그림을 만들 때 써요',
    );
    return '$_temp0';
  }

  @override
  String get onboardingImageStyleCreditIntro => '크레딧은 일과와 그림을 만들 때 써요';

  @override
  String get onboardingNameTitle => '이룸이를 어떻게\n불러드릴까요?';

  @override
  String get onboardingNameDescription =>
      '이룸에서는 쓰는 사람을 이룸이라고 불러요\n실명이 아니어도 괜찮아요';

  @override
  String get onboardingNameHint => '이름을 입력해 주세요';

  @override
  String get onboardingNameInviteLink => '초대 코드가 있어요';

  @override
  String get onboardingSplashLogoLabel => '이룸';

  @override
  String get pinCreateTitle => '보호자님만 아는\n비밀암호를 만들어 주세요';

  @override
  String get pinConfirmTitle => '암호를 한 번 더\n입력해 주세요';

  @override
  String get pinDescription => '보호자모드로 변경할 때 사용하는 암호예요';

  @override
  String get pinMismatch => '암호가 달라요. 다시 넣어 주세요';

  @override
  String get pinInputSemanticLabel => '암호 넣기';

  @override
  String get pinProfileCreateFailedTitle => '이룸이를 만들지 못했어요';

  @override
  String get pinProfileCreateFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get pinSaveFailedTitle => '설정을 저장하지 못했어요';

  @override
  String get pinSaveFailedFallback => '잠시 후 시작하기를 다시 눌러 주세요';

  @override
  String get elumiSettingsTitle => '설정';

  @override
  String get elumiSettingsHapticLabel => '카드 체크 진동';

  @override
  String get elumiSettingsPraiseSoundLabel => '카드 체크 칭찬 소리';

  @override
  String get elumiSettingsScreenAwakeLabel => '카드 볼 때 화면 켜 두기';

  @override
  String get elumiSettingsTermsLabel => '약관 및 개인정보처리방침';

  @override
  String get inviteRejectedOnElumiDevice =>
      '이 기기에서는 초대를 받을 수 없어요\n보호자 기기에서 열어 주세요';

  @override
  String get elumiSettingsDisconnectLabel => '이 기기 연결 끊기';

  @override
  String get elumiSettingsDisconnectTitle => '이 기기 연결을 끊을까요?';

  @override
  String get elumiSettingsDisconnectMessage =>
      '일과와 별은 보호자 기기에 남아요\n다시 쓰려면 보호자에게\n연결 코드를 받아야 해요';

  @override
  String get elumiSettingsDisconnectAction => '연결 끊기';

  @override
  String get elumiSettingsDisconnectFailTitle => '연결을 끊지 못했어요';

  @override
  String get elumiSettingsExitFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get linkStatusTitle => '이룸이 기기';

  @override
  String get linkStatusRevokeConfirmTitle => '연결을 끊을까요?';

  @override
  String get linkStatusRevokeConfirmMessage =>
      '이룸이 기기에서 일과를 볼 수 없어요\n다시 연결하려면 새 코드를 만들면 돼요';

  @override
  String get linkStatusRevokeConfirmAction => '연결 끊기';

  @override
  String get linkStatusRevokeFailTitle => '연결을 끊지 못했어요';

  @override
  String get linkStatusRevokeFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get linkStatusRevoked => '연결을 끊었어요';

  @override
  String get linkStatusAlreadyRevoked => '이미 끊겨 있어요';

  @override
  String get linkStatusLoadFailedFallback => '연결 상태를 불러오지 못했어요';

  @override
  String linkDeviceNumbered(int number) {
    return '이룸이 기기 $number';
  }

  @override
  String get linkStatusConnected => '연결됨';

  @override
  String get linkStatusRevokeButton => '연결 끊기';

  @override
  String get linkStatusRevokeHint => '끊으면 이룸이 기기에서\n일과를 볼 수 없어요';

  @override
  String get linkStatusEmpty => '연결된 기기가 없어요';

  @override
  String linkStatusConnectedBy(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이', 'other': '가'});
    return '$name$_temp0 연결';
  }

  @override
  String get linkStatusConnectedByMe => '내가 연결';

  @override
  String linkStatusConnectedByAndSince(String by, String since) {
    return '$by · $since';
  }

  @override
  String get linkStatusAddAction => '+ 다른 기기 연결하기';

  @override
  String get linkStatusConnectAction => '이룸이 기기 연결하기';

  @override
  String get linkCodeSettingsTitle => '이룸이 기기 연결';

  @override
  String linkCodeAskTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이의', 'other': '의'});
    return '$name$_temp0 기기를\n연결할까요?';
  }

  @override
  String linkCodeEnterHint(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이의', 'other': '의'});
    return '$name$_temp0 기기에서 아래 코드를 입력하세요';
  }

  @override
  String get linkCodeIssueFailedFallback => '코드를 만들지 못했어요. 다시 해 주세요';

  @override
  String get linkCodeSuccessTitle => '기기 연결에 성공했어요!';

  @override
  String get linkCodeStartButton => '시작하기';

  @override
  String get linkCodeLater => '나중에 할게요';

  @override
  String get linkCodeChangesAfter => '뒤에 코드가 바뀌어요';

  @override
  String get linkRetryChipLabel => '코드 다시 만들기';

  @override
  String get linkEnterTitle => '보호자에게서 받은 코드를\n입력해 주세요';

  @override
  String get linkEnterGuide =>
      '코드는 보호자 기기의 이 자리에 있어요\n내 정보 → 톱니바퀴 → 이룸이 기기 연결하기';

  @override
  String get linkEnterGuidePath => '내 정보 → 톱니바퀴 → 이룸이 기기 연결하기';

  @override
  String get linkEnterLinkLost => '연결이 끊어졌어요\n보호자에게 새 연결 코드를 받아 입력해 주세요';

  @override
  String get linkEnterStartButton => '시작하기';

  @override
  String get linkEnterInputLabel => '연결 코드 넣기';

  @override
  String get linkEnterWrongCode => '코드가 맞지 않아요';

  @override
  String get linkEnterExpired => '코드가 만료됐어요. 새 코드를 받아 주세요';

  @override
  String get linkEnterOffline => '연결하지 못했어요. 인터넷을 확인해 주세요';

  @override
  String get linkEnterFailed => '연결하지 못했어요. 다시 해 주세요';

  @override
  String get commonGuardianName => '보호자';

  @override
  String get guardianKindGuardian => '보호자';

  @override
  String get guardianKindCaregiver => '선생님';

  @override
  String inviteShareMessage(int minutes, String url, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분',
    );
    return '이룸이를 함께 돌봐요. 아래 링크를 누르면 이룸 앱에 초대 코드가 채워져요.\n초대 코드는 $_temp0 동안만 쓸 수 있어요.\n\n$url\n\n링크가 열리지 않으면 앱에서 직접 넣어 주세요.\n초대 코드 $code';
  }

  @override
  String get guardiansEditTitle => '내 이름 변경하기';

  @override
  String get guardiansEditDescription =>
      '이룸이를 함께 돌보는 사람에게 보이는 이름이에요.\n실명이 아니어도 괜찮아요';

  @override
  String get guardiansEditNameHint => '엄마, 아빠, 선생님';

  @override
  String get guardiansEditSave => '저장하기';

  @override
  String get guardiansLeaveConfirmTitle => '함께 돌보기를 그만둘까요?';

  @override
  String get guardiansLeaveConfirmMessageLast =>
      '함께하는 보호자가 없어요\n나가면 이룸이와 만든 일과, 모은 별이 모두 사라져요\n되돌릴 수 없어요';

  @override
  String get guardiansLeaveConfirmMessageOthers =>
      '내가 연결한 이룸이 기기가 있다면 연결이 끊어져요\n남은 보호자가 새 연결 코드를 만들어야 다시 쓸 수 있어요\n내가 만든 일과는 사라져요\n이룸이와 다른 보호자의 일과와 별은 그대로예요';

  @override
  String get guardiansLeaveConfirmAction => '그만두기';

  @override
  String get guardiansLeaveTypeTitle => '한 번 더 확인할게요';

  @override
  String guardiansLeaveTypeMessage(String phrase) {
    return '이룸이와 일과, 별이 모두 사라져요\n아래 칸에 \'$phrase\'라고\n똑같이 입력해 주세요';
  }

  @override
  String get guardiansLeaveTypePhrase => '그만두기';

  @override
  String get guardiansLeaveTypeAction => '그만두기';

  @override
  String get guardiansLeaveFailTitle => '나가지 못했어요';

  @override
  String get guardiansLeaveFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String guardiansLeft(String name) {
    return '$name에서 나왔어요';
  }

  @override
  String get guardiansNameEditFailTitle => '이름을 고치지 못했어요';

  @override
  String get guardiansNameEditFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get guardiansTitle => '함께하는 사람';

  @override
  String get guardiansNoProfileMessage => '함께하는 사람을 볼 이룸이가 없어요';

  @override
  String get guardiansNoProfileDescription => '이룸이를 먼저 등록해 주세요';

  @override
  String get guardiansIntro => '일과를 같이 만드는 가족이나 선생님이에요';

  @override
  String get guardiansLoadFailedFallback => '함께하는 사람을 불러오지 못했어요';

  @override
  String get guardiansEmptyMessage => '함께하는 사람을 찾지 못했어요';

  @override
  String get guardiansAloneHint => '아직 혼자 돌보고 있어요. 가족이나 선생님을 초대해보세요';

  @override
  String get guardiansNameScopeHint =>
      '여기 이름은 함께 돌보는 사람에게만 보여요. 이야기에는 내 정보의 닉네임이 보여요';

  @override
  String get guardiansInviteAction => '다른 보호자 초대하기';

  @override
  String get guardiansEnterCodeAction => '받은 초대 코드 넣기';

  @override
  String get guardiansLeaveAction => '함께 돌보기 그만두기';

  @override
  String get guardiansLeaveHintAlone => '혼자 돌보고 있어서 그만두면 이룸이와 일과, 별이 모두 사라져요';

  @override
  String get guardiansLeaveHintWithOthers => '내가 만든 일과만 사라져요';

  @override
  String inviteCodeGuestJoinedTitle(String name) {
    return '$name님이 함께하게 됐어요';
  }

  @override
  String get guardiansMeBadge => '나';

  @override
  String guardiansPeopleHeader(int count) {
    return '함께 돌보는 사람 $count명';
  }

  @override
  String get guardiansInviteHeader => '초대';

  @override
  String get guardiansRenameAction => '이름 변경';

  @override
  String get inviteCodeShareFailTitle => '링크를 보내지 못했어요';

  @override
  String get inviteCodeShareFailFallback => '코드를 직접 알려 주세요';

  @override
  String get inviteCodeTitle => '초대 코드';

  @override
  String get inviteCodeShareButton => '링크로 보내기';

  @override
  String get inviteCodeHeaderTitle => '함께할 보호자에게\n코드를 알려 주세요';

  @override
  String inviteCodeAsk(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '코드를 받은 분이 $name$_temp0 함께 돌봐요';
  }

  @override
  String get inviteCodeNoProfileMessage => '함께 돌볼 이룸이가 없어요';

  @override
  String get inviteCodeNoProfileDescription => '이룸이를 먼저 등록해 주세요';

  @override
  String get inviteCodeIssueFailedFallback => '초대 코드를 만들지 못했어요';

  @override
  String get inviteEnterLinkInvalid =>
      '초대 링크가 맞지 않아요. 보낸 분께 다시 받아 주세요 (E-INV-LINK)';

  @override
  String get inviteEnterFormInvalid => '초대 코드가 맞지 않아요 (E-INV-FORM)';

  @override
  String inviteJoined(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '$name$_temp0 함께 돌보게 됐어요';
  }

  @override
  String get inviteEnterNotFound => '초대 코드가 맞지 않아요';

  @override
  String get inviteEnterExpired => '초대 코드가 만료됐어요. 새 코드를 받아 주세요';

  @override
  String get inviteEnterTooManyAttempts => '잠시 뒤에 다시 해 주세요';

  @override
  String get inviteEnterAlreadyGuardian => '이미 함께하고 있는 이룸이예요';

  @override
  String get inviteEnterForbiddenForElumi => '이룸이 기기에서는 할 수 없어요';

  @override
  String get inviteEnterInvalidInput => '초대 코드가 맞지 않아요';

  @override
  String get inviteEnterOffline => '연결하지 못했어요. 인터넷을 확인해 주세요';

  @override
  String get inviteEnterOther => '연결하지 못했어요. 다시 해 주세요';

  @override
  String get inviteEnterConsentFailTitle => '초대 코드를 넣지 못했어요';

  @override
  String get inviteEnterConsentFallback => '약관에 먼저 동의해 주세요';

  @override
  String get inviteEnterStartButton => '시작하기';

  @override
  String get inviteEnterManualLink => '다른 코드 넣기';

  @override
  String get inviteEnterTitle => '초대 코드를\n입력해 주세요';

  @override
  String get inviteEnterDescriptionFromLink =>
      '링크로 받은 초대 코드예요. 맞으면 시작하기를 눌러 주세요';

  @override
  String get inviteEnterDescriptionManual =>
      '코드는 함께하는 보호자 기기의\n내 정보 → 함께하는 사람에 있어요';

  @override
  String get inviteEnterDescriptionPath => '내 정보 → 함께하는 사람';

  @override
  String get inviteEnterSemanticsFromLink => '링크로 받은 초대 코드';

  @override
  String get inviteEnterSemanticsInput => '초대 코드 넣기';

  @override
  String get profileSwitchChanged => '이룸이를 바꿨어요';

  @override
  String get profileSwitchTitle => '이룸이 바꾸기';

  @override
  String get profileSwitchLoadFailedFallback => '이룸이 목록을 불러오지 못했어요';

  @override
  String get profileSwitchLoadFailedMessage => '이룸이 목록을 불러오지 못했어요';

  @override
  String profileSwitchSelected(String name) {
    return '$name, 지금 보는 이룸이';
  }

  @override
  String get noticeHideWeek => '일주일간 보지 않기';

  @override
  String noticeHideDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일간 보지 않기',
    );
    return '$_temp0';
  }

  @override
  String noticeLinkOpenFailed(String code) {
    return '링크를 열지 못했어요 ($code)';
  }

  @override
  String get noticeCloseBarrier => '공지 닫기';

  @override
  String get cardPhotoTooLarge => '사진이 너무 커요. 다른 사진을 골라 주세요';

  @override
  String get cardPhotoWrongType => 'JPG나 PNG 사진만 올릴 수 있어요';

  @override
  String get cardPhotoUnreadable => '사진을 읽지 못했어요. 다른 사진을 골라 주세요';

  @override
  String get cardPhotoPickFailed => '사진을 가져오지 못했어요. 다시 해주세요';

  @override
  String get routineLoadingPrepareTitle => '루미가 내용을\n정리하고 있어요';

  @override
  String get routineLoadingGenerateTitle => '루미가 행동 카드를\n만들고 있어요';

  @override
  String get routineStageReviewSituation => '적어 주신 상황을 살펴보고 있어요';

  @override
  String get routineStageTidyEssentials => '꼭 필요한 내용만 정리해요';

  @override
  String get routineStageThinkQuestions => '추가 질문을 생각하고 있어요';

  @override
  String get routineStageReadRoutine => '오늘의 일과를 읽고 있어요';

  @override
  String get routineStageFindItems => '중요한 준비물을 찾고 있어요';

  @override
  String get routineStageOrderSteps => '순서를 정리하고 있어요';

  @override
  String get guardianHomeTodayRoutine => '오늘 일과';

  @override
  String get guardianHomePastRoutine => '지난 일과';

  @override
  String get guardianHomeGoChildScreen => '이룸이 화면으로 가기';

  @override
  String get notificationBellLabel => '알림';

  @override
  String get notificationBellUnreadLabel => '읽지 않은 알림이 있어요';

  @override
  String get notificationTabNotifications => '알림';

  @override
  String get notificationTabNotices => '공지사항';

  @override
  String get notificationDayToday => '오늘';

  @override
  String get notificationDayYesterday => '어제';

  @override
  String get notificationDayEarlier => '이전';

  @override
  String get notificationMarkAllRead => '모두 읽음';

  @override
  String get notificationEmpty => '아직 받은 알림이 없어요';

  @override
  String get notificationNoticeEmpty => '아직 올라온 공지가 없어요';

  @override
  String get notificationNoticeFailed => '공지를 불러오지 못했어요';

  @override
  String get notificationSettingsTitle => '알림 설정';

  @override
  String get notificationSettingAll => '모든 알림 받기';

  @override
  String get notificationSettingRoutineCompleted => '이룸이가 일과를 끝냈을 때';

  @override
  String get notificationSettingRoutineSent => '다른 보호자가 일과를 보냈을 때';

  @override
  String get notificationSettingCoGuardianJoined => '새 보호자가 함께할 때';

  @override
  String get notificationSettingCreditRefilled => '이번 주 크레딧이 채워졌을 때';

  @override
  String get notificationSettingFeedbackResolved => '의견을 처리했을 때';

  @override
  String get notificationSettingTalkCommented => '이야기: 내 글에 댓글이 달렸을 때';

  @override
  String get notificationSettingTalkImported => '이야기: 내 글을 가져갔을 때';

  @override
  String get notificationPermissionOff => '기기 알림이 꺼져 있어요';

  @override
  String get notificationTurnOnDeviceNotification => '켜기';

  @override
  String get notificationSettingSaveFailed => '설정을 저장하지 못했어요';

  @override
  String get notificationSettingLoadFailed => '설정을 불러오지 못했어요';

  @override
  String get notificationListFailed => '알림을 불러오지 못했어요';

  @override
  String get notificationProfileUnavailable => '이 이룸이의 알림은 더 볼 수 없어요';

  @override
  String notificationRoutineCompletedOne(String title) {
    return '\'$title\' 일과를 끝냈어요';
  }

  @override
  String notificationRoutineCompletedMany(int count) {
    return '일과 $count개를 끝냈어요';
  }

  @override
  String get notificationRoutineCompletedNoTitle => '일과를 끝냈어요';

  @override
  String notificationRoutineSent(String title) {
    return '함께하는 보호자가 \'$title\' 일과를 보냈어요';
  }

  @override
  String get notificationRoutineSentNoTitle => '함께하는 보호자가 새 일과를 보냈어요';

  @override
  String get notificationCoGuardianJoined => '새 보호자가 함께하기 시작했어요';

  @override
  String get notificationCreditRefilled => '이번 주 크레딧이 채워졌어요';

  @override
  String get notificationFeedbackResolved => '보내 주신 의견을 처리했어요';

  @override
  String notificationFeedbackQuote(String message) {
    return '“$message”';
  }

  @override
  String get notificationFeedbackSheetBody => '알려 주셔서 고마워요';

  @override
  String notificationFeedbackSentOn(int month, int day) {
    return '$month월 $day일에 보낸 의견';
  }

  @override
  String notificationTalkPostCommented(int count) {
    return '내 글에 댓글이 $count개 달렸어요';
  }

  @override
  String notificationTalkPostImported(int count) {
    return '보호자 $count명이 내 글의 일과를 가져갔어요';
  }

  @override
  String get notificationWeeklyReportReady => '지난주 리포트가 도착했어요';

  @override
  String notificationWeeklyReportPeriod(String range) {
    return '$range 기록을 모았어요';
  }

  @override
  String get notificationAdminMessageFallback => '이룸에서 알려 드려요';

  @override
  String guardianHomeGreeting(String name) {
    return '안녕하세요,\n$name 보호자님 👋🏻';
  }

  @override
  String get guardianHomeSubtitle => '오늘은 어떤 일과를 준비할까요?';

  @override
  String get pinChangeMismatchCreate => '암호가 달라요. 다시 넣어 주세요';

  @override
  String get pinChangeMismatch => '암호가 달라요. 다시 입력해 주세요';

  @override
  String get pinChangeCreateFailedTitle => '비밀암호를 만들지 못했어요';

  @override
  String get pinChangeFailedTitle => '비밀암호를 바꾸지 못했어요';

  @override
  String get pinChangeCreatedSnack => '비밀암호를 만들었어요';

  @override
  String get pinChangeChangedSnack => '비밀암호를 바꿨어요';

  @override
  String get pinChangeVerifyTitle => '지금 비밀암호를\n입력해 주세요';

  @override
  String get pinChangeCreateTitle => '이 기기에서 쓸\n비밀암호를 정해 주세요';

  @override
  String get pinChangeCreateDescription => '비밀암호는 기기마다 따로 정해요\n예전 기기와 같아도 괜찮아요';

  @override
  String get pinModeHint => '보호자모드로 변경할 때 사용하는 암호예요';

  @override
  String get pinChangeEnterTitle => '새 비밀암호를\n입력해 주세요';

  @override
  String get pinChangeCreateConfirmTitle => '암호를 한 번 더\n입력해 주세요';

  @override
  String get pinChangeConfirmTitle => '비밀암호를 한 번 더\n입력해 주세요';

  @override
  String get pinChangeConfirmHint => '이제 곧 비밀암호 변경이 끝나요';

  @override
  String get pinChangeHeaderTitle => '비밀암호 변경하기';

  @override
  String get pinChangeSave => '저장하기';

  @override
  String get pinChangeInputLabel => '암호 넣기';

  @override
  String get rewardSaveFailedTitle => '보상을 저장하지 못했어요';

  @override
  String get rewardSaveFailedFallback => '잠시 후 다시 시도해주세요';

  @override
  String get rewardRemoveLabel => '보상 없애기';

  @override
  String get rewardRemoveConfirmTitle => '보상을 없앨까요?';

  @override
  String get rewardRemoveConfirmAction => '없애기';

  @override
  String get rewardRemovedToast => '보상을 없앴어요';

  @override
  String get rewardRemoveFailedTitle => '보상을 없애지 못했어요';

  @override
  String get rewardWhyTitle => '보상이 왜 필요한가요?';

  @override
  String get rewardWhyDescription => '일과를 마치면 좋은 일이 생긴다는 걸 알면 다음에도 해내고 싶어져요';

  @override
  String get rewardWhyJourneyTitle => '목표는 보상 없이도 스스로 하는 거예요';

  @override
  String get rewardWhyJourneyReward => '보상';

  @override
  String get rewardWhyJourneyRewardWhen => '처음에는';

  @override
  String get rewardWhyJourneyPraise => '칭찬';

  @override
  String get rewardWhyJourneyPraiseWhen => '익숙해지면';

  @override
  String get rewardWhyJourneySelf => '스스로';

  @override
  String get rewardWhyJourneySelfWhen => '해낸 기쁨으로';

  @override
  String get rewardWhyStepsTitle => '이렇게 주면 잘 통해요';

  @override
  String get rewardWhyStepRightAwayTitle => '끝나면 바로';

  @override
  String get rewardWhyStepRightAwayBody => '약속한 일과를 마치자마자 줘요. 늦으면 왜 받는지 잊어요';

  @override
  String get rewardWhyStepSmallTitle => '작게 자주';

  @override
  String get rewardWhyStepSmallBody => '한 달 뒤 선물보다 오늘 줄 수 있는 작은 것이 잘 통해요';

  @override
  String get rewardWhyStepPraiseTitle => '점점 칭찬으로';

  @override
  String get rewardWhyStepPraiseBody => '줄 때마다 칭찬도 함께 해요. 익숙해지면 보상을 조금씩 줄여요';

  @override
  String get rewardWhyOptionalNote => '정하지 않아도 일과는 만들 수 있어요';

  @override
  String get rewardWhyConfirm => '알겠어요';

  @override
  String get rewardHeadlineTitle => '일과가 끝나면\n어떤 보상을 줄까요?';

  @override
  String get rewardHeadlineBody => '일과를 완료하는 데 큰 동기가 될 거예요';

  @override
  String get rewardLater => '나중에 할게요';

  @override
  String get imageStyleChangedSnack => '그림 방식을 바꿨어요';

  @override
  String get imageStyleSaveFailedTitle => '그림 방식을 저장하지 못했어요';

  @override
  String get imageStyleSaveFailedFallback => '잠시 후 다시 시도해주세요';

  @override
  String get imageStyleTitle => '그림 방식';

  @override
  String get routineLoadingBlockedTitle => '지금은 만들 수 없어요';

  @override
  String get routineLoadingPrepareFailed => '질문을 준비하지 못했어요';

  @override
  String get routineLoadingGenerateFailed => '카드를 만들지 못했어요';

  @override
  String get routineLoadingInputNeededTitle => '어떤 일과인지 알려 주세요';

  @override
  String get routineLoadingEditInput => '다시 적기';

  @override
  String routineLoadingPercent(int percent) {
    return '$percent% 진행됐어요';
  }

  @override
  String get routineLoadingRetry => '다시 하기';

  @override
  String get routineLoadingHome => '홈으로';

  @override
  String get draftRoutinesTitle => '임시저장';

  @override
  String get draftRoutinesLoadFailedFallback => '임시저장을 불러오지 못했어요';

  @override
  String get draftRoutinesDeleteLabel => '임시저장 지우기';

  @override
  String get draftRoutinesDeleteConfirmTitle => '임시저장을 지울까요?';

  @override
  String get draftRoutinesDeleteAction => '지우기';

  @override
  String get draftRoutinesDeleteFailedTitle => '임시저장을 지우지 못했어요';

  @override
  String get draftRoutinesDeleteFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get draftRoutinesRewardUnset => '보상 아직 안 정했어요';

  @override
  String get draftRoutinesRewardLabel => '완료 시';

  @override
  String get draftRoutinesResume => '이어서';

  @override
  String get draftRoutinesEmptyTitle => '만들다 만 일과가 없어요';

  @override
  String get draftRoutinesEmptyBody => '일과를 만들다 그만두면 여기에 남아요';

  @override
  String get cardReviewDeleteConfirmTitle => '카드를 지울까요?';

  @override
  String get cardReviewDeleteAction => '지우기';

  @override
  String get cardReviewSoundFailedTitle => '소리를 재생하지 못했어요';

  @override
  String get cardReviewSoundFailedFallback => '기기 소리를 켜고 다시 눌러주세요';

  @override
  String get cardReviewSaveFailedTitle => '일과를 저장하지 못했어요';

  @override
  String get cardReviewSaveFailedFallback => '잠시 후 다시 시도해주세요';

  @override
  String get cardReviewEditFailedTitle => '고친 내용을 저장하지 못했어요';

  @override
  String get cardReviewEditFailedFallback => '잠시 후 다시 시도해주세요';

  @override
  String get cardReviewAddFailedTitle => '카드를 추가하지 못했어요';

  @override
  String get cardReviewAddFailedFallback => '잠시 후 다시 시도해주세요';

  @override
  String get cardImageGeneratingLabel => '그림을 만들고 있어요';

  @override
  String get cardImageNoCreditToast =>
      '크레딧이 모자라 기본 그림을 넣었어요. 이 카드 수정에서 AI 그림을 그릴 수 있어요';

  @override
  String get cardImageUnavailableToast => '그림을 만들지 못해 기본 그림을 넣었어요';

  @override
  String get cardImageMissingAfterCreateToast =>
      '그림을 만들지 못한 카드는 기본 그림으로 넣었어요. 이 카드 수정에서 AI 그림을 그릴 수 있어요';

  @override
  String get cardReviewReorderDone => '완료';

  @override
  String get cardReviewSave => '저장하기';

  @override
  String get cardReviewSendToElumi => '이룸이에게 보내기';

  @override
  String get routineInputTitle => '오늘은 어떤 준비가\n필요한가요?';

  @override
  String get routineInputHint => '평소 이야기하듯 입력해주세요';

  @override
  String get routineInputGuideTitle => '이렇게 적으면 좋아요';

  @override
  String get routineInputExampleReplaced => '예시로 바꿨어요';

  @override
  String get commonUndo => '되돌리기';

  @override
  String get routineInputPrivacyNotice => '이름, 학교, 병원, 진단명 같은 개인정보는 적지 말아 주세요';

  @override
  String get guardianSettingsLogoutConfirmTitle => '로그아웃할까요?';

  @override
  String get guardianSettingsWithdrawConfirmTitle => '회원탈퇴할까요?';

  @override
  String get guardianSettingsWithdrawConfirmMessage =>
      '만든 일과와 모은 별이 모두 사라져요\n다시 로그인해도 되돌릴 수 없어요';

  @override
  String get guardianSettingsWithdrawConfirmAction => '탈퇴하기';

  @override
  String get guardianSettingsWithdrawFailedTitle => '탈퇴하지 못했어요';

  @override
  String get guardianSettingsWithdrawFailedFallback => '잠시 후 다시 시도해주세요';

  @override
  String get guardianSettingsWithdrawAppStoreSubscriptionNotice =>
      'Pro 구독은 탈퇴해도 이어져요\n앱스토어에서\n직접 해지해 주세요';

  @override
  String get guardianSettingsWithdrawGooglePlaySubscriptionNotice =>
      '탈퇴하면 플레이스토어 Pro 구독의\n다음 결제를 멈춰요';

  @override
  String get guardianSettingsWithdrawProNotice => 'Pro도 함께 사라져요';

  @override
  String guardianSettingsWithdrawProGiftNotice(String date) {
    return '$date까지 쓸 수 있는\nPro 선물도 사라져요';
  }

  @override
  String get guardianSettingsWithdrawProTrialNotice => 'Pro 체험도 함께 사라져요';

  @override
  String guardianSettingsWithdrawCreditsNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
    );
    return '남은 크레딧 $_temp0도 사라져요';
  }

  @override
  String guardianSettingsWithdrawCreditsWithPurchasedNotice(
    int count,
    int purchased,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
    );
    String _temp1 = intl.Intl.pluralLogic(
      purchased,
      locale: localeName,
      other: '$purchased개',
    );
    return '남은 크레딧 $_temp0도 사라져요\n산 크레딧 $_temp1도 들어 있어요';
  }

  @override
  String get guardianSettingsWithdrawCreditsUnknownNotice => '남은 크레딧도 모두 사라져요';

  @override
  String get guardianSettingsWithdrawAppStoreStepTitle => '앱스토어 구독을 먼저 해지해 주세요';

  @override
  String get guardianSettingsWithdrawAppStoreStepMessage =>
      '탈퇴만 하면 결제가 이어져요\n해지하지 않아도 탈퇴는 할 수 있어요';

  @override
  String get guardianSettingsWithdrawAppStoreStepContinue => '계속하기';

  @override
  String get guardianSettingsWithdrawDone => '탈퇴했어요. 그동안 이룸을 써 주셔서 고마워요';

  @override
  String get guardianSettingsWithdrawTypeTitle => '한 번 더 확인할게요';

  @override
  String guardianSettingsWithdrawTypeMessage(String phrase) {
    return '아래 칸에 \'$phrase\'라고\n똑같이 입력해 주세요';
  }

  @override
  String get guardianSettingsWithdrawTypePhrase => '회원탈퇴';

  @override
  String get guardianSettingsWithdrawTypeAction => '탈퇴하기';

  @override
  String get guardianSettingsTitle => '설정';

  @override
  String get guardianSettingsPeople => '함께하는 사람';

  @override
  String get guardianSettingsDrafts => '임시저장';

  @override
  String get guardianSettingsPinChange => '비밀암호 변경하기';

  @override
  String get guardianSettingsTerms => '약관 및 개인정보처리방침';

  @override
  String get guardianSettingsFeedback => '의견 보내기';

  @override
  String get feedbackTitle => '의견 보내기';

  @override
  String get feedbackHint => '불편했던 점을 편하게 적어 주세요';

  @override
  String get feedbackIncludeLog => '앱 상태 기록과 기기 정보 보내기';

  @override
  String get feedbackSend => '보내기';

  @override
  String get feedbackSent => '의견을 보냈어요';

  @override
  String get feedbackFailedTitle => '의견을 보내지 못했어요';

  @override
  String get feedbackFailedFallback => '적은 글은 그대로 있어요. 잠시 후 다시 보내 주세요';

  @override
  String get guardianSettingsLogout => '로그아웃';

  @override
  String get guardianSettingsWithdraw => '회원탈퇴';

  @override
  String get guardianSettingsLinkConnected => '이룸이 기기';

  @override
  String get guardianSettingsLinkConnect => '이룸이 기기 연결하기';

  @override
  String get guardianSettingsLinkStatus => '연결됨';

  @override
  String get guardianSettingsProfileSwitch => '이룸이 바꾸기';

  @override
  String get guardianSettingsHaptic => '카드 체크 진동';

  @override
  String get guardianSettingsPraiseSound => '카드 체크 칭찬 소리';

  @override
  String get guardianSettingsScreenAwake => '카드 볼 때 화면 켜 두기';

  @override
  String get questionMakeCards => '카드 만들기';

  @override
  String get questionCustomAdd => '+ 직접 입력하기';

  @override
  String get questionCustomHint => '직접 적어주세요';

  @override
  String get questionCustomClose => '직접 입력 닫기';

  @override
  String questionClearLabel(String label) {
    return '$label 지우기';
  }

  @override
  String cardReviewMadeOneAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '한 장에 행동 하나씩, 카드 $count장을 만들었어요',
    );
    return '$_temp0';
  }

  @override
  String get cardReviewRewardLead => '완료 시 ';

  @override
  String get cardReviewRewardSet => '보상 정하기';

  @override
  String get cardReviewReorderHint => '카드를 길게 눌러 순서를 바꿀 수 있어요';

  @override
  String get cardReviewToolReorder => '순서 변경';

  @override
  String get cardReviewToolEdit => '이 카드 고치기';

  @override
  String get cardReviewToolAdd => '카드 추가';

  @override
  String get cardReviewReorderTitle => '카드 순서 변경';

  @override
  String get cardReviewReorderCancel => '순서 변경 취소';

  @override
  String get cardReviewEmptyTitle => '만들어진 카드가 없어요';

  @override
  String get cardReviewEmptyBody => '일과를 처음부터 다시 만들어 주세요';

  @override
  String get cardReviewEmptyAction => '다시 만들기';

  @override
  String get cardMoveForward => '앞으로 옮기기';

  @override
  String get cardMoveBackward => '뒤로 옮기기';

  @override
  String get cardSpeakStop => '읽기 멈추기';

  @override
  String get cardSpeak => '소리로 듣기';

  @override
  String get cardDeleteLabel => '이 카드 지우기';

  @override
  String get cardAddPhoto => '사진 추가';

  @override
  String get cardViewerBarrierLabel => '카드 닫기';

  @override
  String get cardViewerSoundFailedTitle => '소리를 재생하지 못했어요';

  @override
  String get cardViewerSoundFailedFallback => '기기 소리를 켜고 다시 눌러주세요';

  @override
  String get cardViewerClose => '카드 닫기';

  @override
  String get cardEditAddTitle => '카드 추가하기';

  @override
  String get cardEditTitle => '카드 고치기';

  @override
  String get cardEditLeaveTitle => '고친 글을 저장할까요?';

  @override
  String get cardEditLeaveDiscard => '저장 안 함';

  @override
  String get cardEditLeaveSave => '저장하기';

  @override
  String get cardEditFieldTitle => '제목';

  @override
  String get cardEditTitleHint => '카드 제목을 적어 주세요';

  @override
  String get cardEditFieldDescription => '설명';

  @override
  String get cardEditDescriptionHint => '카드 설명을 적어 주세요';

  @override
  String get cardEditAddAction => '추가하기';

  @override
  String get cardEditDoneAction => '완료';

  @override
  String get cardPhotoPermissionTake => '사진 찍기';

  @override
  String get cardPhotoPermissionGallery => '갤러리에서 고르기';

  @override
  String get cardPhotoPermissionOpenSettings => '설정 열기';

  @override
  String get cardPhotoPermissionCameraTitle => '카메라를 쓸 수 없어요';

  @override
  String get cardPhotoPermissionGalleryTitle => '사진을 볼 수 없어요';

  @override
  String get cardPhotoPermissionCameraBody => '기기 설정에서 카메라를 켜면 사진을 찍을 수 있어요';

  @override
  String get cardPhotoPermissionGalleryBody => '기기 설정에서 사진 접근을 켜면 고를 수 있어요';

  @override
  String get cardPhotoSettingsFailedTitle => '설정을 열지 못했어요';

  @override
  String get cardPhotoSettingsFailedFallback => '기기 설정에서 직접 켜 주세요';

  @override
  String get cardPhotoSourceTake => '사진 찍기';

  @override
  String get cardPhotoSourceGallery => '갤러리에서 고르기';

  @override
  String cardPhotoUploadFailedDialog(String message) {
    return '사진을 올리지 못했어요.\n$message';
  }

  @override
  String get cardPhotoChange => '사진 바꾸기';

  @override
  String get cardPhotoUploading => '사진을 올리고 있어요';

  @override
  String get cardPhotoUploadFailed => '사진을 올리지 못했어요';

  @override
  String get cardPhotoRetry => '다시 하기';

  @override
  String get creditCardTitle => '이번 주 AI 생성';

  @override
  String get creditCardTitleMonth => '이번 달 AI 생성';

  @override
  String get creditCardLoading => '이번 주 AI 생성 사용량을 불러오고 있어요';

  @override
  String get creditCardLoadingMonth => '이번 달 AI 생성 사용량을 불러오고 있어요';

  @override
  String get creditCardLoadFailed => '사용량을 불러오지 못했어요';

  @override
  String get creditGenerating => '일과를 만들고 있어요';

  @override
  String get creditExhausted => '이번 주 크레딧을 모두 사용했어요';

  @override
  String get creditExhaustedMonth => '이번 달 크레딧을 모두 사용했어요';

  @override
  String get creditExhaustedStillOk => '만든 일과 보기와 직접 고치기는 계속 할 수 있어요';

  @override
  String get creditInfoLabel => 'AI 크레딧 안내';

  @override
  String creditAmountLeft(int available, int weekly) {
    return '$available / $weekly 크레딧 남음';
  }

  @override
  String creditAmountRest(int weekly) {
    return ' / $weekly 크레딧 남음';
  }

  @override
  String aiCreditResetLine(String reset) {
    return '$reset에 다시 채워져요';
  }

  @override
  String get routineCreateButton => '새로운 일과 만들기';

  @override
  String get routineSwipeDelete => '일과 지우기';

  @override
  String get routineSwipeEdit => '일과 수정';

  @override
  String get routineFlowHomeLabel => '홈으로 가기';

  @override
  String get routineFlowDraftLabel => '임시저장';

  @override
  String get routineFlowLeaveStay => '계속 만들기';

  @override
  String get routineFlowLeaveConfirm => '나가기';

  @override
  String get routineLeaveDiscardTitle => '일과 만들기를 그만둘까요?';

  @override
  String get routineLeaveDiscardMessage => '지금 나가면 적은 내용은 남지 않아요';

  @override
  String get routineLeaveDraftWhenReadyTitle => '임시저장에 두고 나갈까요?';

  @override
  String get routineLeaveDraftWhenReadyMessage =>
      '카드가 다 만들어지면 임시저장에 남아요\n내 정보에서 이어서 만들 수 있어요';

  @override
  String get routineLeaveDraftTitle => '임시저장에 두고 나갈까요?';

  @override
  String get routineLeaveDraftMessage => '내 정보의 임시저장에서\n이어서 만들 수 있어요';

  @override
  String get routineLeaveDraftSavedToast => '임시저장에 남겨 두었어요';

  @override
  String get routineLeaveEditTitle => '저장하지 않고 나갈까요?';

  @override
  String get routineLeaveEditMessage => '뺀 카드는 저장하기를 눌러야 빠져요';

  @override
  String get routineTileRewardLabel => '완료 시';

  @override
  String get routineTileRerun => '일과 다시하기';

  @override
  String get routineDetailReorderFailedTitle => '순서를 저장하지 못했어요';

  @override
  String get routineDetailReorderFailedFallback => '잠시 후 다시 시도해주세요';

  @override
  String get routineDetailRerun => '일과 다시하기';

  @override
  String get routineDetailEdit => '카드 고치기';

  @override
  String get routineDetailRewardEditLabel => '보상 고치기';

  @override
  String get routineDetailRewardAdd => '보상 정하기';

  @override
  String get routineDetailRewardLabel => '보상';

  @override
  String get routineDetailRepeatLabel => '반복';

  @override
  String routineDetailTodayProgress(int done, int total) {
    return '오늘 $done/$total 했어요';
  }

  @override
  String routineDetailPastProgress(int done, int total) {
    return '$done/$total 했어요';
  }

  @override
  String get routineDetailFinishedToday => '다 끝낸 일과예요';

  @override
  String get routineDetailOpenHint => '눌러서 카드 크게 보기';

  @override
  String get rewardInputHint => '예) 유튜브 10분 보기';

  @override
  String get todayRoutineReorderFailedTitle => '순서를 저장하지 못했어요';

  @override
  String get todayRoutineReorderFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get todayRoutineDeleteConfirmTitle => '일과를 지울까요?';

  @override
  String get todayRoutineStartedTitle => '이룸이가 시작한 일과예요';

  @override
  String get todayRoutineStartedMessage => '한 일이 기록으로 남도록 지울 수 없어요';

  @override
  String get todayRoutineDeleteAction => '지우기';

  @override
  String get todayRoutineDeleteFailedTitle => '일과를 지우지 못했어요';

  @override
  String get todayRoutineDeleteFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get todayRoutineLoadFailedFallback => '일과를 불러오지 못했어요';

  @override
  String get todayRoutineRerunFailedTitle => '일과를 다시 만들지 못했어요';

  @override
  String get todayRoutineRerunFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String todayRoutineCopied(String title, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '$title$_temp0 오늘 일과에 담았어요';
  }

  @override
  String get todayRoutinePastLoadFailedFallback => '지난 일과를 불러오지 못했어요';

  @override
  String get todayRoutinePastEmpty => '지난 일과가 없어요';

  @override
  String get homeCoachCreate => '이룸이가 할 *새로운\n일과를 만들 수 있어요*';

  @override
  String get homeCoachSwipe => '일과를 *왼쪽으로 밀면*\n*수정하거나 지울* 수 있어요';

  @override
  String get homeCoachSwitch => '캐릭터 아이콘을 누르면\n*이룸이모드로 바꿀 수 있어요*';

  @override
  String childHomeGreeting(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이', 'other': '가'});
    return '오늘 $name$_temp0\n할 일들이에요. 힘내봐요!';
  }

  @override
  String childHomeEmptyTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이의', 'other': '의'});
    return '아직 $name$_temp0\n일과가 없어요';
  }

  @override
  String get childHomeEmptyHint => '보호자 화면에서 일과를 만들 수 있어요';

  @override
  String get childHomeEmptyHintDevice => '보호자 기기에서 일과를 만들 수 있어요';

  @override
  String get childHomeToGuardianLabel => '보호자 화면으로 가기';

  @override
  String get childHomeSettingsLabel => '설정 열기';

  @override
  String get childHomeRewardPrefix => '다하면';

  @override
  String childStarsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개의 별을 얻었어요\n할 일을 해내고 별을 더 찾아봐요!',
    );
    return '$_temp0';
  }

  @override
  String childStarsSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '별 $count개 모았어요',
    );
    return '$_temp0';
  }

  @override
  String childCardPagerLabel(int total, int index) {
    return '카드 $total장 중 $index번째';
  }

  @override
  String get childDetailSoundFailedTitle => '소리를 재생하지 못했어요';

  @override
  String get childDetailCheckLabel => '다 했어요';

  @override
  String get rewardBannerPrefix => '다하면 ';

  @override
  String get rewardLumiTitle => '축하해요!';

  @override
  String rewardLumiMessage(String name) {
    return '할 일을 해내서 루미가\n$name에게 별을 가져왔어요';
  }

  @override
  String get rewardLumiButton => '오예!';

  @override
  String get rewardPopoTitle => '잘했어요!';

  @override
  String rewardPopoMessage(String name) {
    return '포포가 $name에게\n축하의 선물로 큰 별을 가져왔어요';
  }

  @override
  String get rewardPopoButton => '좋아요!';

  @override
  String get rewardRuruTitle => '멋져요!';

  @override
  String rewardRuruMessage(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이', 'other': '가'});
    return '$name$_temp0 할 일을 해내서\n루루가 선물을 가져왔다고 해요';
  }

  @override
  String get rewardRuruButton => '신난다!';

  @override
  String get routineDoneTitle => '일과를 끝냈어요!';

  @override
  String routineDoneMessage(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '할 일을 모두 해낸\n$name$_temp0 위해 준비했어요';
  }

  @override
  String routineDoneMessageNoReward(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이', 'other': '가'});
    return '할 일을 모두 해낸\n$name$_temp0 정말 멋져요';
  }

  @override
  String get routineDoneButton => '해냈어요!';

  @override
  String get routineDoneRewardCaption => '오늘의 보상';

  @override
  String get modeSwitchToChild => '암호를 입력하면 이룸이 화면으로 바뀌어요';

  @override
  String get modeSwitchToGuardian => '암호를 입력하면 보호자 화면으로 바뀌어요';

  @override
  String get modeSwitchTitle => '비밀암호를 입력해 주세요';

  @override
  String get modeSwitchMismatch => '암호가 달라요. 다시 넣어 주세요';

  @override
  String get modeSwitchPinLabel => '암호 넣기';

  @override
  String get pinForgotLink => '비밀암호를 잊었어요';

  @override
  String get pinForgotTitle => '비밀암호가 생각나지 않나요?';

  @override
  String get pinForgotMessage => '보호자 계정으로 다시 로그인하면\n새 비밀암호를 정할 수 있어요';

  @override
  String get pinForgotRelogin => '다시 로그인';

  @override
  String get modeSwitchReadFailedTitle => '암호를 확인하지 못했어요';

  @override
  String get modeSwitchReadFailedFallback => '잠시 후 다시 해 주세요';

  @override
  String get modeSwitchBlockedTitle => '보호자 기기에서\n열어 주세요';

  @override
  String get modeSwitchBlockedDescription => '이 기기에서는 보호자 화면을 열 수 없어요';

  @override
  String get modeSwitchBlockedBack => '돌아가기';

  @override
  String get installationRetryTitle => '잠깐 문제가 생겼어요';

  @override
  String get installationRetryMessage => '기기 정보를 확인하지 못했어요. 다시 해볼까요?';

  @override
  String get installationRetryButton => '다시 시도';

  @override
  String get issuedCodeCopyButton => '코드 복사하기';

  @override
  String get issuedCodeCopied => '코드를 복사했어요';

  @override
  String get issuedCodeCopyFailedTitle => '복사하지 못했어요';

  @override
  String get issuedCodeCopyFailedFallback => '화면에 보이는 코드를 직접 알려 주세요';

  @override
  String linkShareMessage(int minutes, String url, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분',
    );
    return '이룸이가 쓸 기기를 연결해요. 그 기기에서 아래 링크를 누르면 이룸 앱에 연결 코드가 채워져요.\n연결 코드는 $_temp0 동안만 쓸 수 있어요.\n\n$url\n\n링크가 열리지 않으면 앱에서 직접 넣어주세요.\n연결 코드 $code';
  }

  @override
  String get linkRejectedAlreadyLinked => '이미 연결된 기기예요';

  @override
  String get linkRejectedOnGuardianPhone => '이룸이 기기에서 열어주세요';

  @override
  String get myCreditTitle => '내 크레딧';

  @override
  String get myCreditKindPeriodicWeek => '주간';

  @override
  String get myCreditKindPeriodicMonth => '월간';

  @override
  String get myCreditKindBonus => '보너스';

  @override
  String get myCreditKindPurchased => '산 크레딧';

  @override
  String get myCreditSubscribeLabel => '구독하면';

  @override
  String get myCreditSubscribeBody => 'AI 그림도 그리고 일과도 알아서 보내요';

  @override
  String get myCreditPackLabelFree => '크레딧만 따로 사기';

  @override
  String get myCreditPackLabelPro => '크레딧 더 사기';

  @override
  String get creditGetMore => '크레딧 더 받기';

  @override
  String myCreditPackDiscount(int percent) {
    return '-$percent%';
  }

  @override
  String myCreditPackBuy(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개 사기',
    );
    return '$_temp0 ($price)';
  }

  @override
  String get myCreditPackNoExpiryNote => '구매한 크레딧은 기간 제한이 없어요';

  @override
  String get myCreditPackPriceFailed => '크레딧 값을 불러오지 못했어요';

  @override
  String myCreditPackTileLabel(int count, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '크레딧 $count개',
    );
    return '$_temp0, $price';
  }

  @override
  String get myCreditPurchaseRecheckTitle => '크레딧을 아직 받지 못했어요';

  @override
  String get myCreditPurchaseRecheckBody => '결제는 끝났어요. 다시 결제하지 않고 확인만 하면 돼요';

  @override
  String get creditHistoryTitle => '크레딧 사용 내역';

  @override
  String get creditMineLink => '내 크레딧 보기';

  @override
  String creditHistoryDay(int month, int day) {
    return '$month월 $day일';
  }

  @override
  String creditHistoryDetail(String kind, String time) {
    return '$kind・$time';
  }

  @override
  String get creditHistoryKindRoutineText => '일과 글 만들기';

  @override
  String creditHistoryKindCardImages(int count) {
    return '카드 그림 $count장';
  }

  @override
  String get creditHistoryKindCardImage => '카드 그림 만들기';

  @override
  String get creditHistoryKindImageRegenerate => '카드 그림 다시 만들기';

  @override
  String get creditHistoryFree => '크레딧 없이';

  @override
  String get creditHistoryKindWeeklyGrant => '이번 주 크레딧을 채워드렸어요';

  @override
  String get creditHistoryKindAdReward => '광고를 보고 받았어요';

  @override
  String get creditHistoryKindAdminBonus => '운영에서 보너스를 드렸어요';

  @override
  String get creditHistoryKindOtherGrant => '크레딧을 받았어요';

  @override
  String get creditHistoryExpiredWeekTitle => '지난 주 크레딧 정리';

  @override
  String get creditHistoryExpiredMonthTitle => '지난 달 크레딧 정리';

  @override
  String get creditHistoryExpiredWeekReason => '안 쓴 주간 크레딧은 넘어가지 않아요';

  @override
  String get creditHistoryExpiredMonthReason => '안 쓴 월간 크레딧은 넘어가지 않아요';

  @override
  String get creditHistoryAdjustedTitle => '크레딧 조정';

  @override
  String get creditHistoryAdjustedReason => '환불이나 운영 조정이에요';

  @override
  String get creditHistoryKindUnknownSpend => '크레딧을 썼어요';

  @override
  String get creditHistoryEmptyTitle => '아직 사용한 크레딧이 없어요';

  @override
  String get creditHistoryEmptyBody => '일과를 만들면 여기에 기록돼요';

  @override
  String get creditHistoryLoadFailed => '사용 내역을 불러오지 못했어요';

  @override
  String get creditHistoryMoreFailed => '더 불러오지 못했어요';

  @override
  String get reminderRowLabel => '일과 알림';

  @override
  String get reminderRowOff => '알림 없음';

  @override
  String reminderRowDaily(String time) {
    return '매일 $time에 알려요';
  }

  @override
  String reminderRowOnce(String time) {
    return '$time에 한 번 알려요';
  }

  @override
  String get reminderSheetTitle => '언제 알려 드릴까요?';

  @override
  String get reminderSheetBody => '정한 시각에 이 기기로 알림이 와요';

  @override
  String get reminderRepeatDaily => '매일 같은 시각에 알리기';

  @override
  String get reminderTurnOn => '알림 켜기';

  @override
  String get reminderUpdate => '알림 시각 바꾸기';

  @override
  String get reminderTurnOff => '알림 끄기';

  @override
  String get reminderSavedToast => '알림을 맞췄어요';

  @override
  String get reminderClearedToast => '알림을 껐어요';

  @override
  String get reminderPermissionDeniedTitle => '알림이 꺼져 있어요';

  @override
  String get reminderPermissionDeniedBody =>
      '기기 설정에서 이룸 알림을 허용하면 일과 시간을 알려 드려요';

  @override
  String get reminderFailedTitle => '알림을 맞추지 못했어요';

  @override
  String get reminderFailedBody => '잠시 후 다시 해 주세요';

  @override
  String get reminderChannelName => '일과 알림';

  @override
  String get reminderNotificationTitle => '이룸';

  @override
  String reminderNotificationBody(String routineTitle) {
    return '$routineTitle 할 시간이에요';
  }

  @override
  String get routineTemplateOpen => '예시 보기';

  @override
  String get routineImageStylePillLabel => '카드 그림';

  @override
  String routineImageStylePillSemantics(String style) {
    return '카드 그림 방식 $style, 눌러서 바꾸기';
  }

  @override
  String get routineTemplateSheetTitle => '예시 일과';

  @override
  String get routineTemplateSheetBody => '고르면 입력칸에 채워 드려요. 이룸이에게 맞게 고쳐서 보내세요';

  @override
  String get routineTemplateBeginnerBadge => '처음이라면 추천';

  @override
  String get routineTemplateCategorySelfCare => '생활 습관';

  @override
  String get routineTemplateCategorySelfCareHint => '양치, 세수, 옷 입기';

  @override
  String get routineTemplateCategoryDailyFlow => '하루 순서';

  @override
  String get routineTemplateCategoryDailyFlowHint =>
      '아침 준비, 하교 후, 잠자리 (여러 일을 차례로)';

  @override
  String get routineTemplateCategoryHousehold => '집안일';

  @override
  String get routineTemplateCategoryHouseholdHint => '방 정리, 그릇 치우기, 빨래 개기';

  @override
  String get routineTemplateCategoryCommunity => '바깥 활동';

  @override
  String get routineTemplateCategoryCommunityHint => '버스 타기, 물건 사기, 병원 가기';

  @override
  String get routineTemplateCategoryLearning => '공부';

  @override
  String get routineTemplateCategoryLearningHint => '숙제 시작, 이름 쓰기, 책 읽기';

  @override
  String get routineTemplateCategoryFeelings => '감정과 관계';

  @override
  String get routineTemplateCategoryFeelingsHint => '감정 카드, 인사, 차례 기다리기';

  @override
  String get routineTemplateBrushTeethText => '양치하기';

  @override
  String get routineTemplateBrushTeethPrompt =>
      '이룸이가 혼자 양치를 해 보게 하고 싶어. 칫솔과 치약 꺼내기, 양치컵에 물 받기, 이 닦기, 헹구기, 정리하기까지 순서대로 알려 줘';

  @override
  String get routineTemplateWashFaceText => '세수하기';

  @override
  String get routineTemplateWashFacePrompt =>
      '이룸이가 아침에 혼자 세수를 해 보게 하고 싶어. 물 틀기, 얼굴 적시기, 비누 거품 내기, 헹구기, 수건으로 닦기, 로션 바르기까지 알려 줘';

  @override
  String get routineTemplateGetDressedText => '혼자 옷 입기';

  @override
  String get routineTemplateGetDressedPrompt =>
      '이룸이가 혼자 옷을 입어 보게 하고 싶어. 러닝셔츠, 티셔츠, 바지, 양말 순서로 하나씩 입는 걸 알려 줘';

  @override
  String get routineTemplateEatMealText => '밥 먹기';

  @override
  String get routineTemplateEatMealPrompt =>
      '이룸이가 식사 시간에 스스로 해 보게 하고 싶어. 물 마시기, 자기 수저와 그릇 가져가기, 앉아서 먹기, 다 먹은 그릇 갖다 놓기까지 알려 줘';

  @override
  String get routineTemplateBathTimeText => '목욕하기';

  @override
  String get routineTemplateBathTimePrompt =>
      '이룸이가 목욕을 순서대로 해 보게 하고 싶어. 옷 벗기, 몸에 물 적시기, 머리 감기, 몸 씻기, 헹구기, 수건으로 닦고 옷 입기까지 알려 줘';

  @override
  String get routineTemplateMorningRoutineText => '아침 등교 준비';

  @override
  String get routineTemplateMorningRoutinePrompt =>
      '이룸이가 아침에 일어나서 학교 갈 때까지 할 일을 순서대로 하게 하고 싶어. 일어나기, 화장실 가기, 밥 먹기, 세수와 양치, 옷 입기, 가방 메고 신발 신기까지 알려 줘';

  @override
  String get routineTemplateAfterSchoolText => '학교 다녀와서';

  @override
  String get routineTemplateAfterSchoolPrompt =>
      '이룸이가 학교에서 돌아오면 스스로 할 일을 하게 하고 싶어. 신발 정리하기, 손 씻기, 가방 제자리에 두기, 간식 먹기, 쉬는 시간 갖기까지 알려 줘';

  @override
  String get routineTemplateBedtimeText => '자기 전 준비';

  @override
  String get routineTemplateBedtimePrompt =>
      '이룸이가 잠들기 전에 할 일을 순서대로 하게 하고 싶어. 양치하기, 잠옷 입기, 내일 가방 챙기기, 불 끄고 눕기까지 알려 줘';

  @override
  String get routineTemplateGoingOutText => '외출 준비';

  @override
  String get routineTemplateGoingOutPrompt =>
      '이룸이가 밖에 나가기 전에 스스로 준비하게 하고 싶어. 화장실 다녀오기, 겉옷 입기, 물통과 휴대폰 챙기기, 신발 신기, 문 앞에서 기다리기까지 알려 줘';

  @override
  String get routineTemplateTidyRoomText => '방 정리하기';

  @override
  String get routineTemplateTidyRoomPrompt =>
      '이룸이가 놀고 난 뒤 방을 스스로 정리하게 하고 싶어. 장난감 모으기, 상자에 넣기, 책 꽂기, 옷 걸기까지 알려 줘';

  @override
  String get routineTemplateClearDishesText => '먹은 그릇 정리하기';

  @override
  String get routineTemplateClearDishesPrompt =>
      '이룸이가 밥을 다 먹고 그릇을 스스로 치우게 하고 싶어. 남은 음식 모으기, 그릇 들고 가기, 싱크대에 넣기, 식탁 닦기까지 알려 줘';

  @override
  String get routineTemplateFoldLaundryText => '빨래 개기';

  @override
  String get routineTemplateFoldLaundryPrompt =>
      '이룸이가 마른 빨래를 개서 정리해 보게 하고 싶어. 빨래 가져오기, 양말 짝 맞추기, 수건 접기, 옷 개기, 서랍에 넣기까지 알려 줘';

  @override
  String get routineTemplateTakeOutTrashText => '쓰레기 버리기';

  @override
  String get routineTemplateTakeOutTrashPrompt =>
      '이룸이가 쓰레기를 나눠서 버리는 걸 해 보게 하고 싶어. 쓰레기 모으기, 종이와 플라스틱 나누기, 봉투 묶기, 정해진 곳에 버리기까지 알려 줘';

  @override
  String get routineTemplateRideBusText => '버스 타기';

  @override
  String get routineTemplateRideBusPrompt =>
      '이룸이가 혼자 버스를 타 보는 연습을 하고 싶어. 정류장에서 번호 확인하기, 줄 서기, 교통카드 찍기, 자리에 앉기, 내릴 곳에서 벨 누르기까지 알려 줘';

  @override
  String get routineTemplateBuyItemText => '편의점에서 물건 사기';

  @override
  String get routineTemplateBuyItemPrompt =>
      '이룸이가 편의점에서 혼자 물건을 사 보게 하고 싶어. 살 물건 찾기, 계산대에 줄 서기, 물건 올려놓기, 카드나 돈 내기, 영수증 받고 인사하기까지 알려 줘';

  @override
  String get routineTemplateUseElevatorText => '엘리베이터로 층 찾아가기';

  @override
  String get routineTemplateUseElevatorPrompt =>
      '이룸이가 엘리베이터를 타고 정한 층에 혼자 가 보게 하고 싶어. 버튼 누르기, 문 열리면 타기, 숫자 버튼 누르기, 층 숫자 보기, 내리기까지 알려 줘';

  @override
  String get routineTemplateHospitalVisitText => '병원 다녀오기';

  @override
  String get routineTemplateHospitalVisitPrompt =>
      '이룸이가 병원에 가서 순서대로 진료를 받게 하고 싶어. 접수하기, 대기실에서 기다리기, 이름 부르면 들어가기, 진료 받기, 약 받고 인사하기까지 알려 줘';

  @override
  String get routineTemplateStartHomeworkText => '숙제 시작하기';

  @override
  String get routineTemplateStartHomeworkPrompt =>
      '이룸이가 숙제를 스스로 시작해서 끝내 보게 하고 싶어. 책상에 앉기, 공책과 연필 꺼내기, 숙제 하기, 다 하면 보여 주기, 가방에 넣기까지 알려 줘';

  @override
  String get routineTemplateWriteNameText => '이름 쓰기 연습';

  @override
  String get routineTemplateWriteNamePrompt =>
      '이룸이가 연필을 바르게 잡고 자기 이름을 써 보게 하고 싶어. 연필 잡기, 종이 놓기, 이름 따라 쓰기, 혼자 써 보기, 정리하기까지 알려 줘';

  @override
  String get routineTemplateCountObjectsText => '수 세기 놀이';

  @override
  String get routineTemplateCountObjectsPrompt =>
      '이룸이가 물건을 하나씩 짚으며 수를 세는 연습을 하고 싶어. 물건 늘어놓기, 하나씩 손가락으로 짚기, 소리 내어 세기, 다 센 수 말하기까지 알려 줘';

  @override
  String get routineTemplateReadBookText => '책 읽는 시간';

  @override
  String get routineTemplateReadBookPrompt =>
      '이룸이가 책 읽는 시간을 스스로 가져 보게 하고 싶어. 책 고르기, 자리에 앉기, 한 쪽씩 넘기며 보기, 다 읽으면 책꽂이에 꽂기까지 알려 줘';

  @override
  String get routineTemplateEmotionCardText => '화가 날 때 감정 카드 꺼내기';

  @override
  String get routineTemplateEmotionCardPrompt =>
      '이룸이가 친구 때문에 화가 날 때 소리 지르거나 밀지 않고 감정 카드를 꺼내 보여 주게 하고 싶어. 멈추기, 주머니에서 감정 카드 꺼내기, 지금 기분 카드 고르기, 선생님께 보여 주기까지 알려 줘';

  @override
  String get routineTemplatePlayNicelyText => '친구와 사이좋게 놀기';

  @override
  String get routineTemplatePlayNicelyPrompt =>
      '이룸이가 친구와 사이좋게 노는 연습을 하고 싶어. 같이 놀자고 말하기, 장난감 나눠 쓰기, 차례 지키기, 끝나면 고마워 말하기까지 알려 줘';

  @override
  String get routineTemplateGreetingText => '인사하기';

  @override
  String get routineTemplateGreetingPrompt =>
      '이룸이가 사람을 만나면 먼저 인사하게 하고 싶어. 상대 얼굴 보기, 손 흔들기, 안녕하세요 말하기, 웃어 주기까지 알려 줘';

  @override
  String get routineTemplateWaitTurnText => '차례 기다리기';

  @override
  String get routineTemplateWaitTurnPrompt =>
      '이룸이가 줄을 서서 자기 차례를 기다리는 연습을 하고 싶어. 줄 끝에 서기, 앞사람 뒤에서 기다리기, 내 차례 확인하기, 차례가 오면 하기까지 알려 줘';

  @override
  String get routineTemplateAskHelpText => '도와 달라고 말하기';

  @override
  String get routineTemplateAskHelpPrompt =>
      '이룸이가 혼자 하기 어려울 때 도움을 요청하게 하고 싶어. 멈추기, 가까운 어른 찾기, 도와주세요 말하기, 도움 받고 고맙습니다 말하기까지 알려 줘';

  @override
  String get guardianTabHome => '홈';

  @override
  String get guardianTabManage => '일과 관리';

  @override
  String get guardianTabTalk => '이야기';

  @override
  String get guardianTabMe => '내 정보';

  @override
  String get guardianMyInfoProfileName => '보호자';

  @override
  String get guardianMyInfoEmailPrivate => '이메일 비공개';

  @override
  String guardianMyInfoJoinedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString 가입';
  }

  @override
  String get guardianMyInfoActiveBadge => '보는 중';

  @override
  String get guardianNicknameEditLabel => '닉네임 바꾸기';

  @override
  String get guardianNicknameSheetTitle => '닉네임 바꾸기';

  @override
  String get guardianNicknameSheetDescription =>
      '이야기를 쓸 때 보이는 닉네임이에요.\n닉네임은 7일에 한 번 바꿀 수 있어요';

  @override
  String get guardianNicknameSheetHint => '닉네임을 적어 주세요';

  @override
  String get guardianNicknameSheetSave => '저장하기';

  @override
  String get guardianNicknameInvalidFormat =>
      '한글, 영문, 숫자, 하이픈으로 2~16자까지 쓸 수 있어요';

  @override
  String guardianNicknameChangeableFrom(String since) {
    return '$since 바꿀 수 있어요';
  }

  @override
  String get guardianNicknameChanged => '닉네임을 바꿨어요';

  @override
  String get guardianNicknameSaveFailed => '닉네임을 바꾸지 못했어요';

  @override
  String get guardianSideNavCaption => '보호자 화면';

  @override
  String get guardianSideNavChildScreen => '이룸이 화면';

  @override
  String get routineLibraryEmptyTitle => '아직 만든 일과가 없어요';

  @override
  String get routineLibraryEmptyBody => '아래 새로 만들기를 눌러 첫 일과를 만들어 보세요';

  @override
  String get routineLibraryLoadFailedFallback => '일과를 불러오지 못했어요';

  @override
  String get routineLibraryCreate => '새로 만들기';

  @override
  String get routineLibrarySendToday => '오늘 보내기';

  @override
  String get routineLibraryEditCards => '카드 고치기';

  @override
  String get routineLibraryAlreadySent => '오늘 이미 보낸 일과예요';

  @override
  String get routineLibrarySendFailedTitle => '보내지 못했어요';

  @override
  String get routineLibraryActionFailedFallback => '잠시 뒤 다시 해 주세요';

  @override
  String get routineLibraryCopied => '복사본을 만들었어요';

  @override
  String get routineLibraryCopyFailedTitle => '복사하지 못했어요';

  @override
  String get routineLibraryMenuRename => '이름 바꾸기';

  @override
  String get routineLibraryMenuCopy => '복사하기';

  @override
  String get routineLibraryMenuRemove => '지우기';

  @override
  String get routineLibraryRenameHint => '일과 이름';

  @override
  String get routineLibraryRenameSave => '저장하기';

  @override
  String get routineLibraryRenamed => '이름을 바꿨어요';

  @override
  String get routineLibraryRenameFailedTitle => '이름을 바꾸지 못했어요';

  @override
  String get routineLibraryRemoveConfirmTitle => '이 일과를 지울까요?';

  @override
  String get routineLibraryRemoveConfirmMessage =>
      '일과 관리에서 빠져요. 이룸이가 한 기록은 그대로 남아요';

  @override
  String get routineLibraryRemoved => '일과를 지웠어요';

  @override
  String get routineLibraryRemoveFailedTitle => '지우지 못했어요';

  @override
  String get routineLibrarySentBadge => '오늘 보냈어요';

  @override
  String get routineLibraryTileHint => '길게 누르면 메뉴가 열려요';

  @override
  String get routineLibraryFromTalk => '이야기에서';

  @override
  String get routineLibraryNewBadge => '새 일과';

  @override
  String get routineDetailTalkOriginBand => '이야기에서 가져왔어요';

  @override
  String get routineDetailTalkOriginOpenPost => '원래 글';

  @override
  String get routineDetailTalkOriginPostGone => '내려간 글';

  @override
  String get routineDetailTalkOriginBandOpenLabel => '이야기에서 가져왔어요, 원래 글 보기';

  @override
  String routineLibrarySent(String title, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '$title$_temp0 오늘 일과로 보냈어요';
  }

  @override
  String onboardingExampleTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이의', 'other': '의'});
    return '$name$_temp0 어떤 일을\n돕고 싶으세요?';
  }

  @override
  String get onboardingExampleDescription =>
      '고른 분류의 예시 일과를 넣어 둘게요.\n여러 개 골라도 돼요.';

  @override
  String get onboardingExampleSkip => '건너뛰기';

  @override
  String get exampleCategoryMorningEvening => '아침저녁 준비';

  @override
  String get exampleCategorySchoolStudy => '학교와 공부';

  @override
  String get exampleCategoryHouseSelf => '집안일과 스스로 하기';

  @override
  String get exampleCategoryOutside => '밖에서 해 보기';

  @override
  String get exampleRoutinesFailed => '예시 일과를 넣지 못했어요';

  @override
  String get routineGroupMenuAddToGroup => '묶음에 넣기';

  @override
  String get routineGroupMenuReorder => '순서 바꾸기';

  @override
  String get routineGroupMenuUngroup => '묶음 풀기';

  @override
  String routineGroupTileLabel(String name, int count) {
    return '$name 묶음, 일과 $count개';
  }

  @override
  String get routineGroupDefaultName => '새 묶음';

  @override
  String get routineGroupNameLabel => '묶음 이름';

  @override
  String get routineGroupNameHint => '예시: 등교 전 준비';

  @override
  String get routineGroupNewTitle => '새 묶음 만들기';

  @override
  String routineGroupAddTitle(String name) {
    return '$name에 넣기';
  }

  @override
  String get routineGroupPickHintNew => '넣을 일과를 보여 줄 순서대로 눌러 주세요';

  @override
  String get routineGroupPickHint => '넣을 일과를 순서대로 눌러 주세요';

  @override
  String get routineGroupPickEmpty => '넣을 수 있는 일과가 없어요';

  @override
  String routineGroupPickConfirmNew(int count) {
    return '$count개로 묶기';
  }

  @override
  String routineGroupPickConfirmAdd(int count) {
    return '$count개 넣기';
  }

  @override
  String get routineGroupCreateMenuTitle => '무엇을 만들까요?';

  @override
  String get routineGroupCreateRoutine => '새 일과 만들기';

  @override
  String get routineGroupCreateGroup => '새 묶음 만들기';

  @override
  String get routineGroupChooseTitle => '어느 묶음에 넣을까요?';

  @override
  String routineGroupSheetCount(int count) {
    return '일과 $count개';
  }

  @override
  String get routineGroupSheetMissingTitle => '이 묶음을 찾지 못했어요';

  @override
  String get routineGroupSheetMissingBody => '다른 기기에서 묶음을 풀었을 수 있어요';

  @override
  String get routineGroupSheetAdd => '일과 넣기';

  @override
  String routineGroupSheetRemove(String title) {
    return '$title 묶음에서 빼기';
  }

  @override
  String get routineGroupCreated => '묶음을 만들었어요';

  @override
  String get routineGroupAdded => '묶음에 넣었어요';

  @override
  String get routineGroupUngrouped => '묶음을 풀었어요';

  @override
  String get routineGroupUngroupedEmpty => '일과를 다 빼서 묶음을 풀었어요';

  @override
  String routineGroupSent(String name) {
    return '$name 묶음을 오늘 일과로 보냈어요';
  }

  @override
  String get routineGroupAllSentAlready => '묶음 안 일과를 오늘 모두 보냈어요';

  @override
  String get routineGroupActionFailedTitle => '묶음을 바꾸지 못했어요';

  @override
  String get routineGroupUngroupConfirmTitle => '묶음을 풀까요?';

  @override
  String get routineGroupUngroupConfirmMessage => '안에 있던 일과는 일과 관리에 그대로 남아요';

  @override
  String routineGroupRemoveConfirmTitle(String title) {
    return '$title 일과를 묶음에서 뺄까요?';
  }

  @override
  String get routineGroupRemoveConfirmMessage => '일과는 일과 관리에 그대로 남아요';

  @override
  String get routineGroupRemoveConfirmAction => '빼기';

  @override
  String childHomeGroupProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get childHomeGroupAllDone => '다 했어요!';

  @override
  String get routineTitleEdit => '일과 이름 바꾸기';

  @override
  String get routineDetailMore => '더 보기';

  @override
  String get libraryArrangeDone => '완료';

  @override
  String get libraryArrangeRemove => '지우기 또는 묶음 풀기';

  @override
  String get routineGroupEditOrder => '순서 바꾸기';

  @override
  String get routineLibrarySendOnlyThis => '이 일과만 오늘 보내기';

  @override
  String routineGroupRowCardCount(int count) {
    return '카드 $count장';
  }

  @override
  String get routineManageCoachTapMessage => '일과를 *누르면* 카드를 볼 수 있어요';

  @override
  String get routineManageCoachLongPressMessage => '길게 눌렀다 *떼면* 메뉴가 열려요';

  @override
  String get routineManageCoachDragMessage =>
      '길게 누른 채 *움직이면* 정리 상태가 돼요\n다른 일과 위에 놓으면 *묶음*이 되고\n사이에 놓으면 자리를 옮겨요';

  @override
  String get cardReviewCoachEditMessage =>
      '보고 있는 카드의 *글과 그림*을 고쳐요\n그림은 *내 사진*으로 바꿀 수도 있어요';

  @override
  String get cardReviewCoachReorderMessage =>
      '여기를 누른 뒤 카드를 *길게 눌러 끌면*\n순서가 바뀌어요';

  @override
  String get cardReviewCoachSaveMessage =>
      '다 고쳤으면 *이룸이에게 보내기*를 눌러요\n누르면 *바로* 이룸이 화면에 나와요';

  @override
  String get coachHelpLabel => '사용법 보기';

  @override
  String get pushPermissionSheetTitle => '이룸이가 일과를 끝내면 알려 드릴까요?';

  @override
  String get pushPermissionSheetBody => '다른 보호자의 소식과 크레딧 안내도 함께 알려 드려요';

  @override
  String get pushPermissionAllow => '알림 받기';

  @override
  String get pushPermissionLater => '나중에';

  @override
  String get pushPermissionDenied => '알림 설정에서 언제든 켤 수 있어요';

  @override
  String get pushChannelGuardianUpdates => '보호자 알림';

  @override
  String get pushPermissionNudgeTitle => '알림이 꺼져 있어요';

  @override
  String get pushPermissionNudgeBody => '켜 두면 이룸이가 일과를 끝냈을 때 바로 알려 드려요';

  @override
  String get pushPermissionElumiTitle => '새 일과가 오면 알려 드릴까요?';

  @override
  String get pushPermissionElumiBody => '보호자가 일과를 보내면 이 기기에 알림이 와요';

  @override
  String get pushPermissionTurnOn => '알림 켜기';

  @override
  String get notificationSettingsGuideTitle => '설정에서 알림을 켜 주세요';

  @override
  String get notificationSettingsGuideBody =>
      '알림을 한 번 꺼 두면 기기 설정에서만 다시 켤 수 있어요';

  @override
  String get notificationSettingsGuideStepOpen => '아래 설정 열기 버튼을 눌러요';

  @override
  String get notificationSettingsGuideStepNotifications => '알림 항목을 눌러요';

  @override
  String get notificationSettingsGuideStepAllow => '알림 허용을 켜요';

  @override
  String get notificationSettingsGuideOpen => '설정 열기';

  @override
  String get pushChannelElumiRoutines => '새 일과 알림';

  @override
  String get signInProviderKakao => '카카오';

  @override
  String get signInProviderNaver => '네이버';

  @override
  String get signInProviderGoogle => '구글';

  @override
  String get signInProviderApple => '애플';

  @override
  String get routineManageCoachSampleMorning => '아침 준비';

  @override
  String get routineManageCoachSampleBrush => '양치하기';

  @override
  String get routineManageCoachSampleBag => '가방 챙기기';

  @override
  String get updateSuggestionTitle => '새 버전이 나왔어요';

  @override
  String get updateSuggestionBody => '업데이트하면 고친 점과 새 기능을 바로 쓸 수 있어요';

  @override
  String get updateSuggestionLater => '나중에';

  @override
  String elumiInfoTitle(String name) {
    return '$name 정보';
  }

  @override
  String elumiInfoEditLabel(String name) {
    return '$name 정보 고치기';
  }

  @override
  String get elumiInfoName => '이름';

  @override
  String get elumiInfoCharacter => '캐릭터';

  @override
  String get elumiInfoCharacterSheetTitle => '캐릭터 바꾸기';

  @override
  String get elumiInfoImageStyleSheetTitle => '그림 방식 바꾸기';

  @override
  String get elumiInfoSaved => '저장했어요';

  @override
  String get elumiInfoSaveFailedTitle => '저장하지 못했어요';

  @override
  String get elumiInfoSaveFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get elumiInfoNotFound => '이룸이 정보를 불러오지 못했어요';

  @override
  String get talkTitle => '이야기';

  @override
  String get talkWriteButton => '올리기';

  @override
  String get talkCategoryAll => '전체';

  @override
  String get talkPopularTitle => '이번 주에 많이 가져간 일과예요';

  @override
  String talkPopularImportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명 가져감',
    );
    return '$_temp0';
  }

  @override
  String get talkLatestTitle => '새로 올라왔어요';

  @override
  String get talkEmptyTitle => '아직 나눈 일과가 없어요';

  @override
  String get talkEmptyCategoryTitle => '이 분류에는 아직 나눈 일과가 없어요';

  @override
  String get talkEmptyCategoryAction => '전체 보기';

  @override
  String get talkFeedFailed => '이야기를 불러오지 못했어요';

  @override
  String get talkAuthorFallback => '보호자';

  @override
  String get talkShareTitleLabel => '일과 제목';

  @override
  String get talkShareTitleHint => '일과 제목을 적어 주세요';

  @override
  String get talkNoteLabel => '내용';

  @override
  String talkHelpfulCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '도움돼요 $count',
    );
    return '$_temp0';
  }

  @override
  String talkCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '댓글 $count',
    );
    return '$_temp0';
  }

  @override
  String get talkLoadMoreRetry => '더 불러오지 못했어요. 눌러서 다시 해 보세요';

  @override
  String talkDetailStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '카드 $count장',
    );
    return '$_temp0';
  }

  @override
  String get talkDetailLoadFailed => '글을 불러오지 못했어요';

  @override
  String get talkPostGoneTitle => '더 볼 수 없는 글이에요';

  @override
  String get talkPostGoneBack => '이야기로 돌아가기';

  @override
  String talkDetailCardCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count장',
    );
    return '$_temp0';
  }

  @override
  String talkDetailPostedAt(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat('M/d', localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.jm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString $timeString';
  }

  @override
  String get talkViewGrid => '한 눈에 보기';

  @override
  String get talkViewLarge => '크게 보기';

  @override
  String get talkHelpfulFailed => '도움돼요를 바꾸지 못했어요. 잠시 뒤에 다시 해 주세요';

  @override
  String get talkImportButton => '일과로 가져오기';

  @override
  String get talkImportedButton => '✓ 일과 관리에 넣었어요';

  @override
  String get talkShareLinkButton => '공유하기';

  @override
  String talkShareLinkMessage(String title, String url) {
    return '$title\n이룸 이야기에서 같이 봐요\n\n$url';
  }

  @override
  String get talkShareLinkFailed => '공유하지 못했어요. 잠시 뒤에 다시 해 주세요';

  @override
  String get talkPostLinkRejectedOnElumiDevice => '이야기 글은 보호자 기기에서 볼 수 있어요';

  @override
  String get talkImportSheetTitle => '일과로 가져오기';

  @override
  String get talkImportSheetHint => '일과에 추가한 뒤 이룸이에게 맞게 고칠 수 있어요';

  @override
  String get talkImportElumiLabel => '이룸이';

  @override
  String get talkImportConfirm => '완료';

  @override
  String get talkImportNoElumiTitle => '이룸이를 먼저 연결해 주세요';

  @override
  String get talkImportNoElumiAction => '이룸이 연결하기';

  @override
  String talkImportDone(String routineTitle, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '$routineTitle$_temp0 가져왔어요';
  }

  @override
  String get talkImportGoToLibrary => '보러 가기';

  @override
  String get talkImportFailedTitle => '일과 관리에 넣지 못했어요';

  @override
  String get talkCommentsTitle => '댓글';

  @override
  String get talkCommentsEmpty => '아직 댓글이 없어요';

  @override
  String talkCommentAuthorMine(String name) {
    return '$name(나)';
  }

  @override
  String talkCommentAuthorPostWriter(String name) {
    return '$name(글쓴이)';
  }

  @override
  String get talkCommentHiddenNotice => '운영 정책에 따라 가렸어요';

  @override
  String get talkCommentsFailed => '댓글을 불러오지 못했어요';

  @override
  String get talkCommentHint => '댓글을 남겨 보세요';

  @override
  String get talkCommentSend => '보내기';

  @override
  String get talkCommentSendFailedTitle => '댓글을 보내지 못했어요';

  @override
  String get talkFailedFallback => '잠시 뒤에 다시 해 주세요';

  @override
  String get talkCommentDeleteTitle => '댓글을 지울까요?';

  @override
  String get talkCommentDeleteAction => '지우기';

  @override
  String get talkCommentDeleteFailedTitle => '댓글을 지우지 못했어요';

  @override
  String get talkMenuReport => '신고하기';

  @override
  String get talkMenuBlock => '이 보호자 글 숨기기';

  @override
  String get talkMenuEdit => '고치기';

  @override
  String get talkMenuTakeDown => '내리기';

  @override
  String get talkMoreLabel => '더보기';

  @override
  String get talkTakeDownTitle => '이 글을 내릴까요?';

  @override
  String get talkTakeDownMessage => '내린 글은 다른 보호자에게 더 이상 보이지 않아요.';

  @override
  String get talkTakeDownDone => '글을 내렸어요';

  @override
  String get talkTakeDownFailedTitle => '글을 내리지 못했어요';

  @override
  String get talkEditTitle => '글 고치기';

  @override
  String get talkEditSave => '저장하기';

  @override
  String get talkEditSaved => '고쳤어요';

  @override
  String get talkEditFailedTitle => '글을 고치지 못했어요';

  @override
  String get talkNoteGuide => '다른 사람 이름, 연락처 등 개인정보는 적지 말아 주세요';

  @override
  String get talkCategoryTitle => '분류';

  @override
  String get talkReportTitle => '신고하기';

  @override
  String get talkReportSubmit => '신고하기';

  @override
  String get talkReportDone => '신고했어요';

  @override
  String get talkReportFailedTitle => '신고하지 못했어요';

  @override
  String get talkReportReasonPersonalInfo => '이룸이나 가족 정보가 보여요';

  @override
  String get talkReportReasonOffensive => '기분 나쁜 말이 있어요';

  @override
  String get talkReportReasonAdvertising => '광고나 홍보예요';

  @override
  String get talkReportReasonOther => '그 밖의 이유';

  @override
  String talkBlockTitle(String nickname) {
    return '$nickname님 글을 숨길까요?';
  }

  @override
  String get talkBlockMessage =>
      '이 보호자의 글과 댓글이 나에게 안 보여요. 상대방은 알 수 없어요. 내 정보 › 숨긴 보호자에서 다시 볼 수 있어요.';

  @override
  String get talkBlockAction => '숨기기';

  @override
  String get talkBlockDone => '숨겼어요';

  @override
  String get talkBlockFailedTitle => '숨기지 못했어요';

  @override
  String get talkBlockedGuardiansTitle => '숨긴 보호자';

  @override
  String get talkBlockedGuardiansEmpty => '숨긴 보호자가 없어요';

  @override
  String get talkBlockedGuardiansFailed => '숨긴 보호자를 불러오지 못했어요';

  @override
  String get talkUnblockAction => '다시 보기';

  @override
  String get talkUnblockDone => '다시 볼 수 있어요';

  @override
  String get talkUnblockFailedTitle => '숨김을 풀지 못했어요';

  @override
  String get talkRulesTitle => '이야기 이용 규칙';

  @override
  String get talkRulesIntro => '보호자끼리 안전하게 나누려고 이 세 가지를 지켜 주세요.';

  @override
  String get talkRulesPrivacy => '얼굴, 이름, 학교, 집 주소가 보이지 않게 해 주세요';

  @override
  String get talkRulesRespect => '다른 보호자를 존중해 주세요. 비난, 광고, 홍보는 안 돼요';

  @override
  String get talkRulesNoDiagnosis => '진단명과 병원 정보는 적지 말아 주세요';

  @override
  String get talkRulesAgreeCheck => '위 규칙을 읽었고 지킬게요';

  @override
  String get talkRulesAgreeButton => '동의하고 계속하기';

  @override
  String get talkRulesFailedTitle => '동의를 저장하지 못했어요';

  @override
  String get talkShareTitle => '이야기에 올리기';

  @override
  String get talkSharePickTitle => '어떤 일과를 나눌까요?';

  @override
  String get talkSharePickEmpty => '올릴 수 있는 일과가 없어요';

  @override
  String get talkSharePickEmptyHint =>
      '일과 관리에 있는 내 일과만 올릴 수 있어요. 이미 올렸거나 이야기에서 가져온 일과는 빠져요. 예시 일과는 제목이나 카드를 고치면 올릴 수 있어요.';

  @override
  String get talkSharePickFailed => '일과를 불러오지 못했어요';

  @override
  String get talkSharePreviewFailed => '올릴 내용을 불러오지 못했어요';

  @override
  String get talkSharePhotoTitle => '사진을 어떻게 올릴까요?';

  @override
  String get talkSharePhotoGuide =>
      '얼굴, 이름, 집 주소가 보이면 흐리게 해 주세요.\nAI로 만든 그림은 그대로 올라가요';

  @override
  String get talkSharePhotoBlur => '흐리게';

  @override
  String get talkSharePhotoKeep => '그대로';

  @override
  String get talkSharePhotoNext => '다음';

  @override
  String get talkSharePreviewTitle => '이렇게 보여요';

  @override
  String get talkShareSubmit => '올리기';

  @override
  String get talkShareDone => '이야기에 올렸어요';

  @override
  String get talkShareFailedTitle => '올리지 못했어요';

  @override
  String get talkShareHint => '📖 이야기에 공유해 보기 ›';

  @override
  String get talkMenuShare => '이야기에 공유하기';

  @override
  String get talkMyPostsTitle => '내가 쓴 글';

  @override
  String get talkMyPostsEmpty => '아직 쓴 글이 없어요';

  @override
  String get talkMyPostsEmptyAction => '이야기에 일과 나누기';

  @override
  String get talkMyPostsFailed => '내가 쓴 글을 불러오지 못했어요';

  @override
  String get talkMenuViewMyPost => '내 글 보기';

  @override
  String get talkLinkSend => '링크로 보내기';

  @override
  String get talkLinkTurnOff => '링크 끄기';

  @override
  String get talkLinkConfirmTitle => '이 일과를 링크로 보낼까요?';

  @override
  String get talkLinkConfirmGuide =>
      '링크를 받은 사람만 볼 수 있어요. 이야기에는 올라가지 않아요.\n보낸 뒤에도 일과 관리에서 링크를 끌 수 있어요';

  @override
  String get talkLinkResendGuide =>
      '이미 보낸 링크가 있어요. 처음 보낸 모습 그대로 같은 링크를 다시 보내요.\n바꾼 내용을 보내려면 링크를 끄고 다시 보내 주세요';

  @override
  String get talkLinkPhotoTitle => '사진을 어떻게 보낼까요?';

  @override
  String get talkLinkPhotoGuide =>
      '얼굴, 이름, 집 주소가 보이면 흐리게 해 주세요.\nAI로 만든 그림은 그대로 보여요';

  @override
  String get talkLinkCreateButton => '링크 만들기';

  @override
  String get talkLinkPreviewFailed => '보낼 내용을 불러오지 못했어요';

  @override
  String get talkLinkCreateFailedTitle => '링크를 만들지 못했어요';

  @override
  String get talkLinkCreated => '링크를 만들었어요';

  @override
  String talkLinkShareMessage(String title, String url) {
    return '$title\n이룸에서 이 일과를 가져가 보세요\n\n$url';
  }

  @override
  String get talkLinkTurnOffTitle => '링크를 끌까요?';

  @override
  String get talkLinkTurnOffMessage =>
      '링크를 받은 사람은 더 볼 수 없어요. 이미 가져간 일과는 그대로 남아요';

  @override
  String get talkLinkTurnOffDone => '링크를 껐어요';

  @override
  String get talkLinkTurnOffFailedTitle => '링크를 끄지 못했어요';

  @override
  String get talkLinkReceivedTitle => '받은 일과';

  @override
  String get talkReportDescription => '운영자가 확인하고 규칙에 맞지 않으면 가려요';

  @override
  String get talkCommentDeleteDone => '댓글을 지웠어요';

  @override
  String get talkImportAgainHint => '이미 넣은 일과예요. 완료를 누르면 일과 관리에 하나 더 생겨요';

  @override
  String get talkShareDiscardTitle => '적은 내용을 지울까요?';

  @override
  String get talkShareDiscardMessage => '지금 돌아가면 적은 제목과 내용이 사라져요';

  @override
  String get talkShareDiscardAction => '지우기';

  @override
  String get talkShareTitleRenameGuide => '고치면 일과 관리의 일과 이름도 함께 바뀌어요';

  @override
  String get talkSharePickEmptyAction => '일과 관리로 가기';

  @override
  String get timeAgoJustNow => '방금 전';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count분 전',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count시간 전',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 전',
    );
    return '$_temp0';
  }

  @override
  String routineProgressRingPercentLabel(int percent) {
    return '$percent% 했어요';
  }

  @override
  String get routineProgressRingDoneLabel => '다 했어요';

  @override
  String get guardianSettingsLicenses => '오픈소스 라이선스';

  @override
  String get licenseScreenTitle => '오픈소스 라이선스';

  @override
  String get licenseScreenGuide =>
      '이룸은 아래 그림, 글꼴, 프로그램을 사용해 만들었어요. 항목을 누르면 라이선스 전문을 볼 수 있어요.';

  @override
  String get licenseGroupArtwork => '그림';

  @override
  String get licenseGroupFonts => '글꼴';

  @override
  String get licenseGroupSoftware => '프로그램';

  @override
  String get licenseSoftwareListRow => '프로그램 목록 보기';

  @override
  String get licenseFontTmoneyName => '티머니 둥근바람';

  @override
  String get licenseLoadFailedMessage => '목록을 불러오지 못했어요';

  @override
  String get cardExportOpen => '카드 저장하기';

  @override
  String get cardExportFormatSection => '모양';

  @override
  String get cardExportFormatRoutineSheet => '일과 한 장';

  @override
  String get cardExportFormatCutCards => '오려 쓰는 카드';

  @override
  String get cardExportFormatCardImages => '카드 한 장씩';

  @override
  String get cardExportIncludeText => '카드 문장 넣기';

  @override
  String get cardExportThemeSection => '카드 디자인';

  @override
  String get cardExportThemeBasic => '기본';

  @override
  String get cardExportThemeMonochrome => '흑백';

  @override
  String get cardExportThemeLargeText => '큰 글자';

  @override
  String get planProBadge => 'PRO';

  @override
  String get cardExportProThemeLocked => 'Pro에서 쓸 수 있는 디자인이에요';

  @override
  String get cardExportMissingPicture => '그림이 아직 없는 카드는 제목만 들어가요';

  @override
  String cardExportSomePicturesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '그림을 불러오지 못한 카드 $count장은 다른 그림이나 제목으로 들어가요',
    );
    return '$_temp0';
  }

  @override
  String get cardExportPreparing => '카드를 준비하고 있어요';

  @override
  String get cardExportImageFailed => '카드 그림을 불러오지 못했어요';

  @override
  String get cardExportRenderFailed => '저장할 그림을 만들지 못했어요';

  @override
  String get cardExportNoCards => '카드가 없는 일과예요';

  @override
  String get cardExportNoneSelected => '저장할 카드를 하나 이상 골라 주세요';

  @override
  String cardExportSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '사진에 $count장 저장했어요',
    );
    return '$_temp0';
  }

  @override
  String cardExportDownloadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '다운로드 ($count장)',
    );
    return '$_temp0';
  }

  @override
  String get cardExportShare => '공유하기';

  @override
  String get cardExportShareFailed => '공유하지 못했어요';

  @override
  String get cardExportRevertPreview => '되돌리기';

  @override
  String get cardExportSaveDenied => '사진에 저장하려면 설정에서 사진 추가를 허용해 주세요';

  @override
  String get cardExportSaveFailed => '사진에 저장하지 못했어요';

  @override
  String get cardExportOpenSettings => '설정 열기';

  @override
  String get printBrandTagline => '일상을 함께 | 이룸 행동카드';

  @override
  String cardExportPerPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count장',
    );
    return '$_temp0';
  }

  @override
  String get cardExportOrientationRow => '용지 방향';

  @override
  String get cardExportOrientationPortrait => '세로';

  @override
  String get cardExportOrientationLandscape => '가로';

  @override
  String get cardExportPerPageRow => '한 장에';

  @override
  String get cardExportProLayoutLocked => 'Pro에서 쓸 수 있는 모양이에요';

  @override
  String get cardExportUpsellTitle => 'Pro면 원하는 모양으로 저장할 수 있어요';

  @override
  String get cardExportUpsellBody =>
      '일과 한 장, 오려 쓰는 카드, 한 장에 여러 장, 가로 용지, 디자인까지 골라요';

  @override
  String get modeSwitchToPurchase => '결제는 보호자만 할 수 있어요';

  @override
  String get planBenefitAiImageStyles => '카드마다 AI가 그려 줘요';

  @override
  String get planBenefitAdsRemoved => '광고 없이 써요';

  @override
  String get planBenefitWeeklyReport => '주간 리포트를 받아요';

  @override
  String get planBenefitRoutineSchedule => '요일과 시각을 정해 매일 보내요';

  @override
  String get planBenefitRoutineMemory => '내가 고친 방식을 기억해요';

  @override
  String get planBenefitGuardianVoice => '보호자 목소리로 카드를 읽어 줘요';

  @override
  String get planBenefitFreeRoutineText => '일과 글은 크레딧 없이 써요';

  @override
  String get planBenefitFreeImageRegenerate => '하루 정해진 횟수까지 크레딧 없이 다시 그려요';

  @override
  String planBenefitFreeImageRegenerateDaily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '하루 $count번까지 크레딧 없이 다시 그려요',
    );
    return '$_temp0';
  }

  @override
  String get planBenefitMoreWeeklyCredits => '매주 크레딧을 더 많이 받아요';

  @override
  String get planBenefitMoreMonthlyCredits => '매달 크레딧을 더 많이 받아요';

  @override
  String get planBenefitCardExportWithoutWatermark => '저장한 카드 아래 띠 없이 깔끔해요';

  @override
  String get planBenefitCardExportAllThemes => '카드 디자인을 모두 골라요';

  @override
  String get planBenefitCardExportAllLayouts => '일과 한 장, 오려 쓰는 카드로 저장해요';

  @override
  String get planKeepContentNotice => 'Pro가 끝나도 만든 일과와 그림은 그대로 남아요';

  @override
  String get planPeriodMonthly => '1개월';

  @override
  String get planPeriodYearly => '1년';

  @override
  String get planSubscribe => '구독 시작하기';

  @override
  String get planPriceLoading => '가격을 불러오고 있어요';

  @override
  String get planPriceFailed => '가격을 불러오지 못했어요';

  @override
  String get planRedeemCode => '프로모션 코드 입력';

  @override
  String get planRedeemCodeFailed => '코드 입력 화면을 열지 못했어요';

  @override
  String get planRestore => '구매 복원';

  @override
  String get planTermsOfUse => '이용약관';

  @override
  String get planPrivacyPolicy => '개인정보처리방침';

  @override
  String get planManageSubscription => '구독 관리';

  @override
  String get planLegalBillingAppStore =>
      '결제는 구매를 확인할 때 Apple ID 계정으로 청구돼요. 기간이 끝나기 최소 24시간 전에 해지하지 않으면 같은 기간과 가격으로 자동 갱신되고, 기간이 끝나기 전 24시간 안에 다음 요금이 청구돼요.';

  @override
  String get planLegalCancelAppStore =>
      '구독 관리와 해지는 기기 설정의 Apple ID > 구독에서 할 수 있어요. 해지해도 남은 기간까지는 Pro를 쓸 수 있어요.';

  @override
  String get planLegalBillingPlayStore =>
      '결제는 구매를 확인할 때 Google Play 계정으로 청구돼요. 해지하기 전까지 같은 기간과 가격으로 자동 갱신돼요.';

  @override
  String get planLegalCancelPlayStore =>
      '구독 관리와 해지는 Google Play 스토어의 결제 및 정기 결제 > 정기 결제에서 할 수 있어요. 해지해도 남은 기간까지는 Pro를 쓸 수 있어요.';

  @override
  String planTrialDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String planTrialMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월',
    );
    return '$_temp0';
  }

  @override
  String planTrialYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count년',
    );
    return '$_temp0';
  }

  @override
  String planStartFreeTrial(String trial) {
    return '$trial 무료로 시작하기';
  }

  @override
  String get planLegalTrialAppStore =>
      '무료 체험이 끝나기 최소 24시간 전에 해지하면 요금이 청구되지 않아요.';

  @override
  String get planLegalTrialPlayStore => '무료 체험 중에 해지하면 요금이 청구되지 않아요.';

  @override
  String get planVerifying => '결제를 확인하고 있어요';

  @override
  String get planStorePendingTitle => '결제 허락을 요청했어요';

  @override
  String get planStorePendingBody => '허락을 받으면 Pro가 켜져요. 이 화면은 닫아도 돼요.';

  @override
  String get planVerificationPendingTitle => '결제를 확인하고 있어요';

  @override
  String get planVerificationPendingBody =>
      '다시 결제하지 않아도 돼요. 앱을 다시 열면 한 번 더 확인해요';

  @override
  String get planVerificationRetry => '다시 확인하기';

  @override
  String get planActivatedStart => '시작하기';

  @override
  String get planActivatedTitle => 'Pro를 시작했어요';

  @override
  String get planNotActivatedTitle => 'Pro가 켜지지 않았어요';

  @override
  String get planNotActivatedBodyApple =>
      'App Store 앱 → 오른쪽 위 내 사진 → 구독에서 이룸 구독을 확인해 주세요';

  @override
  String get planNotActivatedBodyGoogle =>
      'Play 스토어 앱 → 오른쪽 위 프로필 → 결제 및 정기 결제 → 정기 결제에서 이룸 구독을 확인해 주세요';

  @override
  String get planOpenAppStore => 'App Store에서 확인하기';

  @override
  String get planOpenPlayStore => 'Play 스토어에서 확인하기';

  @override
  String get planAlreadyProTitle => 'Pro를 쓰고 있어요';

  @override
  String get planPurchaseFailedTitle => '결제하지 못했어요';

  @override
  String get planVerifyFailedTitle => '결제를 이 계정에 연결하지 못했어요';

  @override
  String get planAccountFailedTitle => '계정 정보를 확인하지 못했어요';

  @override
  String get planFailedFallback => '잠시 후 다시 시도해 주세요';

  @override
  String get planRestoreDone => 'Pro를 되찾았어요';

  @override
  String get planRestoreNothing => '되찾을 구독이 없어요';

  @override
  String get planRestoreNothingCheckTitle => '이렇게 확인해 주세요';

  @override
  String get planRestoreNothingStepApple => '구독할 때 쓴 Apple ID로 이 기기에 로그인해요';

  @override
  String get planRestoreNothingStepGoogle =>
      '구독할 때 쓴 Google 계정으로 Play 스토어에 로그인해요';

  @override
  String get planRestoreNothingStepSameLogin => '이룸에도 구독할 때와 같은 방법으로 로그인해요';

  @override
  String get planRestoreFailedTitle => '구매를 복원하지 못했어요';

  @override
  String get planRestoring => '구매 내역을 확인하고 있어요';

  @override
  String get planManageFailed => '구독 관리 화면을 열지 못했어요';

  @override
  String get planLinkFailed => '링크를 열지 못했어요';

  @override
  String get planSettingsLabel => '내 요금제';

  @override
  String get planStatusFree => 'Free';

  @override
  String get planStatusPro => 'Pro';

  @override
  String planStatusRenewing(String date) {
    return 'Pro, $date에 갱신돼요';
  }

  @override
  String planStatusUntil(String date) {
    return 'Pro, $date까지';
  }

  @override
  String planStatusCancelScheduled(String date) {
    return 'Pro, $date에 끝나요';
  }

  @override
  String get planStatusGracePeriod => 'Pro, 결제 확인이 필요해요';

  @override
  String planStatusTrial(int days) {
    return 'Pro 체험 중, $days일 남았어요';
  }

  @override
  String get planStatusTrialLastDay => 'Pro 체험 중, 오늘까지예요';

  @override
  String get planStatusGift => 'Pro 선물';

  @override
  String planStatusGiftUntil(String date) {
    return 'Pro 선물, $date까지';
  }

  @override
  String planStatusRenewingFooter(String date) {
    return '$date에 갱신돼요';
  }

  @override
  String planStatusUntilFooter(String date) {
    return '$date까지 쓸 수 있어요';
  }

  @override
  String planStatusCancelScheduledFooter(String date) {
    return '$date에 끝나요';
  }

  @override
  String get planStatusGracePeriodFooter => '결제 수단을 확인해 주세요';

  @override
  String get planSheetNextPaymentLabel => '다음 결제일';

  @override
  String get planSheetEndDateLabel => '끝나는 날';

  @override
  String get planSheetStoreLabel => '결제한 곳';

  @override
  String get planSheetStoreAppStore => 'App Store';

  @override
  String get planSheetStoreGooglePlay => 'Google Play';

  @override
  String planSheetRenewingNote(String date) {
    return '해지하지 않으면 $date에 자동으로 결제돼요. 해지는 구독 관리에서 할 수 있어요';
  }

  @override
  String get planSheetEndsToFreeNote => '끝나면 Free로 바뀌어요. 저절로 결제되지 않아요';

  @override
  String get planSheetUnlimitedNote => '기간 제한 없이 Pro를 쓸 수 있어요';

  @override
  String planSheetDaysLeft(int days) {
    return '$days일 남았어요';
  }

  @override
  String get planSheetLastDay => '오늘까지 쓸 수 있어요';

  @override
  String get planLearnPro => 'Pro 알아보기';

  @override
  String get weeklyReportTitle => '주간 리포트';

  @override
  String weeklyReportWeekRange(
    int startMonth,
    int startDay,
    int endMonth,
    int endDay,
  ) {
    return '$startMonth월 $startDay일 ~ $endMonth월 $endDay일';
  }

  @override
  String weeklyReportThisWeekRange(String range) {
    return '이번 주 · $range';
  }

  @override
  String get weeklyReportPreviousWeek => '지난주 보기';

  @override
  String get weeklyReportNextWeek => '다음 주 보기';

  @override
  String get weeklyReportCompletionLabel => '일과 완료율';

  @override
  String weeklyReportPercent(int percent) {
    return '$percent%';
  }

  @override
  String weeklyReportCompletionSummary(int sent, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      sent,
      locale: localeName,
      other: '보낸 일과 $sent개 중 $completed개를 마쳤어요',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportDayNone => '-';

  @override
  String weeklyReportDayCount(int completed, int sent) {
    return '$completed/$sent';
  }

  @override
  String get weeklyReportStars => '받은 별';

  @override
  String get weeklyReportRewards => '보상을 받은 일과';

  @override
  String get weeklyReportStreak => '연속으로 마친 날';

  @override
  String weeklyReportCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
    );
    return '$_temp0';
  }

  @override
  String weeklyReportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportRoutinesSection => '일과별 기록';

  @override
  String weeklyReportRoutineValue(int sent, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      sent,
      locale: localeName,
      other: '$sent번 중 $completed번 마침',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportRemainingSection => '자주 남은 카드';

  @override
  String weeklyReportRemainingLabel(String routine, String step) {
    return '$routine · $step';
  }

  @override
  String weeklyReportTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count번',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportEmptyTitle => '이 주에는 보낸 일과가 없어요';

  @override
  String get weeklyReportEmptyBody => '일과를 보내면 이룸이가 마친 기록이 여기에 모여요';

  @override
  String get weeklyReportNoCompletionThisWeekTitle => '이번 주는 아직 기록이 없어요';

  @override
  String get weeklyReportNoCompletionPastWeekTitle => '이 주에는 끝낸 일과가 없어요';

  @override
  String get weeklyReportNoCompletionBody => '오늘 일과를 보내 볼까요?';

  @override
  String get weeklyReportGoToManage => '일과 관리로 가기';

  @override
  String get weeklyReportLoadFailed => '주간 리포트를 불러오지 못했어요';

  @override
  String get weeklyReportNotIncluded => '주간 리포트는 Pro에서 볼 수 있어요';

  @override
  String get weeklyReportShareImage => '이미지';

  @override
  String get weeklyReportSharePdf => 'PDF';

  @override
  String get weeklyReportShareFailed => '보낼 한 장을 만들지 못했어요';

  @override
  String weeklyReportShareTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이의', 'other': '의'});
    return '$name$_temp0 한 주';
  }

  @override
  String get weeklyReportShareNote => '이룸 앱에 남은 완료 기록을 센 내용이에요';

  @override
  String get weeklyReportRecordSection => '한 주 기록';

  @override
  String get weeklyReportDonutLabel => '완료율';

  @override
  String weeklyReportDonutSummary(int sent, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      sent,
      locale: localeName,
      other: '$sent개 중 $completed개 끝냈어요',
    );
    return '$_temp0';
  }

  @override
  String weeklyReportDonutSemantics(int percent, int sent, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      sent,
      locale: localeName,
      other: '완료율 $percent퍼센트, 일과 $sent개 중 $completed개를 끝냈어요',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportDaysSection => '요일별 기록';

  @override
  String weeklyReportDayBarSemantics(String weekday, int sent, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      sent,
      locale: localeName,
      other: '$weekday요일 일과 $sent개 중 $completed개 끝냄',
    );
    return '$_temp0';
  }

  @override
  String weeklyReportDayBarEmptySemantics(String weekday) {
    return '$weekday요일 보낸 일과 없음';
  }

  @override
  String get weeklyReportTrendSection => '지난 주들과 견주기';

  @override
  String weeklyReportTrendWeekLabel(int month, int day) {
    return '$month/$day';
  }

  @override
  String weeklyReportTrendPointSemantics(int month, int day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month월 $day일 주에 일과 $count개 끝냄',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportInsightHighlightTitle => '잘한 것';

  @override
  String weeklyReportInsightHighlightFirst(String routine, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '$routine$_temp0 이번 주에 처음 끝까지 했어요';
  }

  @override
  String weeklyReportInsightHighlightEvery(
    String routine,
    String batchim,
    int count,
  ) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '$routine$_temp0 $count번 모두 끝까지 했어요';
  }

  @override
  String weeklyReportInsightHighlightStreak(int days) {
    return '$days일 이어서 일과를 끝냈어요';
  }

  @override
  String weeklyReportInsightHighlightHint(String name) {
    return '오늘 $name에게 말해 주세요';
  }

  @override
  String get weeklyReportInsightStuckTitle => '자주 멈춘 곳';

  @override
  String weeklyReportInsightStuckLine(
    String routine,
    String step,
    int sent,
    int remained,
  ) {
    return '$routine의 $step에서 $sent번 중 $remained번 멈췄어요';
  }

  @override
  String get weeklyReportInsightStuckShorten => '카드 글을 더 짧게 바꾸거나 둘로 나눠 볼 수 있어요';

  @override
  String get weeklyReportInsightStuckAddMedia => '목소리나 사진을 붙여 볼 수 있어요';

  @override
  String weeklyReportInsightStuckFix(String step) {
    return '$step 카드 고치기';
  }

  @override
  String get weeklyReportInsightStuckFixFailed => '고칠 일과를 열지 못했어요';

  @override
  String get weeklyReportInsightTrendTitle => '지난주와 달라진 점';

  @override
  String weeklyReportInsightTrendUp(int before, int after) {
    return '끝낸 일과가 $before개에서 $after개로 늘었어요';
  }

  @override
  String weeklyReportInsightTrendDown(int before, int after) {
    return '끝낸 일과가 $before개에서 $after개가 됐어요';
  }

  @override
  String weeklyReportInsightTrendSame(int after) {
    return '지난주와 같이 $after개를 끝냈어요';
  }

  @override
  String weeklyReportInsightTrendBarPrevious(int count) {
    return '지난주 $count';
  }

  @override
  String weeklyReportInsightTrendBarCurrent(int count) {
    return '이번 주 $count';
  }

  @override
  String get weeklyReportInsightDurationTitle => '걸린 시간';

  @override
  String weeklyReportInsightDurationLine(
    String routine,
    int before,
    int after,
  ) {
    return '$routine에 걸린 시간이 $before분에서 $after분이 됐어요';
  }

  @override
  String get weeklyReportInsightSlowestTitle => '가장 오래 머문 카드';

  @override
  String weeklyReportInsightSlowestLine(
    String routine,
    String step,
    int minutes,
  ) {
    return '$routine의 $step에서 평균 $minutes분 머물렀어요';
  }

  @override
  String get weeklyReportStatCompleted => '끝낸 일과';

  @override
  String get weeklyReportStatRemaining => '아직 안 한 카드';

  @override
  String weeklyReportRoutineRatio(int sent, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      sent,
      locale: localeName,
      other: '$sent번 중 $completed번',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportSave => '리포트 저장하기';

  @override
  String get weeklyReportSaveSheetTitle => '리포트를 어떻게 저장할까요?';

  @override
  String get weeklyReportPastReports => '지난 리포트 보기';

  @override
  String get weeklyReportPastSheetTitle => '지난 리포트';

  @override
  String weeklyReportPastWeekValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '일과 $count개 끝냄',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportPastEmpty => '아직 지난 리포트가 없어요';

  @override
  String get weeklyReportPastLoadFailed => '지난 리포트를 불러오지 못했어요';

  @override
  String get weeklyReportFreePreviewNote => '첫 리포트는 Pro 없이 미리 볼 수 있어요';

  @override
  String get weeklyReportNextWeekUpsell => '다음 주 리포트도 받아 보기';

  @override
  String get routineScheduleRowOff => '반복 정하기';

  @override
  String get routineScheduleRowLabel => '반복 요일과 시각';

  @override
  String routineScheduleSummary(String days, String time) {
    return '$days $time';
  }

  @override
  String get routineScheduleEveryDay => '매일';

  @override
  String get routineScheduleWeekdaysOnly => '평일';

  @override
  String get routineScheduleWeekendOnly => '주말';

  @override
  String get routineScheduleDaySeparator => ', ';

  @override
  String get routineSchedulePaused => '반복 쉬는 중';

  @override
  String get routineSchedulePausedNote =>
      '지금은 반복을 쉬고 있어요. 정해 둔 요일과 시각은 남아 있어서 Pro를 쓰면 다시 돌아가요';

  @override
  String get routineScheduleSheetTitle => '반복 정하기';

  @override
  String get routineScheduleSheetBody => '고른 요일마다 이 일과가 오늘 일과로 가요';

  @override
  String get routineScheduleDaysLabel => '요일';

  @override
  String get routineScheduleTimeLabel => '시각';

  @override
  String get routineScheduleNotifyElumi => '그 시각에 이룸이 기기에 알리기';

  @override
  String get routineScheduleElumiNotificationOff => '이룸이 기기 알림이 꺼져 있어요';

  @override
  String get routineScheduleElumiNotificationOffHint =>
      '이룸이 기기의 설정에서 이룸 알림을 켜 주세요';

  @override
  String get routineScheduleElumiNoDevice => '이룸이 기기를 연결하면 그 시각에 알림이 가요';

  @override
  String get routineScheduleSave => '저장하기';

  @override
  String get routineScheduleTurnOff => '반복 끄기';

  @override
  String get routineScheduleSavedToast => '요일과 시각을 저장했어요';

  @override
  String get routineScheduleTurnedOffToast => '반복을 껐어요';

  @override
  String get routineScheduleSaveFailedTitle => '저장하지 못했어요';

  @override
  String get routineScheduleSaveFailedFallback => '잠시 뒤 다시 해 주세요';

  @override
  String get routineSchedulePickDayHint => '요일을 하나 이상 골라 주세요';

  @override
  String get routineScheduleProNote => '반복 일과는 Pro에서 저장할 수 있어요';

  @override
  String get weeklyPlanEntry => '주간 계획';

  @override
  String get weeklyPlanTitle => '주간 계획';

  @override
  String weeklyPlanDayTitle(String weekday) {
    return '$weekday요일';
  }

  @override
  String get weeklyPlanToday => '오늘';

  @override
  String get weeklyPlanEmptyDay => '정한 일과가 없어요';

  @override
  String get weeklyPlanEmptyTitle => '아직 요일을 정한 일과가 없어요';

  @override
  String get weeklyPlanEmptyBody => '일과 관리에서 일과를 누르고 반복을 정해 보세요';

  @override
  String get weeklyPlanLoadFailed => '주간 계획을 불러오지 못했어요';

  @override
  String get weeklyPlanNotifyOff => '알림 없음';

  @override
  String get weeklyPlanMetaSeparator => ' · ';

  @override
  String get guardianVoiceRecordAction => '내 목소리로 녹음하기';

  @override
  String get guardianVoiceRecordHint => '카드를 누르면 이 목소리가 들려요';

  @override
  String guardianVoiceRecording(int seconds) {
    return '녹음하고 있어요 $seconds초';
  }

  @override
  String guardianVoiceRecordingLimit(int seconds) {
    return '$seconds초까지 녹음돼요';
  }

  @override
  String get guardianVoiceStop => '멈추기';

  @override
  String get guardianVoiceSaving => '녹음을 저장하고 있어요';

  @override
  String get guardianVoicePlay => '듣기';

  @override
  String get guardianVoiceRerecord => '다시 녹음';

  @override
  String get guardianVoiceDelete => '지우기';

  @override
  String get guardianVoiceDeleteConfirmTitle => '녹음을 지울까요?';

  @override
  String get guardianVoiceDeleteConfirmMessage => '지우면 기본 목소리로 읽어 줘요';

  @override
  String get guardianVoicePlanEnded => '기본 목소리로 읽어요';

  @override
  String get guardianVoiceMicDeniedTitle => '마이크가 꺼져 있어요';

  @override
  String get guardianVoiceMicDeniedBody => '켜기 전까지 기본 목소리로 읽어요';

  @override
  String get guardianVoiceOpenSettings => '설정 열기';

  @override
  String get guardianVoiceFailedTitle => '녹음을 저장하지 못했어요';

  @override
  String get guardianVoiceRetry => '다시 하기';

  @override
  String get guardianVoiceTooShort => '너무 짧아요. 말한 뒤에 멈추기를 눌러 주세요';

  @override
  String get guardianVoiceRecordFailed => '녹음하지 못했어요. 다시 해 주세요';

  @override
  String get guardianVoiceTooLarge => '녹음 파일이 너무 커요. 조금 짧게 다시 녹음해 주세요';

  @override
  String get guardianVoicePlayFailed => '녹음을 틀지 못했어요';

  @override
  String get guardianVoiceDeleteFailed => '녹음을 지우지 못했어요';

  @override
  String get guardianSettingsRoutineMemory => 'AI 메모리';

  @override
  String memoryHeroTitle(String name) {
    return '$name AI 메모리';
  }

  @override
  String get memoryHeroBody => '내가 고친 방식을 기억해서 다음 일과를 그렇게 만들어요. 나만 봐요';

  @override
  String get memoryStatApplied => '적용 중';

  @override
  String get memoryStatWatching => '관찰 중';

  @override
  String get memoryStatEdits => '수정 기록';

  @override
  String get memoryListAppliedHeader => '적용 중인 규칙';

  @override
  String get memoryListAppliedHint => '새 일과에 쓰여요';

  @override
  String get memoryListWatchingHeader => '관찰 중인 규칙';

  @override
  String get memoryListWatchingHint => '점이 다 차면 적용돼요';

  @override
  String get memoryListEditsHeader => '고쳐서 보낸 기록';

  @override
  String memoryRuleByAi(int count) {
    return 'AI가 찾음, 일과 $count개';
  }

  @override
  String get memoryRuleByMe => '내가 적음';

  @override
  String memoryEditCards(int before, int after) {
    return '$before장 → $after장';
  }

  @override
  String memoryEditTexts(int count) {
    return '글 $count곳';
  }

  @override
  String get memoryAddRule => '+ 규칙 직접 적기';

  @override
  String get memoryAutoFind => '고친 내용에서 자동으로 찾기';

  @override
  String memoryAutoFindNote(int count) {
    return '같은 수정이 일과 $count개에서 반복되면 적용돼요';
  }

  @override
  String get memoryEmptyTitle => '일과를 고쳐서 보내면 여기에 쌓여요';

  @override
  String get memoryEmptyEdits => '아직 고쳐서 보낸 일과가 없어요';

  @override
  String get memoryTypeWord => '낱말 바꾸기';

  @override
  String get memoryTypeSplit => '카드 나누기';

  @override
  String get memoryTypeMerge => '카드 합치기';

  @override
  String get memoryTypeAdd => '카드 더하기';

  @override
  String get memoryTypeRemove => '카드 빼기';

  @override
  String get memoryTypeManual => '직접 적은 규칙';

  @override
  String get memoryApplyNow => '지금 적용';

  @override
  String get memoryRuleDelete => '지우기';

  @override
  String get routineMemoryDeleteRuleConfirmTitle => '이 규칙을 지울까요?';

  @override
  String get memoryRuleEdit => '고치기';

  @override
  String memoryEvidenceLine(String routine, int month, int day) {
    return '$routine, $month월 $day일';
  }

  @override
  String get memoryMenuLabel => '메뉴';

  @override
  String get memoryMenuExport => '파일로 내보내기';

  @override
  String get memoryMenuClear => 'AI 메모리 모두 지우기';

  @override
  String get memoryExportFailed => 'AI 메모리를 내보내지 못했어요';

  @override
  String get memoryObsTitle => 'AI 메모리';

  @override
  String get memoryObsWord => '낱말을 이렇게 바꾸셨어요';

  @override
  String get memoryObsSplit => '카드를 나누셨어요';

  @override
  String get memoryObsMerge => '카드를 합치셨어요';

  @override
  String get memoryObsAdd => '카드를 더하셨어요';

  @override
  String get memoryObsRemove => '카드를 빼셨어요';

  @override
  String get memoryObsManual => '이렇게 고치셨어요';

  @override
  String memoryObsAsk(String phrase) {
    return '$phrase. 다음 일과에도 이렇게 할까요?';
  }

  @override
  String get memoryObsAlways => '항상 이렇게';

  @override
  String get memoryObsOnce => '이번만';

  @override
  String get memoryObsDone => '다음 일과부터 이렇게 만들어요';

  @override
  String memoryAppliedPill(int count) {
    return 'AI 메모리 규칙 $count개 적용됨';
  }

  @override
  String get routineMemoryAddSheetTitle => '규칙 직접 적기';

  @override
  String get routineMemoryEditSheetTitle => '규칙 고치기';

  @override
  String get routineMemoryLineHint => '예: \'씻기\' 대신 \'손 닦기\'라고 써요';

  @override
  String get routineMemorySave => '저장하기';

  @override
  String get routineMemoryDeleteLine => '이 규칙 지우기';

  @override
  String get routineMemoryClearConfirmTitle => 'AI 메모리를 모두 지울까요?';

  @override
  String get routineMemoryClearConfirmMessage => '지운 규칙과 기록은 되돌릴 수 없어요';

  @override
  String get routineMemoryClearConfirmAction => '모두 지우기';

  @override
  String get routineMemoryLoadFailed => 'AI 메모리를 불러오지 못했어요';

  @override
  String get routineMemorySaveFailedTitle => '규칙을 저장하지 못했어요';

  @override
  String get routineMemorySaveFailedFallback => '잠시 뒤 다시 해 주세요.';

  @override
  String get proOnlyNoticeTitle => 'Pro에서 쓸 수 있는 기능이에요';

  @override
  String get proOnlyFreeAlternative => '지금 쓰던 기능은 그대로 쓸 수 있어요';

  @override
  String get proOnlyFreeAlternativeAiImage => '지금은 기본 그림이나 사진으로 카드를 만들 수 있어요';

  @override
  String get proOnlyFreeAlternativeSchedule => '지금은 일과를 직접 보내면 돼요';

  @override
  String get proOnlyFreeAlternativeVoice => '지금은 기본 목소리로 카드를 읽어 줘요';

  @override
  String get proOnlyFreeAlternativeCardSplit => '지금은 카드를 직접 추가해서 나눌 수 있어요';

  @override
  String get proOnlyFreeAlternativeCardExport => '지금은 기본 디자인으로 저장할 수 있어요';

  @override
  String get proTeaserWeeklyReportBenefit => '한 주 동안 해낸 일과를 한 장으로 정리해 보낼 수 있어요';

  @override
  String get proTeaserRoutineMemoryBenefit => '내가 고친 방식을 기억해 다음 일과를 더 알맞게 만들어요';

  @override
  String get proTeaserCardThemeBenefit => '카드를 여러 디자인으로 저장할 수 있어요';

  @override
  String get proTeaserWeeklyPlanBenefit => '매일 아침 일과를 새로 보내지 않아도 돼요';

  @override
  String get proTeaserSampleRoutineMorning => '아침 준비하기';

  @override
  String get proTeaserSampleRoutineBrush => '이 닦기';

  @override
  String get proTeaserSampleRoutineBag => '가방 챙기기';

  @override
  String get proTeaserSampleStepSocks => '양말 신기';

  @override
  String get proTeaserSampleMemoryShort => '카드 문장은 짧게 한 줄로 써요';

  @override
  String get proTeaserSampleMemoryOrder => '옷 입기는 양말부터 시작해요';

  @override
  String get proTeaserSampleMemoryReward => '보상은 스티커로 정해요';

  @override
  String get cardRegenerateChip => '다시 그리기';

  @override
  String get cardRegenerateSheetTitle => '그림을 다시 그릴까요?';

  @override
  String cardRegenerateCostProFree(int count) {
    return '크레딧 없이, 오늘 $count번 남았어요';
  }

  @override
  String get cardRegenerateCostFree => '크레딧을 쓰지 않아요';

  @override
  String cardRegenerateCostCredits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '크레딧 $count개',
    );
    return '$_temp0';
  }

  @override
  String cardRegenerateCostProUsedUp(int credits, int freeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      credits,
      locale: localeName,
      other: '오늘 무료 $freeCount번을 다 썼어요, 크레딧 $credits개를 써요',
    );
    return '$_temp0';
  }

  @override
  String cardRegenerateProFact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pro는 하루 $count번 무료로 다시 그려요',
    );
    return '$_temp0';
  }

  @override
  String cardAddImageCost(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'AI 그림을 그리면 크레딧 $count개를 써요',
    );
    return '$_temp0';
  }

  @override
  String questionCreditCostLine(String costs, int available) {
    String _temp0 = intl.Intl.pluralLogic(
      available,
      locale: localeName,
      other: '$costs, 지금 $available개 있어요',
    );
    return '$_temp0';
  }

  @override
  String creditCostCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
    );
    return '$_temp0';
  }

  @override
  String get cardRegenerateCostUnknown => '크레딧을 써요';

  @override
  String get cardRegenerateConfirm => '다시 그리기';

  @override
  String get cardRegenerateInProgress => '그림을 다시 그리고 있어요';

  @override
  String get cardRegenerateFailedTitle => '그림을 다시 그리지 못했어요';

  @override
  String get cardFirstDrawChip => 'AI 그림 그리기';

  @override
  String get cardRedrawProChip => 'Pro로 다시 그리기';

  @override
  String get cardFirstDrawProChip => 'Pro로 AI 그림 그리기';

  @override
  String get cardFirstDrawSheetTitle => 'AI 그림을 그릴까요?';

  @override
  String get cardRedrawSheetBody => '고치고 싶은 점을 적거나 골라 주세요. 비워 두면 그대로 다시 그려요';

  @override
  String get cardFirstDrawSheetBody => '원하는 점을 적거나 골라 주세요. 새 그림을 보고 고를 수 있어요';

  @override
  String get cardRedrawRequestLabel => '고치고 싶은 점';

  @override
  String get cardRedrawRequestHint => '예: 우산을 파란색으로';

  @override
  String get cardRedrawHintSimpler => '더 단순하게';

  @override
  String get cardRedrawHintNoBackground => '배경 빼기';

  @override
  String get cardRedrawHintNoPeople => '사람 빼기';

  @override
  String get cardRedrawHintBrighter => '더 밝게';

  @override
  String get cardFirstDrawConfirm => '그리기';

  @override
  String get cardFirstDrawInProgress => '그림을 그리고 있어요';

  @override
  String get cardFirstDrawFailedTitle => 'AI 그림을 그리지 못했어요';

  @override
  String get cardRedrawFailedFallback => '다시 해 볼까요? 크레딧은 쓰지 않았어요';

  @override
  String get cardRedrawResultLostTitle => '새 그림을 받지 못했어요';

  @override
  String get cardRedrawResultLostFallback =>
      '그림이 만들어지지 않아 크레딧은 쓰지 않았어요. 다시 해 볼까요?';

  @override
  String get cardRedrawReadyAwayToast => '새 그림을 다 그렸어요. 카드를 열면 고를 수 있어요';

  @override
  String get cardCandidateFailedFallback =>
      '새 그림은 이미 그려서 쓴 크레딧은 돌아오지 않아요. 잠시 뒤 다시 해 주세요';

  @override
  String get cardCandidateSheetTitle => '어떤 그림으로 할까요?';

  @override
  String get cardCandidateSheetBody =>
      '고른 그림만 이룸이에게 보여요\n어느 그림을 골라도 쓴 크레딧은 돌아오지 않아요';

  @override
  String get cardCandidateCurrentLabel => '지금 그림';

  @override
  String get cardCandidateNewLabel => '새 그림';

  @override
  String get cardCandidateSelectButton => '이 그림으로 하기';

  @override
  String get cardCandidateAppliedToast => '새 그림으로 바꿨어요';

  @override
  String get cardCandidateLoadFailedTitle => '새 그림을 불러오지 못했어요';

  @override
  String get cardCandidateApplyFailedTitle => '새 그림으로 바꾸지 못했어요';

  @override
  String get planHeroHeadline => '이룸이만을 위한 카드로 바뀌어요';

  @override
  String get planHeroSubline => '같은 일과도 Pro로 만들면 이렇게 달라져요';

  @override
  String get planHeroFreeTag => 'Free 이모지';

  @override
  String get planHeroProTag => 'Pro 만화 그림';

  @override
  String get planHeroCompareSemantics => 'Free는 이모지 카드, Pro는 만화 그림 카드예요';

  @override
  String planBenefitGroupCards(String elumiName) {
    return '$elumiName만의 카드 그림';
  }

  @override
  String get planBenefitGroupRoutines => '일과가 알아서 가요';

  @override
  String get planBenefitGroupWeek => '한 주를 정리해 드려요';

  @override
  String get planBenefitGroupExtra => '더 넉넉하게';

  @override
  String planYearlySaving(int percent) {
    return '$percent% 아껴요';
  }

  @override
  String get planRenewsYearly => '1년마다 자동 갱신';

  @override
  String get planRenewsMonthly => '1개월마다 자동 갱신';

  @override
  String planMonthlyEquivalentRenewsYearly(String price) {
    return '한 달에 $price 꼴, 1년마다 자동 갱신';
  }

  @override
  String planPriceUnit(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'yearly': '/년',
      'other': '/월',
    });
    return '$_temp0';
  }

  @override
  String planCtaTrialNoticeAppStore(String trial, String price, String unit) {
    return '$trial 뒤 $price$unit 자동 결제돼요. 끝나기 24시간 전까지 해지하면 청구되지 않아요';
  }

  @override
  String planCtaTrialNoticePlayStore(String trial, String price, String unit) {
    return '$trial 뒤 $price$unit 자동 결제돼요. 체험 중 해지하면 청구되지 않아요';
  }

  @override
  String planCtaRenewNotice(String price, String unit) {
    return '$price$unit 자동 갱신돼요. 언제든 해지할 수 있어요';
  }

  @override
  String planTryFreeTrial(String trial) {
    return '$trial 무료로 써 보기';
  }

  @override
  String get planTierGift => '선물';

  @override
  String get myPlanProTitle => 'Pro로 쓰고 있어요';

  @override
  String get myPlanGiftTitle => 'Pro 선물을 받았어요';

  @override
  String get myPlanFreeTitle => 'Free로 쓰고 있어요';

  @override
  String get myPlanFreeBodyWeek => '매주 받는 크레딧으로 일과를 만들어요';

  @override
  String get myPlanFreeBodyMonth => '매달 받는 크레딧으로 일과를 만들어요';

  @override
  String get proTeaserWeeklyPlanTitle => '요일과 시각만 정해 두면 그날 일과가 준비돼요';

  @override
  String get proTeaserWeeklyReportTitle => '한 주를 한 장으로 받아 봐요';

  @override
  String get proTeaserRoutineMemoryTitle => '이룸이에게 맞춘 방식을 기억해요';

  @override
  String get proTeaserCardLayoutBenefit =>
      '한 장에 여러 장, 가로 용지, 일과 한 장으로 저장할 수 있어요';

  @override
  String get homeSuggestionDismissLabel => '괜찮아요';

  @override
  String get homeSuggestionAutoSendTitle => '매일 자동으로 보낼까요?';

  @override
  String homeSuggestionAutoSendBody(String routine, String batchim, int days) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '$routine$_temp0 $days일째 보내셨어요';
  }

  @override
  String get homeSuggestionAutoSendAction => '정하기';

  @override
  String get homeSuggestionTalkShareTitle => '이야기에 올려 볼까요?';

  @override
  String homeSuggestionTalkShareBody(String routine, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '을', 'other': '를'});
    return '다른 보호자도 $routine$_temp0 가져다 쓸 수 있어요';
  }

  @override
  String get homeSuggestionTalkShareAction => '올리기';

  @override
  String get homeSuggestionCreateMoreTitle => '일과를 더 만들어 볼까요?';

  @override
  String get homeSuggestionCreateMoreBody => '저녁이나 잠자기 전 일과는 어때요?';

  @override
  String get homeSuggestionCreateMoreAction => '만들기';

  @override
  String get cardSplitChip => '이 카드 더 쉽게';

  @override
  String get cardSplitLoading => '더 쉬운 단계로 나누고 있어요';

  @override
  String get cardSplitSheetTitle => '이렇게 나눠 볼까요?';

  @override
  String cardSplitSheetDescription(String title, int count) {
    return '$title 카드를 작은 단계 $count개로 나눠 봤어요';
  }

  @override
  String get cardSplitAlreadyShortDescription => '행동이 하나라서 더 나누지 않았어요';

  @override
  String get cardSplitDefaultPictureNote => '그림은 기본 그림으로 들어가요. 나중에 바꿀 수 있어요';

  @override
  String get cardSplitKeepButton => '그대로 두기';

  @override
  String get cardSplitApplyButton => '이렇게 나누기';

  @override
  String get cardSplitAlreadyShort => '이미 충분히 짧아요';

  @override
  String get cardSplitFailedFallback => '카드를 나누지 못했어요. 잠시 뒤 다시 해 주세요';

  @override
  String get cardSplitRetry => '다시 하기';

  @override
  String cardSplitDoneToast(int count) {
    return '카드를 $count장으로 나눴어요';
  }

  @override
  String get planBenefitCardSplit => '카드 한 장을 더 작게 나눠 줘요';

  @override
  String get creditTopUpTitleExhausted => '이번 주 크레딧을 다 썼어요';

  @override
  String get creditTopUpTitleExhaustedMonth => '이번 달 크레딧을 다 썼어요';

  @override
  String get creditTopUpTitleShort => '크레딧이 조금 모자라요';

  @override
  String creditTopUpRefillAt(String reset) {
    return '$reset에 다시 채워져요';
  }

  @override
  String get creditTopUpAdTitleNoCount => '광고 보고 크레딧 받기';

  @override
  String get creditTopUpAdWatch => '광고 보기';

  @override
  String get creditTopUpAdOff => '지금은 광고로 받을 수 없어요';

  @override
  String get creditTopUpAdDailyLimit => '오늘은 다 받았어요. 내일 다시 볼 수 있어요';

  @override
  String creditTopUpAdDuration(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '15~30초, 끝까지 보면 크레딧 $count개',
    );
    return '$_temp0';
  }

  @override
  String creditTopUpAdRemaining(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '오늘 $remaining번 더 받을 수 있어요',
    );
    return '$_temp0';
  }

  @override
  String get creditTopUpAdNoFill => '지금은 볼 수 있는 광고가 없어요';

  @override
  String get proFeatureMarkLabel => '자세히 보기';

  @override
  String get proExplainAiImageStylesReason => '카드 글에 맞는 그림이라 이룸이가 더 쉽게 알아봐요';

  @override
  String get proExplainCardSplitReason => '어려운 행동을 작은 단계로 나눠 한 걸음씩 따라 할 수 있어요';

  @override
  String get proExplainFreeImageRegenerateReason =>
      '그림이 마음에 들 때까지 크레딧 걱정 없이 고칠 수 있어요';

  @override
  String get creditTopUpAdCheckFailed => '광고 정보를 불러오지 못했어요. 잠시 후 다시 열어 주세요';

  @override
  String get creditTopUpPackLink => '크레딧 꾸러미 보기';

  @override
  String get creditTopUpRoutineContinue => '이어서 만들기';

  @override
  String get creditTopUpRedrawContinue => '이어서 그리기';

  @override
  String creditRewardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '크레딧 $count개를 받았어요',
    );
    return '$_temp0';
  }

  @override
  String get creditRewardTitleNoCount => '크레딧을 받았어요';

  @override
  String get creditRewardReason => '광고를 끝까지 봐서 받았어요';

  @override
  String get lowCreditNoticeTitle => '크레딧이 조금 남았어요';

  @override
  String get lowCreditNoticeTitleEmpty => '크레딧을 다 썼어요';

  @override
  String get lowCreditNoticeBody => '광고를 보면 바로 더 받을 수 있어요';

  @override
  String get lowCreditNoticeAction => '광고 보고 받기';

  @override
  String get creditGuideTitle => '크레딧은 이렇게 써요';

  @override
  String get creditGuideBasis => '내 요금제 기준이에요';

  @override
  String get creditGuideRoutineText => '일과 글 만들기';

  @override
  String get creditGuideCardImage => '카드 그림 1장';

  @override
  String get creditGuideRegenerate => '그림 다시 그리기';

  @override
  String get creditGuideWeeklyGrant => '매주 받는 크레딧';

  @override
  String get creditGuideMonthlyGrant => '매달 받는 크레딧';

  @override
  String creditGuideCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개',
    );
    return '$_temp0';
  }

  @override
  String get creditGuideUnlimited => '제한 없음';

  @override
  String creditGuideRegenerateFreeToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘 $count번 더 무료',
    );
    return '$_temp0';
  }

  @override
  String get creditGuideKeepGoing => '시작한 일과는 크레딧이 모자라도 끝까지 만들어져요';

  @override
  String get creditGuideRefillWeek => '매주 월요일 0시에 다시 채워져요';

  @override
  String get creditGuideRefillMonth => '매달 1일 0시에 다시 채워져요';

  @override
  String creditGuideProFactBoth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pro는 일과 글이 제한 없고, 다시 그리기는 하루 $count번 무료예요',
    );
    return '$_temp0';
  }

  @override
  String get creditGuideProFactText => 'Pro는 일과 글이 제한 없어요';

  @override
  String creditGuideProFactRegenerate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pro는 다시 그리기가 하루 $count번 무료예요',
    );
    return '$_temp0';
  }

  @override
  String creditGuideRegenerateFreeDaily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '하루 $count번 무료',
    );
    return '$_temp0';
  }

  @override
  String get creditGuideConfirm => '알겠어요';

  @override
  String myCreditFreeRegenerateToday(int left, int cap) {
    return '다시 그리기 오늘 $left/$cap번 무료';
  }

  @override
  String get myCreditGuideLink => '크레딧은 이렇게 써요';

  @override
  String get abaIntroTitle => '준비는 간편하게,\n일상은 스스로';

  @override
  String get abaIntroSubtitle => '행동을 돕는 원리(ABA)로 만들었어요';

  @override
  String get abaIntroStepsTitle => '작게 나눠요';

  @override
  String get abaIntroStepsBody => '일과를 단계 카드로';

  @override
  String get abaIntroShowTitle => '미리 보여 줘요';

  @override
  String get abaIntroShowBody => '그림과 목소리로';

  @override
  String get abaIntroHelpTitle => '도와주고 줄여요';

  @override
  String get abaIntroHelpBody => '스스로 이어 가게';

  @override
  String get abaIntroRewardTitle => '바로 칭찬해요';

  @override
  String get abaIntroRewardBody => '별과 정한 보상';

  @override
  String get abaIntroGuardianTitle => '가장 중요한 건 보호자님이에요';

  @override
  String get abaIntroGuardianBody => '일과와 보상은 보호자님이 정하고, 이룸은 곁에서 도와요';

  @override
  String get guardianSettingsAboutElum => '이룸은 이렇게 만들었어요';

  @override
  String get notificationIntroTitle => '알림을 꼭 켜 주세요';

  @override
  String get notificationIntroBody => '켜 두면 이룸이 소식을 놓치지 않고 바로 알려 드려요';

  @override
  String get notificationIntroRoutineDone => '이룸이가 일과를 마쳤을 때';

  @override
  String get notificationIntroCaregiverRoutine => '함께 돌보는 분이 일과를 보냈을 때';

  @override
  String get notificationIntroWeeklyReport => '주간 리포트가 나왔을 때';

  @override
  String get notificationIntroCreditRefilledWeek => '이번 주 크레딧이 다시 채워졌을 때';

  @override
  String get notificationIntroCreditRefilledMonth => '이번 달 크레딧이 다시 채워졌을 때';

  @override
  String get homeAutoSendUpsellTitle => '⏰ 매일 같은 시각에 자동으로 보내 볼까요?';

  @override
  String get homeAutoSendUpsellBody => '요일과 시각을 정해 두면 그때 이룸이 기기로 보내 드려요';

  @override
  String get homeAutoSendUpsellAction => '자세히 보기';

  @override
  String get notificationSettingRoutineNudge => '오늘 일과를 아직 안 보냈을 때';

  @override
  String get notificationSettingSuggestion => '새 일과 추천';

  @override
  String get notificationSettingPlanReminder => 'Pro 선물이 끝나기 전';

  @override
  String get myCreditRemainingSuffix => '개 남았어요';

  @override
  String get commonGoHome => '홈으로';

  @override
  String onboardingDeviceUsageTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이는', 'other': '는'});
    return '$name$_temp0 어느 기기로\n쓰나요?';
  }

  @override
  String get onboardingDeviceUsageDescription => '나중에 설정에서 기기를 연결할 수도 있어요';

  @override
  String get onboardingDeviceUsageOtherWord => '다른 기기';

  @override
  String get onboardingDeviceUsageOtherSuffix => '에서 써요';

  @override
  String get onboardingDeviceUsageOtherDescription => '이룸이 기기에 연결 코드를 넣어요';

  @override
  String get onboardingDeviceUsageThisWord => '이 기기';

  @override
  String get onboardingDeviceUsageThisSuffix => '를 같이 써요';

  @override
  String get onboardingDeviceUsageThisDescription => '보호자 화면과 바꿔 가며 써요';

  @override
  String get onboardingDeviceUsageLater => '나중에 할게요';

  @override
  String get onboardingDeviceUsageReturnTitle => '보호자 화면으로 돌아올 땐';

  @override
  String get onboardingDeviceUsageReturnStepCharacter => '오른쪽 위 캐릭터를 눌러요';

  @override
  String get onboardingDeviceUsageReturnStepPin => '비밀암호를 넣어요';

  @override
  String get homeNextStepMakeTitle => '첫 일과를 만들어 볼까요?';

  @override
  String get homeNextStepMakeBody => '할 일을 적으면 행동 카드로 바꿔 드려요';

  @override
  String get homeNextStepMakeAction => '일과 만들기';

  @override
  String get homeNextStepSendTitle => '만들던 일과가 있어요';

  @override
  String get homeNextStepSendBody => '카드를 확인하고 저장하면 이룸이 기기로 가요';

  @override
  String get homeNextStepSendAction => '이어서 만들기';

  @override
  String get homeNextStepLinkTitle => '이룸이 기기도 연결해 볼까요?';

  @override
  String get homeNextStepLinkBody => '한 기기에서도 사용 가능해요';

  @override
  String get homeNextStepLinkDecline => '이 기기에서 쓸게요';

  @override
  String get homeNextStepWaitTitle => '이제 이룸이 차례예요';

  @override
  String get elumiFinishNotifyLine => '이룸이가 끝내면 알려 드려요';

  @override
  String get routineSentTitle => '이룸이 기기로 보냈어요';

  @override
  String get routineSentReasonNotLinked => '기기를 연결하면 이룸이 기기에 바로 떠요';

  @override
  String get routineSentLinkDevice => '기기 연결하기';

  @override
  String get routineSentPreviewElumi => '이룸이 화면 미리 보기';

  @override
  String guardianRoutineDoneTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이', 'other': '가'});
    return '$name$_temp0 일과를 끝냈어요';
  }

  @override
  String get routineDonePraiseHint => '끝낸 걸 바로 칭찬해 주세요';

  @override
  String routineDoneStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '별 $count개',
    );
    return '$_temp0';
  }

  @override
  String routineDoneMoreRoutines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '외 $count개',
    );
    return '$_temp0';
  }

  @override
  String get routineDoneNotFound => '일과를 찾지 못했어요';

  @override
  String get routineDoneNotFoundHint => '지워졌거나 다른 이룸이의 일과예요';

  @override
  String get routineDoneLoadFailed => '끝낸 일과를 불러오지 못했어요';

  @override
  String get todayRoutineEmptyNotSent => '아직 보낸 일과가 없어요';

  @override
  String get todayRoutineEmptyTodayTitle => '오늘 보낸 일과가 없어요';

  @override
  String get todayRoutineEmptyTodayBody => '만들어 둔 일과를 일과 관리에서 바로 보낼 수 있어요';

  @override
  String get notificationEmptyBody => '이룸이가 일과를 끝내면 여기로 알려 드려요';

  @override
  String get notificationEmptyOpenSettings => '알림 설정';

  @override
  String streakChipDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 연속',
    );
    return '$_temp0';
  }

  @override
  String streakAtRiskLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '오늘도 이어 가면 $count일이에요',
    );
    return '$_temp0';
  }

  @override
  String streakMilestoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 연속 해냈어요',
    );
    return '$_temp0';
  }

  @override
  String streakMilestoneReason(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이가', 'other': '가'});
    return '$name$_temp0 꾸준히 일과를 마치고 있어요';
  }

  @override
  String childStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count일 이어서 했어요',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportNotificationTitle => '한 주 기록이 도착했어요';

  @override
  String weeklyReportNotificationCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 주에 일과 $count개를 마쳤어요',
    );
    return '$_temp0';
  }

  @override
  String get weeklyReportNotificationNoCount => '이번 주도 이룸이와 함께 해 봐요';

  @override
  String get weeklyReportNotificationProDetail => 'Pro로 자세히 보기';

  @override
  String get lockScreenSettingsTitle => '잠금화면 카드';

  @override
  String get lockScreenGuardianTitle => '오늘 이룸이 일과';

  @override
  String lockScreenGuardianCount(int doneCount, int totalCount) {
    return '$doneCount/$totalCount';
  }

  @override
  String lockScreenGuardianNext(String routineTitle) {
    return '다음 할 일: $routineTitle';
  }

  @override
  String get lockScreenGuardianAllDone => '오늘 일과를 다 끝냈어요';

  @override
  String get lockScreenGuardianNoRoutine => '오늘 보낸 일과가 없어요';

  @override
  String get lockScreenStaleMessage => '앱을 열어 오늘 일과를 확인해요';

  @override
  String get lockScreenOpenApp => '앱 열기';

  @override
  String get lockScreenPauseOneHour => '1시간 쉬기';

  @override
  String get lockScreenElumiStart => '시작하기';

  @override
  String get lockScreenElumiNowLabel => '지금 할 일이에요';

  @override
  String get lockScreenGuardianIntroTitle => '화면을 켜면 오늘 이룸이 일과를 바로 보여 줘요';

  @override
  String get lockScreenElumiIntroTitle => '일과 시간에 화면을 켜면 지금 할 카드 한 장을 크게 보여 줘요';

  @override
  String get lockScreenIntroNoAdsNote => '잠금화면에는 광고와 결제가 나오지 않아요. 언제든 끌 수 있어요';

  @override
  String get lockScreenIntervalTitle => '얼마나 자주 보여 줄까요';

  @override
  String get lockScreenIntervalEveryTime => '켤 때마다';

  @override
  String lockScreenIntervalMinutes(int minutes) {
    return '$minutes분마다';
  }

  @override
  String lockScreenIntervalHours(int hours) {
    return '$hours시간마다';
  }

  @override
  String lockScreenSetupProgress(int doneCount, int totalCount) {
    return '권한 $doneCount/$totalCount';
  }

  @override
  String get lockScreenPermissionRequired => '필수';

  @override
  String get lockScreenPermissionRecommended => '권장';

  @override
  String get lockScreenPermissionOverlayTitle => '다른 앱 위에 표시';

  @override
  String get lockScreenPermissionOverlayReason =>
      '목록에서 이룸을 눌러 허용해 주세요. 잠금화면 위에 카드를 띄울 때 필요해요';

  @override
  String get lockScreenPermissionNotificationTitle => '알림 허용';

  @override
  String get lockScreenPermissionNotificationReason =>
      '카드가 켜져 있다는 조용한 알림을 보여 줘요';

  @override
  String get lockScreenPermissionBatteryTitle => '배터리 최적화 제외';

  @override
  String get lockScreenPermissionBatteryReason => '기기가 기능을 멈추지 않게 해요';

  @override
  String get lockScreenPermissionSamsungTitle => '절전 예외 앱에 추가';

  @override
  String get lockScreenPermissionSamsungReason => '삼성 기기는 한 번 더 필요해요';

  @override
  String get lockScreenPermissionSamsungHint =>
      '배터리 > 백그라운드 사용 제한 > 절전 예외 앱에서 +를 눌러 이룸을 추가해 주세요';

  @override
  String get lockScreenPermissionOpenSettings => '설정 열기';

  @override
  String get lockScreenPermissionConfirmDone => '추가했어요';

  @override
  String get lockScreenPermissionSkip => '건너뛰기';

  @override
  String get lockScreenTurnOn => '잠금화면 카드 켜기';

  @override
  String get lockScreenTurnOff => '잠금화면 카드 끄기';

  @override
  String get lockScreenEnableFailed => '잠금화면 카드를 켜지 못했어요. 권한을 다시 확인해 주세요';

  @override
  String get lockScreenSetupDoneTitle => '준비 끝!';

  @override
  String get lockScreenSetupDoneBody => '지금 화면을 껐다 켜 보세요';

  @override
  String get lockScreenSetupComplete => '완료';

  @override
  String get lockScreenEnabledStatus => '잠금화면 카드가 켜져 있어요';

  @override
  String lockScreenPausedUntil(String time) {
    return '$time까지 쉬고 있어요';
  }

  @override
  String get lockScreenPreviewAction => '미리 보기';

  @override
  String get lockScreenPreviewSampleRoutine => '양치하기';

  @override
  String get lockScreenPreviewSampleCard => '칫솔에 치약을 짜요';

  @override
  String get lockScreenPreviewNotice => '미리 보기에서는 버튼이 동작하지 않아요';

  @override
  String get lockScreenOnValue => '켜짐';

  @override
  String get lockScreenPermissionMissingValue => '권한 필요';

  @override
  String get modeSwitchToLockScreen => '잠금화면 카드는 보호자만 바꿀 수 있어요';

  @override
  String get modeSwitchToDisconnect => '기기 연결은 보호자만 끊을 수 있어요';

  @override
  String get guideTipActionCardsTitle => '행동 카드란?';

  @override
  String get guideTipActionCardsBody => '한 장에 행동 하나, 3분이면 읽어요';

  @override
  String get guideTipMakeActionCardsTitle => '행동 카드 쉽게 만드는 법';

  @override
  String get guideTipMakeActionCardsBody => '좋은 카드를 만드는 요령 다섯 가지예요';

  @override
  String get guideTipCaregiverRoleTitle => '보호자가 할 일 5가지';

  @override
  String get guideTipCaregiverRoleBody => '카드가 일과에 자리 잡게 돕는 법이에요';

  @override
  String get guideTipTaskAnalysisTitle => '일과를 작은 단계로 나누는 법';

  @override
  String get guideTipTaskAnalysisBody => '양치, 옷 입기 예시로 알려 드려요';

  @override
  String get guideTipRewardsTitle => '보상 정하는 법';

  @override
  String get guideTipRewardsBody => '작게, 바로, 미리 정하면 쉬워요';

  @override
  String get guideTipDismissLabel => '이 가이드 닫기';

  @override
  String get guideTipOpenFailed => '가이드를 열지 못했어요';

  @override
  String get guideTipReadAction => '읽어 보기';

  @override
  String get routineSentViewOnElumiScreen => '이룸이 화면에서 보기';

  @override
  String homeNextStepFirstTryTitle(String name, String batchim) {
    String _temp0 = intl.Intl.selectLogic(batchim, {'yes': '이', 'other': '가'});
    return '아직 $name$_temp0 카드를 안 해 봤어요';
  }

  @override
  String get homeNextStepFirstTryBody => '이룸이 화면을 열어 첫 카드를 함께 해 봐요';

  @override
  String get homeNextStepFirstTryOpenElumi => '이룸이 화면 열기';

  @override
  String get homeNextStepFirstTryLinkDevice => '이룸이 기기 연결';

  @override
  String get cardReviewToolSchedule => '예약';

  @override
  String get cardReviewCoachScheduleMessage =>
      '*요일과 시각*을 정해 두면\n그때마다 *이룸이에게 저절로* 보내요';

  @override
  String get routineSchedulePickDone => '이렇게 정하기';

  @override
  String get routineSchedulePickClear => '예약 안 하기';

  @override
  String get guardianSettingsGuides => '보호자 가이드';

  @override
  String guardianHomeElumiTodayProgress(int done, int total) {
    return '이룸이 오늘 $done/$total';
  }

  @override
  String guardianHomeElumiTodayProgressSemantics(int done, int total) {
    return '이룸이가 오늘 일과 $total개 중 $done개를 마쳤어요. 누르면 지금 할 일과를 자세히 봐요';
  }

  @override
  String get guardianHomeDetailEmptyTitle => '일과를 누르면 여기에서 카드를 볼 수 있어요';

  @override
  String cardReviewSaveWithSchedule(String summary) {
    return '저장하면 $summary마다 보내요';
  }

  @override
  String get guardianSettingsDeviceElumiScreenHeader => '이 기기의 이룸이 화면';

  @override
  String get elumiInfoCareHeader => '함께 돌보기';

  @override
  String get elumiInfoSwitchToThis => '이 이룸이로 바꾸기';

  @override
  String get elumiInfoCareOnlyActiveFooter =>
      '기기 연결, 함께하는 사람, AI 메모리는 지금 보는 이룸이만 바꿀 수 있어요';

  @override
  String get creditPurchaseReason => '꾸러미를 사서 받았어요';

  @override
  String get feedbackLeaveTitle => '쓴 의견을 지우고 나갈까요?';

  @override
  String get feedbackLeaveMessage => '나가면 쓴 글이 사라져요';

  @override
  String get feedbackLeaveConfirm => '나가기';

  @override
  String get feedbackLeaveStay => '계속 쓰기';

  @override
  String get inviteEnterSettingsTitle => '초대 코드 넣기';

  @override
  String get myCreditDisabledTitle => '지금은 크레딧 없이 쓸 수 있어요';

  @override
  String get consentLeaveTitle => '다른 계정으로 로그인할까요?';

  @override
  String get consentLeaveMessage => '약관 동의를 마치지 않고 로그인 화면으로 돌아가요';

  @override
  String get consentLeaveAction => '로그인 화면으로';

  @override
  String onboardingStepLabel(int current, int total) {
    return '$total단계 중 $current단계';
  }

  @override
  String get onboardingDeviceUsageThisConfirmTitle => '이룸이 화면을 열게요';

  @override
  String get onboardingDeviceUsageThisConfirmAction => '이룸이 화면 열기';

  @override
  String get onboardingNameRequiredToast => '이룸이를 부를 이름을 적어 주세요';

  @override
  String get onboardingChooseOneToast => '하나를 골라 주세요';

  @override
  String get onboardingExampleChooseOrSkipToast => '하나 이상 고르거나 건너뛰기를 눌러 주세요';

  @override
  String get consentRequiredToast => '필수 항목에 모두 동의해 주세요';

  @override
  String get talkShareMissingPhotoChoice => '사진 카드마다 흐리게나 그대로를 골라 주세요';

  @override
  String get talkShareMissingTitle => '일과 제목을 적어 주세요';

  @override
  String get talkShareMissingCategory => '분류를 하나 골라 주세요';

  @override
  String get feedbackEmptyToast => '불편했던 점을 먼저 적어 주세요';

  @override
  String get guardianNicknameEmptyHint => '새 닉네임을 적어 주세요';

  @override
  String get guardianNicknameUnchangedHint => '지금 닉네임과 같아요. 바꿀 닉네임을 적어 주세요';

  @override
  String cardSheetFieldCounter(int count, int max) {
    return '$count / $max';
  }

  @override
  String get guardianVoiceMine => '내 목소리';

  @override
  String guardianVoiceMineSeconds(int seconds) {
    return '내 목소리 $seconds초';
  }

  @override
  String get cardAddPictureLabel => '그림';

  @override
  String get cardAddPictureAi => 'AI로 그리기';

  @override
  String get cardAddPicturePhoto => '사진 넣기';

  @override
  String get cardAddPictureLater => '나중에';

  @override
  String get cardAddPicturePhotoNote => '카드를 추가하면 바로 사진을 고를 수 있어요';

  @override
  String get cardAddPictureLaterNote => '고치기에서 언제든 그림을 넣을 수 있어요';
}
