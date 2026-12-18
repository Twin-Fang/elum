import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../member/application/member_providers.dart';
import '../../onboarding/application/onboarding_notifier.dart';
import '../../profile/application/profile_display_name.dart';
import '../../profile/application/profile_session.dart';

/// 이룸이 화면이 부르는 이름 하나: 선택한 프로필 이름 > 회원 이름 > 온보딩 이름 (홈·별 화면·일과완료 공통)
final elumiDisplayNameProvider = Provider<String>(
  (ref) => resolveProfileDisplayName(
    ref.watch(memberProvider).value,
    ref.watch(profileSessionProvider.select((session) => session.selectedId)),
    ref.watch(onboardingProvider).displayName,
  ),
);
