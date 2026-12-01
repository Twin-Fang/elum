package com.chuseok22.elumserver.admin.application.dto.response;

import com.chuseok22.elumserver.ai.infrastructure.repository.AiCallLogRepository.MemberAiUsage;
import com.chuseok22.elumserver.license.core.AppliedPlan;
import com.chuseok22.elumserver.license.core.PlanType;
import com.chuseok22.elumserver.license.core.SubscriptionSource;
import com.chuseok22.elumserver.license.infrastructure.entity.SubscriptionHistory;
import com.chuseok22.elumserver.member.core.MemberAccountKind;
import com.chuseok22.elumserver.member.infrastructure.entity.CharacterType;
import com.chuseok22.elumserver.member.infrastructure.entity.Member;
import com.chuseok22.elumserver.member.infrastructure.entity.Profile;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import com.chuseok22.elumserver.member.infrastructure.entity.SupportGoal;
import com.chuseok22.elumserver.auth.infrastructure.oauth.OAuthProvider;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;

// 회원 목록 한 줄 — 프로필에 루틴수·AI 사용량·최근 활동을 붙여 운영 판단이 한 화면에서 되게 한다.
public record AdminMemberResponse(
  String id,
  String username,
  String nickname,
  CharacterType character,
  MemberStatus status,
  Set<SupportGoal> supportGoals,
  Integer totalStars,
  long routineCount,
  long aiCallCount,
  long totalTokens,
  double estimatedCostUsd,
  LocalDateTime lastActivityAt,
  LocalDateTime createdAt,
  LocalDateTime withdrawnAt,
  LocalDateTime retentionExpiresAt,
  /// 지금 앱에 적용되는 요금제 (구독 Pro + 선물·체험 Pro, 만료된 Pro 는 FREE)
  PlanType plan,
  /// 적용 중인 Pro 의 종료일. 무기한이거나 Pro 가 아니면 null
  LocalDateTime planExpiresAt,
  /// 적용 중인 Pro 의 출처 (구독 행 출처 또는 선물·프로모션). Free 면 null
  SubscriptionSource planSource,
  /// 요금제 마지막 변경 시각·변경자. 이력이 없으면 null
  LocalDateTime planLastChangedAt,
  String planLastChangedBy,
  /// 이 보호자가 연결된 이룸이 수, 그 이룸이들을 돌보는 보호자 수(본인 포함). 목록 보강 전에는 0
  long profileCount,
  long guardianCount,
  /// 연결된 로그인 제공자 (제공자 순서 고정). 목록 보강 전에는 빈 목록
  List<OAuthProvider> loginProviders,
  /// 계정 종류 (#1436, 일반이 아니면 목록에 배지)
  MemberAccountKind accountKind
) {

  public AdminMemberResponse {
    loginProviders = loginProviders == null ? List.of() : List.copyOf(loginProviders);
  }

  /// @param retentionExpiresAt 탈퇴 계정의 보관 만료 예정일. 탈퇴하지 않았으면 null
  /// @param appliedPlan        EntitlementService 의 적용 요금제. 없으면 null (Free 로 봄)
  /// @param lastPlanChange     요금제 마지막 변경 이력. 없으면 null
  public static AdminMemberResponse of(
    Member member, Profile profile, long routineCount, MemberAiUsage aiUsage,
    LocalDateTime retentionExpiresAt, AppliedPlan appliedPlan, SubscriptionHistory lastPlanChange
  ) {
    // 탈퇴 계정은 구독을 지웠으므로 무료 (선물·체험 판정이 가입 시각만 보고 Pro 로 내지 않게)
    boolean shouldTreatAsFree = appliedPlan == null || member.getStatus() == MemberStatus.WITHDRAWN;
    AppliedPlan planOrFree = shouldTreatAsFree ? AppliedPlan.FREE : appliedPlan;
    return new AdminMemberResponse(
      member.getId(),
      member.getUsername(),
      profile == null ? null : profile.getNickname(),
      profile == null ? null : profile.getCharacter(),
      member.getStatus(),
      profile == null ? Set.of() : profile.getSupportGoals(),
      profile == null ? 0 : profile.getTotalStars(),
      routineCount,
      aiUsage == null ? 0 : aiUsage.getCallCount(),
      aiUsage == null ? 0 : aiUsage.getTotalTokens(),
      aiUsage == null ? 0 : aiUsage.getTotalCostUsd(),
      member.getLastActivityAt(),
      member.getCreatedAt(),
      member.getWithdrawnAt(),
      retentionExpiresAt,
      planOrFree.plan(),
      planOrFree.isPro() ? planOrFree.expiresAt() : null,
      planOrFree.source(),
      lastPlanChange == null ? null : lastPlanChange.getChangedAt(),
      lastPlanChange == null ? null : lastPlanChange.getChangedBy(),
      0,
      0,
      List.of(),
      member.getAccountKind()
    );
  }

  /// 목록 보강: 이룸이·보호자 수, 로그인 제공자를 채운 사본
  public AdminMemberResponse withGuardianshipAndProviders(
    long profileCountToSet, long guardianCountToSet, List<OAuthProvider> loginProvidersToSet
  ) {
    return new AdminMemberResponse(id, username, nickname, character, status, supportGoals, totalStars,
      routineCount, aiCallCount, totalTokens, estimatedCostUsd, lastActivityAt, createdAt, withdrawnAt,
      retentionExpiresAt, plan, planExpiresAt, planSource, planLastChangedAt, planLastChangedBy,
      profileCountToSet, guardianCountToSet, loginProvidersToSet, accountKind);
  }
}
