import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/storage/local_storage.dart';
import '../../guardian/application/home_coach_notifier.dart';
import '../../guardian/application/routine_manage_coach_notifier.dart';
import '../../member/data/member_repository.dart';
import '../../profile/domain/profile_summary.dart';
import '../../../shared/models/character.dart';
import '../../../shared/models/image_style.dart';
import '../domain/onboarding_profile.dart';
import '../../../shared/models/routine_example_category.dart';
import '../../../shared/models/support_goal.dart';
import '../../../core/analytics/app_analytics.dart';
import '../../../core/logger/app_logger.dart';

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingProfile>(
      OnboardingNotifier.new,
    );

/// 온보딩 입력 상태를 모은다.
///
/// 화면은 이 notifier만 보고, 저장소를 직접 건드리지 않는다.
class OnboardingNotifier extends Notifier<OnboardingProfile> {
  /// 앱을 껐다 켜면 이 상태는 비어서 다시 만들어진다. 저장해 둔 값으로 되살리지
  /// 않으면 홈이 폴백(고양이·"우리 아이")을 그려, 온보딩에서 고른 캐릭터가
  /// 재시작마다 바뀌는 것처럼 보인다.
  ///
  /// PIN은 보안 저장소라 읽기가 비동기다. 여기서 기다리면 첫 프레임이 늦어지고
  /// 홈은 PIN을 쓰지도 않으므로 비워 둔다 — 필요한 화면이 직접 읽는다.
  @override
  OnboardingProfile build() {
    final storage = ref.read(localStorageProvider);
    return OnboardingProfile(
      childNickname: storage.nickname ?? '',
      supportGoals: storage.goals
          .map(SupportGoal.fromApiValue)
          .whereType<SupportGoal>()
          .toSet(),
      // 온보딩 중이면 첫 친구를 골라 둠 (나중에 바꿀 수 있어 `다음`을 막지 않음)
      cardCharacter:
          CardCharacter.fromApiValue(storage.character) ??
          (storage.isOnboardingCompleted ? null : CardCharacter.values.first),
      // 로컬 값이 없을 때 — 온보딩 중이면 새 이룸이라 기본 그림, 온보딩을 마친
      // 기존 설치 앱이면 서버 기본값과 같은 만화다.
      imageStyle: storage.imageStyle == null && !storage.isOnboardingCompleted
          ? ImageStyle.onboardingDefault
          : ImageStyle.fromApiValue(storage.imageStyle),
    );
  }

  void setNickname(String value) {
    state = state.copyWith(childNickname: value);
  }

  /// 예시 분류는 다중 선택이다 (#803)
  void setExampleCategories(Set<RoutineExampleCategory> categories) {
    state = state.copyWith(exampleCategories: categories);
  }

  /// 건너뛰기 — 예시를 만들지 않는다
  void clearExampleCategories() {
    state = state.copyWith(exampleCategories: const {});
  }

  /// 캐릭터는 단일 선택이다
  void setCharacter(CardCharacter character) {
    state = state.copyWith(cardCharacter: character);
  }

  /// 그림 방식은 단일 선택이다. 온보딩에서는 상태에만 담고 [complete]가 한꺼번에 저장한다.
  void setImageStyle(ImageStyle style) {
    state = state.copyWith(imageStyle: style);
  }

  /// 설정에서 그림 방식을 바꾼다 — 화면·로컬·서버에 바로 남긴다.
  ///
  /// 로컬 저장이 먼저고 서버 저장은 그 뒤다. **서버가 실패하면 이전 값으로 되돌린다.**
  /// 서버 값이 곧 AI 그림 생성 여부(크레딧)를 정하므로, 실패했는데 화면만 "직접 사진"으로
  /// 남으면 AI를 껐다고 믿는 사이 서버는 계속 그림을 만든다. 되돌린 뒤 부르는 쪽이
  /// 돌려받은 실패로 에러 코드를 띄운다. null 이면 서버까지 저장됐다.
  Future<AppFailure?> changeImageStyle(ImageStyle style) async {
    final previous = state.imageStyle;
    state = state.copyWith(imageStyle: style);
    try {
      await ref.read(localStorageProvider).setImageStyle(style.apiValue);
    } catch (e, stack) {
      AppLogger.error('[onboarding] image style local save failed (server save still tried)', e, stack);
    }
    final failure = await ref
        .read(memberRepositoryProvider)
        .updateImageStyle(style.apiValue);
    if (failure == null) return null;

    // 서버와 어긋난 채 남지 않게 화면·로컬을 이전 값으로 복원한다
    state = state.copyWith(imageStyle: previous);
    try {
      await ref.read(localStorageProvider).setImageStyle(previous.apiValue);
    } catch (e, stack) {
      AppLogger.error('[onboarding] image style local restore failed', e, stack);
    }
    return failure;
  }

  void setPin(String pin) {
    state = state.copyWith(guardianPin: pin);
  }

  /// 서버가 알려 준 이룸이 값으로 화면·로컬을 맞춘다 (E44).
  ///
  /// 로컬에는 이룸이 값(이름·캐릭터·도움 목표·그림 방식)이 **한 벌뿐**이다. 이룸이를 바꾸거나
  /// 초대로 합류하면 서버 값을 우선해 덮는다 — 안 덮으면 다른 이룸이의 이름이 남아 홈 인사말에
  /// 뜨고, 일과를 만들 때 그 이룸이의 도움 목표가 AI 로 간다.
  ///
  /// [goals] 는 서버 enum 값이다. null 이면 건드리지 않는다 (목록 항목에는 도움 목표가 없다).
  /// 저장 실패는 화면 상태를 막지 않는다 — 서버 값이 곧 진실이고 다음 조회에 다시 맞춘다.
  Future<void> applyServerProfile(
    ProfileSummary profile, {
    List<String>? goals,
  }) async {
    final character =
        CardCharacter.fromApiValue(profile.character) ?? state.cardCharacter;
    final parsedGoals = goals
        ?.map(SupportGoal.fromApiValue)
        .whereType<SupportGoal>()
        .toSet();
    state = state.copyWith(
      childNickname: profile.nickname ?? '',
      cardCharacter: character,
      imageStyle: profile.imageStyle,
      supportGoals: parsedGoals ?? state.supportGoals,
    );

    final storage = ref.read(localStorageProvider);
    try {
      await storage.setNickname(profile.nickname ?? '');
      if (character != null) await storage.setCharacter(character.apiValue);
      await storage.setImageStyle(profile.imageStyle.apiValue);
      if (parsedGoals != null) {
        await storage.setGoals(parsedGoals.map((g) => g.apiValue).toList());
      }
    } catch (e, stack) {
      AppLogger.error('[onboarding] profile local save failed (screen uses server value)', e, stack);
    }
  }

  /// 이룸이 값을 전부 비운다 — 연결된 이룸이가 하나도 없을 때 (E29).
  ///
  /// 비밀암호는 **이룸이가 아니라 이 휴대폰의 것**이라 저장소에서 지킨다 (E45). 여기서는
  /// 화면 상태만 비운다.
  void resetProfile() {
    state = const OnboardingProfile();
  }

  /// 기존 계정으로 복귀했을 때 온보딩을 건너뛴다.
  ///
  /// 이미 서버에 계정이 있는 이름이면 설정을 다시 받을 이유가 없다.
  /// 이름만 저장하고 완료 표시를 남겨 라우터 가드를 통과시킨다.
  Future<void> restoreCompleted(String childName) async {
    state = state.copyWith(childNickname: childName);

    final storage = ref.read(localStorageProvider);
    try {
      await storage.setNickname(childName);
      await storage.setOnboardingCompleted(true);
    } catch (e, stack) {
      AppLogger.error('[onboarding] restore save failed (flow continues)', e, stack);
    }
  }

  /// 온보딩 완료: 입력값 로컬 보관 > 서버 저장 > 완료 표시. null 이면 서버까지 저장됨
  ///
  /// **서버가 저장을 확인해야 완료다.** 서버 저장이 실패하면 완료 표시를 남기지 않고 실패를
  /// 돌려준다 — 부르는 쪽은 이 화면에 남아 다시 시도하게 한다. 완료로 넘기면 다시 보낼 길이
  /// 없어 서버에 빈 이름·기본 그림 방식(만화)·예시 일과 0건이 남는다.
  /// 입력값은 실패해도 로컬에 남아 다시 누르거나 앱을 다시 켜도 그대로다.
  ///
  /// 서버 저장은 온보딩 완료 API 한 번 — 이룸이 확보·정보·예시 일과가 함께 저장되거나 함께 실패한다.
  /// 서버가 멱등이라(이룸이 확보·예시 일과는 이미 있으면 건너뜀) 다시 보내도 중복이 생기지 않는다.
  /// 고른 이룸이 헤더를 싣지 않아, 지워진 이룸이 id 가 남은 재가입에서도 내 이룸이에 저장된다.
  ///
  /// 실패하면 **처음 실패한 이유**를 돌려준다 — 서버가 왜 거절했는지(잘못된 값·정지된 계정 등)를
  /// 화면이 그대로 띄운다.
  Future<AppFailure?> complete() async {
    // await 뒤 state 를 읽지 않게 먼저 잡음 (화면을 떠나 notifier 가 사라질 수 있음)
    final exampleCategoryCount = state.exampleCategories.length;
    final failure = await _saveCompletedOnboarding();
    // 실패하면 온보딩에 남으므로 완료로 세지 않음
    if (failure == null) {
      AppAnalytics.logOnboardingCompleted(
        isServerSaved: true,
        exampleCategoryCount: exampleCategoryCount,
      );
    }
    return failure;
  }

  /// 입력값 로컬 보관 > 서버 저장 > 완료 표시·코치마크 초기화. null 이면 모두 저장됨
  Future<AppFailure?> _saveCompletedOnboarding() async {
    // 저장하는 사이 서버 응답이 상태를 덮어도 사용자가 입력한 값이 나가도록 시작 시점 값을 고정한다.
    // 아니면 그림 방식이 기본값(만화)으로 저장돼 AI 그림 비용이 나간다.
    final input = state;
    final storage = ref.read(localStorageProvider);

    // 입력값 로컬 보관 (서버 실패·재시작 뒤에도 입력 유지, 완료 표시는 서버 저장 뒤)
    final localFailure = await _saveInputLocally(storage, input);
    if (localFailure != null) return localFailure;

    final serverFailure = await _saveOnServer(storage, input);
    if (serverFailure != null) return serverFailure;

    // 완료 표시 (서버 저장 확인 뒤에만)
    try {
      await storage.setOnboardingCompleted(true);
    } catch (e, stack) {
      AppLogger.error('[onboarding] completed flag save failed (saved on server)', e, stack);
      return AppFailure.of(e);
    }

    // 새로 시작한 보호자에게 코치마크 다시 보이기 (이 기기에서 전에 본 표시 지움)
    try {
      await storage.resetCoachMarks();
      ref.invalidate(homeCoachProvider);
      ref.invalidate(routineManageCoachProvider);
    } catch (e, stack) {
      AppLogger.error('[onboarding] coach mark reset failed (flow continues)', e, stack);
    }
    return null;
  }

  /// 입력값(이름·목표·캐릭터·그림 방식·PIN) > 로컬 저장소. 완료 표시는 남기지 않음
  Future<AppFailure?> _saveInputLocally(
    LocalStorage storage,
    OnboardingProfile input,
  ) async {
    try {
      await storage.setNickname(input.childNickname);
      await storage.setGoals(
        input.supportGoals.map((g) => g.apiValue).toList(),
      );
      final character = input.cardCharacter;
      if (character != null) {
        await storage.setCharacter(character.apiValue);
      }
      // 건너뛴 경우에도 기본값(만화)이 명시로 남는다
      await storage.setImageStyle(input.imageStyle.apiValue);
      await storage.setPin(input.guardianPin);
      // 예시 일과는 서버가 온보딩 저장과 함께 만든다 — 홈에서 따로 만들 대기값은 비운다
      await storage.setPendingExampleCategories(const []);
      await storage.setPendingExampleProfileId(null);
      await storage.setExampleSeedAttempts(0);
    } catch (e, stack) {
      AppLogger.error('[onboarding] local save failed', e, stack);
      // 잠금 저장이 실패했는데 홈으로 가면 보호자 화면의 경계가 사라진다.
      return AppFailure.of(e);
    }
    return null;
  }

  /// 서버 한 번 저장 (이룸이 확보·정보·예시 일과) > 저장된 이룸이를 고른 이룸이로. null 이면 저장됨
  Future<AppFailure?> _saveOnServer(
    LocalStorage storage,
    OnboardingProfile input,
  ) async {
    final member = ref.read(memberRepositoryProvider);
    final character = input.cardCharacter;
    final saved = await member.completeOnboarding(
      nickname: input.childNickname,
      supportGoals: input.supportGoals.map((g) => g.apiValue).toList(),
      character: character?.apiValue,
      imageStyle: input.imageStyle.apiValue,
      exampleCategories: input.exampleCategories.map((c) => c.apiValue).toList(),
    );
    final savedMember = saved.value;
    final savedFailure = saved.failure;
    if (savedFailure == null && savedMember != null) {
      await _selectSavedProfile(storage, savedMember.profiles.first.id);
      if (ref.mounted && state != input) state = input;
      return null;
    }
    // 이 경로를 모르는 옛 서버만 낱개 저장으로 (예시 일과 없음)
    if (savedFailure == null || !MemberRepository.isRouteMissing(savedFailure)) {
      return savedFailure ?? const AppFailure(fault: NetworkFault.app);
    }

    // 옛 서버 낱개 저장 — 하나가 실패해도 나머지는 시도한다. (`??=` 로 이으면 앞이 실패할 때
    // 뒤 호출이 통째로 건너뛰어진다.)
    final failures = <AppFailure?>[
      await member.updateNickname(input.childNickname),
      await member.updateSupportGoals(
        input.supportGoals.map((g) => g.apiValue).toList(),
      ),
      if (character != null) await member.updateCharacter(character.apiValue),
      await member.updateImageStyle(input.imageStyle.apiValue),
    ];
    // 저장하는 사이 서버 응답이 상태를 비웠다면 저장한 값으로 되돌린다 — 설정 화면이 기본값을 보이지 않게.
    if (ref.mounted && state != input) state = input;
    // 처음 실패한 이유를 돌려준다
    return failures.whereType<AppFailure>().firstOrNull;
  }

  /// 서버가 저장한 이룸이를 고른 이룸이로 (이후 요청이 같은 이룸이를 가리키게)
  Future<void> _selectSavedProfile(LocalStorage storage, String profileId) async {
    try {
      await storage.setSelectedProfileId(profileId);
    } catch (e, stack) {
      AppLogger.error('[onboarding] saved profile selection failed (saved on server)', e, stack);
    }
  }
}
