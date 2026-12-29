package com.chuseok22.elumserver.routine.application.service;

import com.chuseok22.elumserver.member.core.FamilyTime;
import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.member.application.service.Caller;
import com.chuseok22.elumserver.member.application.service.ProfileAccessGuard.RoutineAction;
import com.chuseok22.elumserver.member.application.service.ProfileAccessGuard;
import com.chuseok22.elumserver.routine.infrastructure.entity.Routine;
import com.chuseok22.elumserver.routine.infrastructure.entity.RoutineStatus;
import com.chuseok22.elumserver.routine.infrastructure.entity.RoutineStep;
import com.chuseok22.elumserver.routine.infrastructure.repository.RoutineRepository;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import lombok.extern.slf4j.Slf4j;

/// 일과 서비스들이 함께 쓰는 규칙. 상태가 없어 정적 메서드로 둔다.
@Slf4j
final class RoutineRules {

  private RoutineRules() {
  }

  /// 보상 텍스트 최대 길이. 아동 화면에 한 줄로 들어가야 하고,
  /// 길어질수록 글을 읽는 사용자에게도 부담이 된다.
  private static final int REWARD_TEXT_MAX_LENGTH = 100;

  /// 보상 텍스트 정리. 공백만 남으면 없는 것으로 본다.
  /// 길이는 화면에서 막지만 서버도 잘라둔다 — 클라이언트만 믿지 않는다.
  static String trimReward(String text) {
    if (text == null) {
      return null;
    }
    String trimmed = text.trim();
    if (trimmed.isEmpty()) {
      return null;
    }
    return trimmed.length() > REWARD_TEXT_MAX_LENGTH
      ? trimmed.substring(0, REWARD_TEXT_MAX_LENGTH)
      : trimmed;
  }

  /// 보호자가 직접 고치는 일과 제목 최대 길이 (#804). 홈 카드 한 줄에 들어가는 길이다.
  static final int ROUTINE_TITLE_MAX_LENGTH = 30;

  /**
   * 카드 복사: 제목·언어·보상·단계(글·그림·픽토그램·예시 이미지·보호자 목소리) > 저장 전 새 일과 (오늘 09:00, CONFIRMED)
   * 만든 사람은 복사한 보호자, 내보낼 권한과 이야기 표시는 원본에서 이어 받음
   * 복제·보내기·복사하기가 함께 쓴다. AI 를 부르지 않고 원문은 복사하지 않음 (서비스 원칙 5)
   */
  static Routine copyCardsOf(Routine origin, String createdBy) {
    Routine copy = new Routine();
    copy.setProfile(origin.getProfile());
    // 복제본은 복제한 사람의 일과다. 원본을 누가 만들었든 원본은 그대로 남는다.
    copy.setCreatedBy(createdBy);
    // 복사로 바뀌지 않는 값 2개: 내보낼 권한(원래 만든 사람), 이야기에서 가져온 표시(재공유 금지) (#1810)
    copy.setShareOwnerMemberId(origin.shareOwnerOrCreator());
    copy.setTalkPostId(origin.getTalkPostId());
    copy.setRawInputText(origin.getTitle());
    copy.setSanitizedInputText(origin.getTitle());
    copy.setTitle(origin.getTitle());
    // 카드 글이 원본 그대로이므로 언어도 원본을 따른다 (복제한 사람의 화면 언어가 아니다)
    copy.setLanguage(origin.getLanguage());
    copy.setScheduledAt(FamilyTime.today(origin.getProfile().getTimeZone()).atTime(9, 0));
    // 이미 검토를 거친 카드라 다시 승인받지 않는다. 바로 오늘 할 일이 된다.
    copy.setStatus(RoutineStatus.CONFIRMED);
    copy.setRewardText(origin.getRewardText());
    copy.setRewardPresetKey(origin.getRewardPresetKey());

    List<RoutineStep> copiedSteps = new ArrayList<>();
    for (RoutineStep step : origin.getSteps()) {
      RoutineStep copied = new RoutineStep();
      copied.setRoutine(copy);
      copied.setStepOrder(step.getStepOrder());
      copied.setTitle(step.getTitle());
      copied.setDescription(step.getDescription());
      // 이미지는 새로 만들지 않고 그대로 쓴다 — 재생성은 비용이고 같은 행동이면 같은 그림이면 된다.
      copied.setImagePath(step.getImagePath());
      // 픽토그램·예시 이미지도 그대로 — 같은 행동이면 같은 그림이고, 복제에서 AI 를 다시 부르지 않는다.
      copied.setPictogramId(step.getPictogramId());
      copied.setExampleImageId(step.getExampleImageId());
      // 보호자 목소리도 같은 열쇠 공유 (일과관리 원본 > 오늘 일과 보내기에서도 녹음이 들려야 함)
      copied.setGuardianVoicePath(step.getGuardianVoicePath());
      copied.setCompleted(false);
      copiedSteps.add(copied);
    }
    copy.setSteps(copiedSteps);
    return copy;
  }

  /// 복사본 저장 > 커밋 뒤 단계 음성 예약. 음성 열쇠는 단계 폴더에 묶여 복사하지 않고 새로 만듦 (#675)
  static Routine saveWithSpeech(RoutineRepository routineRepository, RoutineStepSpeechQueue routineStepSpeechQueue,
    Routine copy) {
    Routine savedCopy = routineRepository.save(copy);
    routineStepSpeechQueue.enqueueAfterCommit(savedCopy.getSteps().stream().map(RoutineStep::getId).toList());
    return savedCopy;
  }

  /// 일과 행 삭제 > 커밋 뒤 단계 음성 삭제 > 커밋 뒤 아무 카드도 안 가리키는 보호자 녹음 삭제. 일과 삭제·일과관리 지우기가 함께 쓴다 (#804)
  /// 그림은 다른 일과와 공유될 수 있어 지우지 않음
  static void deleteWithSpeech(RoutineRepository routineRepository, RoutineStepSpeechQueue routineStepSpeechQueue,
    GuardianVoiceFiles guardianVoiceFiles, Routine routine) {
    List<String> stepIds = routine.getSteps().stream().map(RoutineStep::getId).toList();
    List<String> voiceKeys = GuardianVoiceFiles.voiceKeysOf(routine);
    routineRepository.delete(routine);
    routineStepSpeechQueue.deleteStepsAfterCommit(stepIds);
    guardianVoiceFiles.deleteUnreferencedAfterCommit(voiceKeys);
  }

  /**
   * 보호자가 예시 일과의 글·그림을 고침 > 예시 표시 지움 (#983). 이후 일반 일과처럼 이야기에 올릴 수 있음
   * 고침 4개: 일과 제목, 카드 제목·설명, 카드 사진, 카드 추가. 카드 삭제·순서·보상은 예시 글 그대로라 제외
   */
  static void clearExampleMark(Routine routine) {
    if (!Boolean.TRUE.equals(routine.getIsExample())) {
      return;
    }
    routine.setIsExample(false);
    log.info("[routine example] edited : example mark cleared, routineId={}", routine.getId());
  }

  /// 보낼 수 있는 일과관리 원본인가 2개: 보내기로 만든 일과가 아님, 보낸 상태(임시저장은 승인 전)
  static boolean isSendableOriginal(Routine routine) {
    return routine.getSourceRoutineId() == null && routine.getStatus() != RoutineStatus.PENDING_REVIEW;
  }

  /// 그날 이미 보냈는가: 원본 자체가 그날 홈 일과이거나(복사본 제외), 이 원본으로 보낸 일과가 그날 있음
  static boolean isSentOn(RoutineRepository routineRepository, Routine original, LocalDate date) {
    LocalDateTime startOfDay = date.atStartOfDay();
    LocalDateTime endOfDay = date.atTime(LocalTime.MAX);
    return isOriginalOnHomeOn(original, date)
      || routineRepository.existsBySourceRoutineIdAndScheduledAtBetween(original.getId(), startOfDay, endOfDay);
  }

  /// 원본 자체가 그날 홈에 뜨는 일과인가 (일과관리 복사본은 홈에 안 뜸)
  static boolean isOriginalOnHomeOn(Routine original, LocalDate date) {
    return !original.isLibraryOnly()
      && original.getScheduledAt() != null
      && original.getScheduledAt().toLocalDate().equals(date);
  }

  static int countCompleted(List<RoutineStep> steps) {
    return (int) steps.stream().filter(step -> Boolean.TRUE.equals(step.getCompleted())).count();
  }

  /**
   * 일과 하나를 꺼내며 이 요청자가 이 동작을 해도 되는지 묻는다 (다중 보호자 명세 4-2).
   *
   * <p>판단은 {@link ProfileAccessGuard} 한 곳에서 한다. 보호자가 여럿이면 주인이 하나가 아니고 이룸이 휴대폰은
   * 연결로 이룸이가 정해지므로 "프로필의 주인 = 요청자"를 직접 비교하지 않는다.
   * 어떤 상태 검사보다 먼저 부른다 — 거절될 요청이 무엇도 바꾸지 않게.
   */
  static Routine routineFor(RoutineRepository routineRepository, ProfileAccessGuard profileAccessGuard,
    Caller caller, String routineId, RoutineAction action) {
    Routine routine = routineRepository.findById(routineId)
      .orElseThrow(() -> new CustomException(ErrorCode.ROUTINE_NOT_FOUND));
    profileAccessGuard.checkRoutine(caller, routine.getProfile().getId(), routine.getCreatedBy(), action);
    // 이룸이 토큰에는 승인 전 일과가 없는 것과 같다 — 존재 여부도 알리지 않는다.
    if (caller.isElumi() && routine.getStatus() == RoutineStatus.PENDING_REVIEW) {
      throw new CustomException(ErrorCode.ROUTINE_NOT_FOUND);
    }
    return routine;
  }
}
