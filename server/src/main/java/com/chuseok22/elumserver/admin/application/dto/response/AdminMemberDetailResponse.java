package com.chuseok22.elumserver.admin.application.dto.response;

import com.chuseok22.elumserver.admin.application.format.AdminAccountKindBadges;
import com.chuseok22.elumserver.admin.application.format.AdminPlanBadges;
import com.chuseok22.elumserver.ai.infrastructure.entity.AiCallLog;
import com.chuseok22.elumserver.ai.infrastructure.repository.AiCallLogRepository.MemberAiUsage;
import com.chuseok22.elumserver.license.core.AppliedPlan;
import com.chuseok22.elumserver.member.core.MemberAccountKind;
import com.chuseok22.elumserver.member.infrastructure.entity.CharacterType;
import com.chuseok22.elumserver.member.infrastructure.entity.Member;
import com.chuseok22.elumserver.member.infrastructure.entity.Profile;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import com.chuseok22.elumserver.member.infrastructure.entity.SupportGoal;
import com.chuseok22.elumserver.routine.infrastructure.entity.Routine;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;

public record AdminMemberDetailResponse(
  String id,
  String username,
  String nickname,
  CharacterType character,
  MemberStatus status,
  Set<SupportGoal> supportGoals,
  Integer totalStars,
  LocalDateTime createdAt,
  LocalDateTime lastLoginAt,
  LocalDateTime lastActivityAt,
  Integer loginCount,
  long aiCallCount,
  long totalTokens,
  double estimatedCostUsd,
  List<AdminMemberRoutineSummary> routines,
  List<AiCallLog> recentAiCalls,
  /// 구독 행 요약 (상태·발급 경로·기간·사유): Pro 발급·회수 폼이 묶인 쪽
  AdminSubscriptionSummary subscription,
  /// 지금 앱에 적용되는 요금제와 출처 (구독 + 선물·체험): 머리 배지
  AppliedPlan appliedPlan,
  /// 요금제 부여·회수 이력 (최신순)
  List<AdminSubscriptionHistoryLine> planHistory,
  LocalDateTime withdrawnAt,
  LocalDateTime retentionExpiresAt,
  /// 이룸이별 공동 보호자·초대 코드·기기 연결, 푸시 기기 (조회 실패 시 isLoadFailed)
  AdminMemberConnections connections,
  /// 관리자 운영 메모와 마지막 저장 시각·관리자 (#656, 없으면 null)
  String adminMemo,
  LocalDateTime adminMemoChangedAt,
  String adminMemoChangedBy,
  /// 계정 종류와 마지막 변경 시각·관리자 (#1436, 바꾼 적 없으면 null)
  MemberAccountKind accountKind,
  LocalDateTime accountKindChangedAt,
  String accountKindChangedBy
) {

  /// @param retentionExpiresAt 탈퇴 계정의 보관 만료 예정일. 탈퇴하지 않았으면 null
  public static AdminMemberDetailResponse of(
    Member member, Profile profile, List<Routine> routines, MemberAiUsage aiUsage,
    List<AiCallLog> recentAiCalls, AdminSubscriptionSummary subscription, AppliedPlan appliedPlan,
    List<AdminSubscriptionHistoryLine> planHistory, LocalDateTime retentionExpiresAt
  ) {
    List<AdminMemberRoutineSummary> routineSummaries = routines.stream()
      .map(AdminMemberRoutineSummary::from)
      .toList();
    return new AdminMemberDetailResponse(
      member.getId(),
      member.getUsername(),
      profile == null ? null : profile.getNickname(),
      profile == null ? null : profile.getCharacter(),
      member.getStatus(),
      profile == null ? Set.of() : profile.getSupportGoals(),
      profile == null ? 0 : profile.getTotalStars(),
      member.getCreatedAt(),
      member.getLastLoginAt(),
      member.getLastActivityAt(),
      member.getLoginCount(),
      aiUsage == null ? 0 : aiUsage.getCallCount(),
      aiUsage == null ? 0 : aiUsage.getTotalTokens(),
      aiUsage == null ? 0 : aiUsage.getTotalCostUsd(),
      routineSummaries,
      recentAiCalls,
      subscription,
      appliedPlan == null ? AppliedPlan.FREE : appliedPlan,
      planHistory,
      member.getWithdrawnAt(),
      retentionExpiresAt,
      AdminMemberConnections.empty(),
      member.getAdminMemo(),
      member.getAdminMemoChangedAt(),
      member.getAdminMemoChangedBy(),
      member.getAccountKind(),
      member.getAccountKindChangedAt(),
      member.getAccountKindChangedBy()
    );
  }

  /// 연결 정보만 바꾼 사본 (연결 정보는 다른 트랜잭션에서 따로 조회)
  public AdminMemberDetailResponse withConnections(AdminMemberConnections newConnections) {
    return new AdminMemberDetailResponse(
      id, username, nickname, character, status, supportGoals, totalStars, createdAt, lastLoginAt, lastActivityAt,
      loginCount, aiCallCount, totalTokens, estimatedCostUsd, routines, recentAiCalls, subscription, appliedPlan,
      planHistory, withdrawnAt, retentionExpiresAt, newConnections, adminMemo, adminMemoChangedAt, adminMemoChangedBy,
      accountKind, accountKindChangedAt, accountKindChangedBy
    );
  }

  /// 계정 종류 배지 색 (일반이면 null: 배지 없음)
  public String accountKindTone() {
    return AdminAccountKindBadges.toneOf(accountKind);
  }

  /// 적용 요금제 출처 배지 색 (Free 면 null: 배지 없음)
  public String appliedPlanSourceTone() {
    return AdminPlanBadges.toneOf(appliedPlan.source());
  }

  /// 계정 종류 선택지 4개 (일반, 내부, 테스트, 스토어 심사)
  public List<MemberAccountKind> accountKindOptions() {
    return List.of(MemberAccountKind.values());
  }

  /// 가장 최근 요금제 변경. 이력이 없으면 null (화면의 "마지막 변경" 표시용)
  public AdminSubscriptionHistoryLine lastPlanChange() {
    return planHistory.isEmpty() ? null : planHistory.get(0);
  }

  // 루틴 상태별 개수 — 템플릿에서 바로 쓰는 헬퍼.
  public long routineCountOf(String statusName) {
    return routines.stream().filter(routine -> routine.status().name().equals(statusName)).count();
  }
}
