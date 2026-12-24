package com.chuseok22.elumserver.member.application.service;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.link.infrastructure.repository.DeviceLinkRepository;
import com.chuseok22.elumserver.member.application.dto.response.FamilyTimeZoneResponse;
import com.chuseok22.elumserver.member.application.service.ProfileAccessGuard.ProfileAction;
import com.chuseok22.elumserver.member.core.FamilyTime;
import com.chuseok22.elumserver.member.infrastructure.entity.Profile;
import java.util.List;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 가족 시간대 저장: 이룸이 휴대폰 값 우선, 이룸이 휴대폰이 없으면 보호자 휴대폰 값 (#1744)
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class FamilyTimeZoneService {

  private final ProfileAccessGuard profileAccessGuard;
  private final DeviceLinkRepository deviceLinkRepository;

  /// 시간대 확인 > 정할 수 있는 기기인지 > 바뀌었으면 저장 > 이 가족이 쓰는 시간대
  @Transactional
  public FamilyTimeZoneResponse report(Caller caller, String timeZone) {
    if (!FamilyTime.isSupportedZoneId(timeZone)) {
      throw new CustomException(ErrorCode.INVALID_INPUT_VALUE);
    }
    Profile profile = profileAccessGuard.profileFor(caller, ProfileAction.VIEW);
    // 보호자와 이룸이의 "오늘"이 갈리지 않게 값은 가족에 하나
    boolean isDecidedByElumiPhone = !caller.isElumi()
      && !deviceLinkRepository.findLinkedProfileIdsAmong(List.of(profile.getId())).isEmpty();
    if (!isDecidedByElumiPhone && !timeZone.equals(profile.getTimeZone())) {
      log.info("[family time zone] changed : profileId={}, {} -> {}", profile.getId(), profile.getTimeZone(), timeZone);
      profile.setTimeZone(timeZone);
    }
    return new FamilyTimeZoneResponse(profile.getTimeZone());
  }
}
