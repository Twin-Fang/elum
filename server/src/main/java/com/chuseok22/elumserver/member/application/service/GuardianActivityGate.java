package com.chuseok22.elumserver.member.application.service;

import com.chuseok22.elumserver.member.infrastructure.repository.MemberRepository;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import java.time.LocalDateTime;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

/**
 * 예약 AI 작업 대상 판단: 최근(설정 일수) 보호자 휴대폰으로 들어온 회원만 (#1707)
 */
@Service
@RequiredArgsConstructor
public class GuardianActivityGate {

  private final MemberRepository memberRepository;
  private final SystemConfigService systemConfigService;

  /// 이 시각 이후 활동이면 "들어오는 보호자"
  public LocalDateTime activeAfter() {
    return LocalDateTime.now().minusDays(systemConfigService.getInt(ConfigKey.AI_ACTIVE_GUARDIAN_DAYS));
  }

  /// 받은 순서 그대로, 최근 활동한 회원만
  public List<String> recentlyActiveAmong(List<String> memberIds) {
    if (memberIds.isEmpty()) {
      return List.of();
    }
    List<String> activeIds = memberRepository.findIdsWithGuardianActivityAfter(memberIds, activeAfter());
    return memberIds.stream().filter(activeIds::contains).toList();
  }
}
