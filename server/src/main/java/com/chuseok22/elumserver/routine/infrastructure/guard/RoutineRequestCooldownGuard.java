package com.chuseok22.elumserver.routine.infrastructure.guard;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.infrastructure.store.SharedStateStore;
import com.chuseok22.elumserver.systemconfig.application.service.UsageLimitSettings;
import java.time.Duration;
import java.util.List;
import java.util.function.Supplier;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

/**
 * 일과 생성·재생성은 단계 수만큼 이미지 호출이 발생해 비용이 크므로, 회원당 최소 요청
 * 간격을 두어 짧은 시간에 반복 호출되는 것을 막는다.
 *
 * <p>기억하는 일은 {@link SharedStateStore}에 맡긴다. 서버가 여러 대가 되면 각자
 * 자기 메모리만 봐서 <b>쿨다운이 서버 수만큼 뚫린다</b> — 일과 하나가 최대 550원이므로
 * 그대로 두면 돈이 샌다. 저장 자리를 밖으로 빼두면 그때 구현체만 바꾸면 된다.
 */
@Component
public class RoutineRequestCooldownGuard {

  private static final String KEY_PREFIX = "routine-cooldown:";
  // 추가 질문: 차감이 없는 AI 호출이라 회원당 하루 횟수 상한 (#1691)
  private static final String QUESTION_KEY_PREFIX = "routine-question:";
  private static final Duration QUESTION_WINDOW = Duration.ofDays(1);
  // 그림 기호 고르기: 카드 추가·분할의 차감 없는 AI 호출 (#1693)
  private static final String PICTOGRAM_KEY_PREFIX = "routine-pictogram:";
  static final int MAX_PICTOGRAMS_PER_DAY = 200;

  private final SharedStateStore sharedStateStore;
  private final UsageLimitSettings usageLimitSettings;
  // 간격: 요청마다 설정(ROUTINE_REQUEST_COOLDOWN_SECONDS)에서 읽음
  private final Supplier<Duration> cooldownSupplier;

  // 생성자가 둘이면 스프링이 어느 것으로 만들지 알 수 없다. 둘 다 인자를 받으므로
  // 명시하지 않으면 서버가 아예 뜨지 않는다.
  @Autowired
  public RoutineRequestCooldownGuard(SharedStateStore sharedStateStore, UsageLimitSettings usageLimitSettings) {
    this.sharedStateStore = sharedStateStore;
    this.usageLimitSettings = usageLimitSettings;
    this.cooldownSupplier = usageLimitSettings::routineRequestCooldown;
  }

  // 테스트에서 30초를 그대로 기다리지 않고 만료 이후 재요청 케이스를 검증할 수 있도록
  // cooldown을 주입받는 생성자를 패키지 내부에 별도로 둔다.
  RoutineRequestCooldownGuard(SharedStateStore sharedStateStore, Duration cooldown) {
    this.sharedStateStore = sharedStateStore;
    this.usageLimitSettings = UsageLimitSettings.fromDefaults();
    this.cooldownSupplier = () -> cooldown;
  }

  /// 쿨다운 안에 다시 오면 거부한다. 같은 회원이 동시에 두 요청을 보내도 하나만 통과한다.
  public void guard(String memberId) {
    boolean allowed = sharedStateStore.firstSeen(
      KEY_PREFIX + memberId, cooldownSupplier.get(), System.currentTimeMillis());
    if (!allowed) {
      throw new CustomException(ErrorCode.ROUTINE_REQUEST_TOO_FREQUENT);
    }
  }

  /// 추가 질문 1회 기록. 하루 상한 안이면 true (넘으면 질문 없이 다음 단계로)
  public boolean tryRecordQuestion(String memberId) {
    return sharedStateStore.tryRecordInWindow(
      QUESTION_KEY_PREFIX + memberId, QUESTION_WINDOW, usageLimitSettings.routineQuestionDailyLimit(),
      System.currentTimeMillis());
  }

  /// 일과 생성 답변의 개수·항목 길이가 설정 상한을 넘으면 거절 (AI 에 그대로 실려 가는 입력)
  public void guardAnswers(List<String> answers) {
    if (answers == null) {
      return;
    }
    int maxLength = usageLimitSettings.routineAnswerMaxLength();
    if (answers.size() > usageLimitSettings.routineAnswerMaxCount()
      || answers.stream().anyMatch(answer -> answer != null && answer.length() > maxLength)) {
      throw new CustomException(ErrorCode.ROUTINE_ANSWERS_LIMIT_EXCEEDED);
    }
  }

  /// 그림 기호 AI 1회 기록. 하루 상한 안이면 true (넘으면 기본 그림)
  public boolean tryRecordPictogram(String memberId) {
    return sharedStateStore.tryRecordInWindow(
      PICTOGRAM_KEY_PREFIX + memberId, QUESTION_WINDOW, MAX_PICTOGRAMS_PER_DAY, System.currentTimeMillis());
  }
}
