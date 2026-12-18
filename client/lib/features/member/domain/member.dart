import 'package:flutter/foundation.dart';

import '../../../shared/models/image_style.dart';
import '../../profile/domain/profile_summary.dart';
import 'elumi_streak.dart';
import 'guardian_account.dart';
import 'member_subscription.dart';
import 'plan_entitlements.dart';

/// 보호자 회원 정보 — 서버 `MemberResponse`에 대응한다.
///
/// 출처: server/.../member/application/dto/response/MemberResponse.java
@immutable
class Member {
  const Member({
    this.id,
    this.nickname,
    this.totalStars = 0,
    this.supportGoals = const [],
    this.imageStyle = ImageStyle.character,
    this.profiles = const [],
    this.entitlements = PlanEntitlements.free,
    this.proPlanEntitlements,
    this.subscription,
    this.account,
    this.streak = ElumiStreak.none,
    bool? profilesKnown,
  }) : _profilesKnown = profilesKnown;

  /// 아이 호칭. 미설정이면 null이다 (서버가 null을 준다).
  final String? nickname;

  /// 누적 획득 별 개수
  final int totalStars;

  /// 선택한 도움 목표의 서버 enum 값
  final List<String> supportGoals;

  /// 카드 그림 방식. 필드가 없거나 모르는 값이면 캐릭터 그림이다 —
  /// 필드가 없거나 새 값이 와도 화면이 죽지 않는다.
  final ImageStyle imageStyle;

  /// 연결된 이룸이 목록 — 먼저 연결된 차례 (`MemberResponse.profiles`).
  ///
  /// 필드가 없거나 모양이 달라도 빈 목록이다. 위 [nickname] 등은 `X-Profile-Id` 로
  /// 짚은 이룸이(없으면 첫 이룸이)의 값이다.
  final List<ProfileSummary> profiles;

  /// 보호자 회원 id (UUID 문자열). 스토어 결제에 실어 구매를 이 계정에 묶는다. 모르면 null
  final String? id;

  /// 서버 권한 묶음 (Pro 판정·Pro 기능별 사용 가능). 화면은 이것 대신 `planAccessProvider` 를 본다
  final PlanEntitlements entitlements;

  /// Pro 요금제가 지금 주는 권한 (`proPlanEntitlements`, #1165). 이전 서버면 null
  final PlanEntitlements? proPlanEntitlements;

  /// 내 요금제 표시용 구독 상태 (만료일·자동 갱신·유예). 이전 서버면 null
  final MemberSubscription? subscription;

  /// 보호자 본인 표시 정보 (닉네임·가입 방법·가린 이메일·가입일). 내 정보 상단 카드용
  ///
  /// `account` 필드가 없는 이전 서버면 null — 카드가 "이메일 비공개"로 잘못 보이지 않게 정보 줄을 뺀다.
  final GuardianAccount? account;

  /// 위 당사자 이룸이의 연속 기록 (Free 포함). 필드 없는 이전 서버면 0일
  final ElumiStreak streak;

  final bool? _profilesKnown;

  /// 응답에 이룸이 목록이 **있었는가.** 다중 보호자 이전 서버는 필드가 없다 — 그때 빈
  /// [profiles] 는 "이룸이가 없다"가 아니라 "모른다"다. 둘을 섞으면 그런 서버를 만난 앱이 이룸이
  /// 정보를 비우고 온보딩으로 돌려보낸다.
  ///
  /// 직접 만들 때 정하지 않으면 **목록이 비어 있지 않을 때만** 안다고 본다 — 비어 있는 것을
  /// "없다"로 읽는 쪽은 서버 응답을 읽은 [Member.fromJson] 뿐이다.
  bool get profilesKnown => _profilesKnown ?? profiles.isNotEmpty;

  /// 화면에 쓰이는 값이 모두 같은가. 주기 갱신이 같은 값으로 구독자를 다시 그리지 않게 하려는 비교다.
  bool sameAs(Member other) {
    if (id != other.id ||
        nickname != other.nickname ||
        totalStars != other.totalStars ||
        imageStyle != other.imageStyle ||
        entitlements != other.entitlements ||
        proPlanEntitlements != other.proPlanEntitlements ||
        subscription != other.subscription ||
        account != other.account ||
        streak != other.streak ||
        profilesKnown != other.profilesKnown ||
        !listEquals(supportGoals, other.supportGoals) ||
        profiles.length != other.profiles.length) {
      return false;
    }
    for (var i = 0; i < profiles.length; i++) {
      final a = profiles[i];
      final b = other.profiles[i];
      if (a.id != b.id ||
          a.nickname != b.nickname ||
          a.character != b.character ||
          a.imageStyle != b.imageStyle) {
        return false;
      }
    }
    return true;
  }

  /// 서버 응답 파싱. 필드가 비거나 타입이 달라도 예외를 던지지 않는다.
  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'] is String ? json['id'] as String : null,
      nickname: json['nickname']?.toString(),
      totalStars: switch (json['totalStars']) {
        final int v => v,
        final String v => int.tryParse(v) ?? 0,
        _ => 0,
      },
      supportGoals: switch (json['supportGoals']) {
        final List<dynamic> list => list.map((e) => e.toString()).toList(),
        _ => const <String>[],
      },
      imageStyle: ImageStyle.fromApiValue(
        json['imageStyle'] is String ? json['imageStyle'] as String : null,
      ),
      profiles: switch (json['profiles']) {
        final List<dynamic> list =>
          list.map(ProfileSummary.tryParse).whereType<ProfileSummary>().toList(),
        _ => const <ProfileSummary>[],
      },
      entitlements: PlanEntitlements.fromJson(json['entitlements']),
      // 필드 없음(이전 서버) > null: 앱 기본 Pro 묶음으로 봄 (PlanAccess)
      proPlanEntitlements: json['proPlanEntitlements'] is Map
          ? PlanEntitlements.fromJson(json['proPlanEntitlements'])
          : null,
      subscription: MemberSubscription.tryParse(json['subscription']),
      account: json['account'] is Map ? GuardianAccount.fromMemberJson(json) : null,
      streak: ElumiStreak.fromMemberJson(json),
      profilesKnown: json['profiles'] is List,
    );
  }
}
