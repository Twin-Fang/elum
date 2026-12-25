package com.chuseok22.elumserver.member.application.service;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.link.infrastructure.entity.DeviceLink;
import com.chuseok22.elumserver.link.infrastructure.repository.DeviceLinkRepository;
import com.chuseok22.elumserver.member.application.dto.response.FamilyTimeZoneResponse;
import com.chuseok22.elumserver.member.application.service.ProfileAccessGuard.ProfileAction;
import com.chuseok22.elumserver.member.core.FamilyTime;
import com.chuseok22.elumserver.member.infrastructure.entity.Profile;
import com.chuseok22.elumserver.member.infrastructure.entity.ProfileGuardian;
import com.chuseok22.elumserver.member.infrastructure.repository.ProfileGuardianRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 가족 시간대: 휴대폰별 새 앱 여부 기록, 보호자 값 저장, 적용값 결정 (#1744)
 * 옛 앱은 일과를 서울 날짜로 한 번 더 거름 > 모든 보호자·이룸이 휴대폰이 새 앱일 때만 보호자 값, 아니면 서울
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class FamilyTimeZoneService {

  /** 새 앱이 요청마다 싣는 헤더 (앱 dio_client.dart) */
  public static final String AWARE_HEADER = "X-Elum-Time-Zone-Aware";

  private final ProfileAccessGuard profileAccessGuard;
  private final ProfileGuardianRepository profileGuardianRepository;
  private final DeviceLinkRepository deviceLinkRepository;

  /// 오늘·지난 일과 조회 때: 이 휴대폰의 새 앱 여부 기록 > 적용값 다시 정함 (옛 앱으로 되돌아간 경우 포함)
  @Transactional
  public void observe(Caller caller, String awareHeader) {
    Profile profile = profileAccessGuard.profileFor(caller, ProfileAction.VIEW);
    markPhone(caller, profile, awareHeader != null);
    applyTimeZone(profile);
  }

  /// 시간대 확인 > 새 앱 기록 > 보호자 값만 저장 > 이 가족에 적용 중인 시간대
  @Transactional
  public FamilyTimeZoneResponse report(Caller caller, String timeZone) {
    if (!FamilyTime.isSupportedZoneId(timeZone)) {
      throw new CustomException(ErrorCode.INVALID_INPUT_VALUE);
    }
    Profile profile = profileAccessGuard.profileFor(caller, ProfileAction.VIEW);
    markPhone(caller, profile, true);
    if (!caller.isElumi()) {
      profile.setGuardianTimeZone(timeZone);
    }
    applyTimeZone(profile);
    return new FamilyTimeZoneResponse(profile.getTimeZone());
  }

  // 이룸이는 연결 기기 1건, 보호자는 관계 1건에 기록
  private void markPhone(Caller caller, Profile profile, boolean isAware) {
    if (caller.isElumi()) {
      deviceLinkRepository.findById(caller.linkId()).ifPresent(link -> link.setTimeZoneAware(isAware));
      return;
    }
    profileGuardianRepository.findByProfileIdAndMemberId(profile.getId(), caller.memberId())
      .ifPresent(guardian -> guardian.setTimeZoneAware(isAware));
  }

  private void applyTimeZone(Profile profile) {
    boolean isEveryPhoneAware =
      profileGuardianRepository.findAllByProfileIdOrderByJoinedAtAsc(profile.getId()).stream()
        .allMatch(ProfileGuardian::isTimeZoneAware)
      && deviceLinkRepository.findAllByProfileId(profile.getId()).stream()
        .filter(DeviceLink::isLinked)
        .allMatch(DeviceLink::isTimeZoneAware);
    String timeZone = isEveryPhoneAware ? profile.getGuardianTimeZone() : FamilyTime.DEFAULT_ZONE_ID;
    if (!timeZone.equals(profile.getTimeZone())) {
      log.info("[family time zone] changed : profileId={}, {} -> {}", profile.getId(), profile.getTimeZone(), timeZone);
      profile.setTimeZone(timeZone);
    }
  }
}
