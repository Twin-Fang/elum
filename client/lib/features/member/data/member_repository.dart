import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/app_failure.dart';
import '../../../core/network/guarded_call.dart';
import '../../../core/network/profile_header_interceptor.dart';
import '../../../core/network/server_error_code.dart';
import '../../../app/dio_provider.dart';
import '../domain/member.dart';

/// 회원 정보 저장소.
///
/// **절대 throw하지 않는다.** 서버가 죽어도 홈 화면은 떠야 한다
/// (docs 원칙 6번). 실패하면 null을 돌려주고 화면이 로컬 값으로 fallback한다.
class MemberRepository {
  MemberRepository({required Dio dio}) : _dio = dio;

  final Dio _dio;

  static const _repo = 'MemberRepository';

  Future<Member?> getMyInfo() async {
    try {
      return await logged<Member?>(_repo, 'getMyInfo', () async {
        final response = await _dio.get<Map<String, dynamic>>('/api/member/me');
        final body = response.data;
        if (body == null) return null;
        return Member.fromJson(body);
      });
    } catch (_) {
      // 실패 로그는 logged 가 남겼다. 홈은 로컬 온보딩 값으로 뜬다.
      return null;
    }
  }

  /// 내 몫의 새 이룸이를 만든다 (`POST /api/member/profile` ).
  ///
  /// 마지막 이룸이에서 나간 보호자가 이룸이를 다시 등록하려면 저장 API 보다 먼저 불러야 한다 —
  /// 이룸이가 없으면 서버가 저장을 `404 PROFILE_NOT_FOUND` 로 막는다. 서버는 **멱등**이라 이미
  /// 이룸이가 있으면 아무것도 만들지 않고 지금 상태를 200 으로 준다.
  ///
  /// 응답은 [getMyInfo] 와 같은 모양이다. **이룸이 목록이 없는 응답은 성공으로 읽지 않는다** —
  /// 어느 이룸이가 생겼는지 모르면 이어서 저장할 수 없다.
  Future<Attempt<Member>> createProfile() async {
    return guarded(_repo, 'createProfile', () async {
      final response = await _dio.post<Map<String, dynamic>>('/api/member/profile');
      final body = response.data;
      final member = body == null ? null : Member.fromJson(body);
      if (member == null || member.profiles.isEmpty) {
        // 목록이 없으면 어느 이룸이가 생겼는지 몰라 실패로 본다
        throw const AppFailure(fault: NetworkFault.app);
      }
      return member;
    });
  }

  /// 온보딩 완료 한 번 저장: 이룸이 확보 > 호칭·목표·캐릭터·그림 방식 > 예시 일과 (서버 한 트랜잭션)
  ///
  /// 고른 이룸이 헤더를 싣지 않는다. 탈퇴 후 재가입처럼 지워진 이룸이 id 가 남아 있어도 내 이룸이에 저장된다.
  Future<Attempt<Member>> completeOnboarding({
    required String nickname,
    required List<String> supportGoals,
    required String? character,
    required String imageStyle,
    required List<String> exampleCategories,
  }) {
    return guarded(_repo, 'completeOnboarding', () async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/member/onboarding',
        data: {
          'nickname': nickname,
          'supportGoals': supportGoals,
          'character': ?character,
          'imageStyle': imageStyle,
          'exampleCategories': exampleCategories,
        },
        options: Options(extra: {ProfileHeaderInterceptor.skipKey: true}),
      );
      final body = response.data;
      final member = body == null ? null : Member.fromJson(body);
      if (member == null || member.profiles.isEmpty) {
        // 어느 이룸이에 저장됐는지 몰라 실패로 본다
        throw const AppFailure(fault: NetworkFault.app);
      }
      return member;
    });
  }

  /// 이 경로를 모르는 서버(다중 보호자 이전)가 준 실패인가.
  ///
  /// 서버가 코드를 붙인 404(예: `PROFILE_NOT_FOUND`)는 해당하지 않는다 — 그건 경로가 있는
  /// 서버가 한 말이다. 코드 없는 404·405 만 "그런 API 가 없다"로 읽는다.
  static bool isRouteMissing(AppFailure failure) {
    final s = failure.server;
    if (s == null || s.code != ServerErrorCode.unknown) return false;
    return s.statusCode == 404 || s.statusCode == 405;
  }

  /// 이룸이 호칭 저장. [profileId] 가 있으면 그 이룸이, 없으면 고른 이룸이다.
  Future<AppFailure?> updateNickname(
    String nickname, {
    String? profileId,
  }) async {
    // 서버에는 없고 로컬에만 남은 상태라, 실패를 호출부에 돌려줘 사용자에게 알리게 한다
    final r = await guarded<void>(
      _repo,
      'updateNickname',
      () => _dio.patch<dynamic>(
        '/api/member/nickname',
        data: {'nickname': nickname},
        options: _targetProfileOptions(profileId),
      ),
    );
    return r.failure;
  }

  /// 보호자 본인 닉네임 저장 (`PATCH /api/member/account/nickname`). 응답은 [getMyInfo] 와 같은 모양
  ///
  /// 거절 4종: 형식 · 금지어 · 중복 · 7일 제한 (`NICKNAME_*`). 이룸이 호칭은 [updateNickname]
  Future<Attempt<Member>> updateGuardianNickname(String nickname) {
    return guarded(_repo, 'updateGuardianNickname', () async {
      final response = await _dio.patch<Map<String, dynamic>>(
        '/api/member/account/nickname',
        data: {'nickname': nickname},
      );
      final body = response.data;
      // 응답 모양이 다르면 저장 여부를 몰라 실패로 본다 (다시 받기로 맞춤)
      if (body == null) throw const AppFailure(fault: NetworkFault.app);
      return Member.fromJson(body);
    });
  }

  /// 도움 목표 저장 (전체 교체).
  ///
  /// ⚠️ [goals]는 서버 enum 값이어야 한다
  /// (`STEP_BY_STEP` / `PREPARE_ITEMS` / `PREPARE_NEW` / `INDEPENDENT`).
  /// 없는 값을 보내면 서버가 400을 준다.
  Future<AppFailure?> updateSupportGoals(List<String> goals) async {
    // 서버에는 없고 로컬에만 남은 상태라, 실패를 호출부에 돌려줘 사용자에게 알리게 한다
    final r = await guarded<void>(
      _repo,
      'updateSupportGoals',
      () => _dio.patch<dynamic>(
        '/api/member/support-goals',
        data: {'supportGoals': goals},
      ),
    );
    return r.failure;
  }

  /// 캐릭터 저장. 온보딩 결과를 서버와 맞춘다.
  ///
  /// ⚠️ [character]는 서버 `CharacterType` enum 값이어야 한다 (`LULU` / `POPO`).
  /// `CardCharacter.apiValue`를 그대로 넘긴다. 없는 값을 보내면 서버가 400을 준다.
  /// [profileId] 가 있으면 그 이룸이, 없으면 고른 이룸이다.
  Future<AppFailure?> updateCharacter(
    String character, {
    String? profileId,
  }) async {
    // 서버에는 없고 로컬에만 남은 상태라, 실패를 호출부에 돌려줘 사용자에게 알리게 한다
    final r = await guarded<void>(
      _repo,
      'updateCharacter',
      () => _dio.patch<dynamic>(
        '/api/member/character',
        data: {'character': character},
        options: _targetProfileOptions(profileId),
      ),
    );
    return r.failure;
  }

  /// 카드 그림 방식 저장.
  ///
  /// ⚠️ [imageStyle]은 서버 enum 값이어야 한다 (`CARTOON` / `REALISTIC` /
  /// `PHOTO_ONLY`). `ImageStyle.apiValue`를 그대로 넘긴다.
  /// 대상 프로필은 캐릭터 저장과 같은 방식으로 정해진다(인증 인터셉터).
  /// [profileId] 가 있으면 그 이룸이, 없으면 고른 이룸이다.
  Future<AppFailure?> updateImageStyle(
    String imageStyle, {
    String? profileId,
  }) async {
    // 서버에는 없고 로컬에만 남은 상태라, 실패를 호출부에 돌려줘 사용자에게 알리게 한다
    final r = await guarded<void>(
      _repo,
      'updateImageStyle',
      () => _dio.patch<dynamic>(
        '/api/member/image-style',
        data: {'imageStyle': imageStyle},
        options: _targetProfileOptions(profileId),
      ),
    );
    return r.failure;
  }

  /// 저장 대상 이룸이 지정 (null 이면 고른 이룸이 그대로)
  static Options? _targetProfileOptions(String? profileId) => profileId == null
      ? null
      : Options(extra: {ProfileHeaderInterceptor.targetProfileKey: profileId});
}

/// 회원 정보 저장소. 인증 인터셉터가 붙은 [dioProvider]를 쓴다.
final memberRepositoryProvider = Provider<MemberRepository>(
  (ref) => MemberRepository(dio: ref.watch(dioProvider)),
);
