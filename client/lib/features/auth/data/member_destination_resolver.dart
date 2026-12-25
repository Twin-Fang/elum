import 'package:dio/dio.dart';

import '../../../core/network/profile_header_interceptor.dart';
import '../../../core/notifications/routine_reminder_reset_hook.dart';
import '../../../core/storage/local_storage.dart';
import 'auth_result.dart';

/// 암호 찾기 로그인의 계정 불일치 신호 (밖으로 나가지 않음)
class OtherAccountException implements Exception {
  const OtherAccountException();
}

/// 로그인 직후 회원 정보 조회 > 검증 > 이 기기 저장값 교체 > 다음 화면 갈래
class MemberDestinationResolver {
  MemberDestinationResolver({
    required Dio dio,
    required LocalStorage storage,
    RoutineReminderReset? resetRoutineReminders,
  }) : _dio = dio,
       _storage = storage,
       _resetRoutineReminders = resetRoutineReminders;

  final Dio _dio;
  final LocalStorage _storage;
  final RoutineReminderReset? _resetRoutineReminders;

  /// 다음에 보여줄 화면을 정한다. 요청 한 번으로 끝내기 위해 회원 정보에
  /// 동의 완료 여부를 함께 담아 받는다.
  ///
  /// 순서는 **동의 → 아이 정보 → 홈**이다. 동의를 마지막에 받으면 아이 정보를
  /// 다 입력한 뒤 거부했을 때 그 입력이 전부 버려진다.
  Future<AuthOutcome> resolve(
    String? previousOwner,
    String? previousProfile,
    String access, {
    bool isPinRecovery = false,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/member/me',
      options: Options(
        headers: {'Authorization': 'Bearer $access'},
        extra: {ProfileHeaderInterceptor.skipKey: true},
      ),
    );
    var body = response.data;
    final memberId = body?['id'];
    if (body == null ||
        memberId is! String ||
        memberId.isEmpty ||
        body['requiredConsentsCompleted'] is! bool) {
      throw const FormatException('invalid member snapshot');
    }
    final sameAccount = previousOwner == memberId;
    // 암호 찾기: 쓰던 계정이 아니면 본인 확인 실패 (다른 계정으로 잠금만 지우는 것 차단, #1664)
    if (isPinRecovery && previousOwner != null && !sameAccount) {
      throw const OtherAccountException();
    }
    final profiles = body['profiles'];
    if (profiles != null && profiles is! List) {
      throw const FormatException('invalid profile list');
    }
    String? selectedId;
    if (profiles is List && profiles.isNotEmpty) {
      if (profiles.any(
        (p) => p is! Map || p['id'] is! String || (p['id'] as String).isEmpty,
      )) {
        throw const FormatException('invalid profile');
      }
      selectedId =
          sameAccount &&
              profiles.any((p) => (p as Map)['id'] == previousProfile)
          ? previousProfile
          : (profiles.first as Map)['id'] as String;
      // 최초 응답은 첫 프로필의 정보다. 이전 선택이 살아있으면 그 프로필로 다시 읽는다.
      if (selectedId != (profiles.first as Map)['id']) {
        final selected = await _dio.get<Map<String, dynamic>>(
          '/api/member/me',
          options: Options(
            headers: {
              'Authorization': 'Bearer $access',
              ProfileHeaderInterceptor.headerName: selectedId,
            },
            extra: {ProfileHeaderInterceptor.skipKey: true},
          ),
        );
        body = selected.data;
        if (body == null ||
            body['id'] != memberId ||
            body['requiredConsentsCompleted'] != true) {
          throw const FormatException('invalid selected member snapshot');
        }
      }
    }
    final nickname = body['nickname'];
    if (nickname != null && nickname is! String) {
      throw const FormatException('invalid nickname');
    }
    final goals = body['supportGoals'];
    if (goals != null && (goals is! List || goals.any((g) => g is! String))) {
      throw const FormatException('invalid support goals');
    }
    final character = body['character'];
    final imageStyle = body['imageStyle'];
    if ((character != null && character is! String) ||
        (imageStyle != null && imageStyle is! String)) {
      throw const FormatException('invalid profile settings');
    }
    // 응답을 검증한 뒤에만 계정 범위 로컬 상태를 교체한다. 조회 실패는 기존 큐를 보존한다.
    if (!sameAccount) {
      await _storage.clearAll();
      await resetRoutineRemindersSafely(
        _resetRoutineReminders,
        reason: 'sign in other account',
      );
    }
    if (sameAccount &&
        previousProfile != null &&
        selectedId != previousProfile) {
      await _storage.clearChildProfile();
    }
    // 암호 찾기: 계정 확인이 끝난 뒤에만 지움 (뒤에서 암호 만들기로 이어짐)
    if (isPinRecovery) await _storage.clearPin();
    await _storage.setAccountMemberId(memberId);
    await _storage.setElumiDevice(false);
    // `연결이 끊어졌어요` 표식은 남긴다 — 끊긴 이룸이 휴대폰은 로그인한 뒤 연결 화면에서 그 말을 듣는다.
    // 다시 연결하면 내려간다.
    await _storage.setResumeOnElumiScreen(false);
    await _storage.setSelectedRole('guardian');
    if (body['requiredConsentsCompleted'] != true) {
      await _storage.clearChildProfile();
      return AuthOutcome.consentRequired;
    }
    if ((profiles is List && profiles.isEmpty) ||
        nickname == null ||
        nickname.trim().isEmpty) {
      await _storage.clearChildProfile();
      return AuthOutcome.onboarding;
    }
    if (selectedId != null) await _storage.setSelectedProfileId(selectedId);
    await _storage.setNickname(nickname);
    await _storage.setGoals(goals is List ? goals.cast<String>() : const []);
    await _storage.setCharacter(character is String ? character : '');
    await _storage.setImageStyle(imageStyle is String ? imageStyle : 'CARTOON');
    await _storage.setOnboardingCompleted(true);
    return AuthOutcome.home;
  }
}
