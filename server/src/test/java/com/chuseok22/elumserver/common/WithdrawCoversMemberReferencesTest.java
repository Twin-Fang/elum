package com.chuseok22.elumserver.common;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Stream;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/**
 * 회원을 참조하는 표가 탈퇴와 완전 삭제에서 빠짐없이 다뤄지는지 확인한다.
 *
 * <p>탈퇴는 두 단계다 (이슈 #372).
 * <ul>
 *   <li><b>탈퇴</b>({@code MemberService#withdraw}) — 계정을 WITHDRAWN 으로 남기고, 재가입을 알아볼
 *       최소한만 보관한다. 그 밖의 표는 전부 즉시 지운다.</li>
 *   <li><b>완전 삭제</b>({@code WithdrawnMemberService#purge}) — 보관 기간이 지나거나 관리자가 요청을
 *       받으면 남긴 것까지 지운다.</li>
 * </ul>
 *
 * <p>표를 새로 만들면서 이 둘을 고치지 않으면 두 가지가 터진다. 탈퇴에서 빠지면 지운다고 약속한
 * 정보가 조용히 남는다. 완전 삭제에서 빠지면 계정 행이 외래키에 걸려 <b>삭제가 통째로 실패한다</b>
 * — 실제로 구독 표를 더하면서 탈퇴를 안 고쳐 탈퇴가 500 으로 죽은 채 배포됐다.
 *
 * <p>그래서 회원을 참조하는 표를 소스에서 모두 찾아, 탈퇴에서 지우는지 남기는지를 반드시 정하게 한다.
 * 남기는 표는 아래 목록에 이유와 함께 적는다. 목록에 없는 표는 탈퇴할 때 지워야 한다.
 *
 * <p>소스를 글로 훑는다. 스프링도 DB도 띄우지 않는다.
 */
class WithdrawCoversMemberReferencesTest {

  private static final Path SOURCE_ROOT = Path.of("src/main/java");
  private static final Path MEMBER_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/member/application/service/MemberService.java");
  private static final Path WITHDRAWN_MEMBER_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/member/application/service/WithdrawnMemberService.java");
  /// 탈퇴와 완전 삭제는 이룸이 정리를 "나가기"(GuardianshipService.leaveAll)에 맡긴다 (다중 보호자 4-3, #360).
  /// 관계·일과·이룸이·이룸이 휴대폰은 거기서 지워지므로 두 곳을 함께 본다.
  private static final Path GUARDIANSHIP_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/member/application/service/GuardianshipService.java");
  /// 탈퇴는 의견 삭제를 의견 서비스에 맡긴다. 저장소 삭제 호출은 거기 있다.
  private static final Path FEEDBACK_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/feedback/application/service/FeedbackService.java");
  /// 탈퇴는 알림 기록·푸시 기기·알림 설정·공지 확인 삭제를 알림 정리 서비스에 맡긴다. 저장소 삭제 호출은 거기 있다 (#827).
  private static final Path NOTIFICATION_CLEANUP_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/notification/application/service/NotificationCleanupService.java");
  /// 탈퇴와 완전 삭제는 이야기 글·댓글·반응·신고·차단 삭제를 이야기 정리 서비스에 맡긴다. 저장소 삭제 호출은 거기 있다.
  private static final Path TALK_CLEANUP_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/talk/application/service/TalkCleanupService.java");
  /// 나가기(GuardianshipService.leaveLocked)가 보호자의 AI 메모리 삭제를 메모리 서비스에 맡긴다. 저장소 삭제 호출은 거기 있다.
  private static final Path ROUTINE_MEMORY_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/routine/application/service/RoutineMemoryService.java");
  /// 완전 삭제는 크레딧 구매 기록의 회원 식별자 떼기를 구매 정리 서비스에 맡긴다 (아래 위임 표).
  private static final Path CREDIT_PURCHASE_CLEANUP_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/credit/application/service/purchase/CreditPurchaseCleanupService.java");
  /// 완전 삭제는 크레딧 계정의 회원 식별자 떼기를 크레딧 계정 서비스에 맡긴다 (아래 위임 표, #1136).
  private static final Path CREDIT_ACCOUNT_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/credit/application/service/CreditAccountService.java");
  private static final Path ROUTINE_GROUP_SERVICE = SOURCE_ROOT.resolve(
    "com/chuseok22/elumserver/routine/application/service/RoutineGroupService.java");

  /// 탈퇴해도 보관 기간 동안 남기는 표와 그 이유. 여기에 없는 표는 탈퇴할 때 지운다 (최소 보관).
  private static final Map<String, String> RETAINED_ON_WITHDRAW = Map.of(
    "AuthIdentity", "같은 소셜 계정이 다시 오면 이 행으로 이전 계정을 찾는다 — 이메일은 비운다",
    "AiCallLog", "하루·주간 한도를 잇는다 — 식별자를 떼면 재가입한 계정의 사용량이 0 이 된다",
    "AiCreditAccount", "원장은 운영 지표로 남긴다 — purge 에서 member 참조와 신원 해시를 뗀다 (#407)",
    "AiCreditPurchase", "구매 기록은 크레딧 계정에 묶여 남는다 — 재가입 때 구매분이 이어지고 같은 거래의 두 번 적립을 막는다. purge 에서 member 참조를 뗀다",
    "RoutineGroup", "묶음은 함께 돌보는 이룸이 것이라 남긴다 (V44, 외래키 없음) — purge 에서 만든 사람을 뗀다"
  );

  /**
   * 완전 삭제가 다른 도메인의 저장소를 직접 부르지 않고 그 도메인 서비스에 맡기는 표 (#1136).
   *
   * <p>서비스는 저장소 필드 이름을 마음대로 짓는다 ({@code accountRepository} 처럼). 그래서 서비스 소스를 통째로
   * 붙여 "{@code aiCreditAccountRepository.}" 를 글자로 찾으면 위임하자마자 실패한다. 대신 표에 적힌 위임만
   * 인정하고, <b>그 서비스 메서드가 실제로 그 표의 저장소를 부르는지</b>까지 본다. 이름만 맞는 빈 위임이나
   * 다른 저장소를 부르는 위임으로는 검사를 통과하지 못한다.
   *
   * @param callInPurge     완전 삭제 본문에 있어야 하는 호출
   * @param service         위임받는 서비스 파일
   * @param method          그 서비스에서 저장소를 부르는 메서드 시그니처
   * @param repositoryField 그 서비스가 이 표의 저장소를 담는 필드 이름
   */
  private record PurgeDelegation(String callInPurge, Path service, String method, String repositoryField) {
  }

  /// 표 이름 → 위임. 여기에 없는 표는 완전 삭제 본문(또는 위에서 함께 보는 정리 서비스)이 저장소를 직접 불러야 한다.
  private static final Map<String, PurgeDelegation> PURGE_DELEGATIONS = Map.of(
    // 원장은 운영 지표로 남기고 회원과 신원 해시만 뗀다 (#407). 같은 일을 하는 서비스 메서드가 이미 있다
    "AiCreditAccount", new PurgeDelegation(
      "creditAccountService.detachMember(", CREDIT_ACCOUNT_SERVICE, "public void detachMember(", "accountRepository"),
    // 구매 기록은 계정에 묶여 남고 회원 식별자만 뗀다
    "AiCreditPurchase", new PurgeDelegation(
      "creditPurchaseCleanupService.detachMemberOf(", CREDIT_PURCHASE_CLEANUP_SERVICE, "public void detachMemberOf(",
      "aiCreditPurchaseRepository")
  );

  @Test
  @DisplayName("탈퇴는 남기기로 정한 표 말고는 회원을 참조하는 표를 모두 지운다")
  void withdrawDeletesEveryReferenceExceptRetained() throws IOException {
    String withdraw = withdrawWithLeaving();
    List<String> uncovered = new ArrayList<>();

    for (String entity : entitiesReferencingMember()) {
      if (RETAINED_ON_WITHDRAW.containsKey(entity)) {
        continue;
      }
      String deleteCall = repositoryOf(entity) + ".delete";
      if (!withdraw.contains(deleteCall)) {
        uncovered.add("%s (%s 호출이 없다)".formatted(entity, deleteCall));
      }
    }

    assertThat(uncovered)
      .as("탈퇴에서 지우지도 않고 남긴다고 정하지도 않은 표다. 지우거나, 남길 이유를 "
        + "RETAINED_ON_WITHDRAW 에 적는다")
      .isEmpty();
  }

  @Test
  @DisplayName("탈퇴는 남기기로 정한 표를 지우거나 회원 식별자를 떼지 않는다")
  void withdrawKeepsRetainedTables() throws IOException {
    String withdraw = withdrawWithLeaving();
    List<String> violations = new ArrayList<>();

    for (String entity : RETAINED_ON_WITHDRAW.keySet()) {
      String repository = repositoryOf(entity);
      List<String> forbiddenCalls = new ArrayList<>(List.of(repository + ".delete", repository + ".detach"));
      // 완전 삭제에 맡긴 위임을 탈퇴가 부르면 저장소를 직접 부른 것과 같다
      PurgeDelegation delegation = PURGE_DELEGATIONS.get(entity);
      if (delegation != null) {
        forbiddenCalls.add(delegation.callInPurge());
      }
      for (String forbidden : forbiddenCalls) {
        if (withdraw.contains(forbidden)) {
          violations.add("%s — %s".formatted(forbidden, RETAINED_ON_WITHDRAW.get(entity)));
        }
      }
    }
    // 계정 행이 사라지면 재가입을 알아볼 기준이 없다.
    if (withdraw.contains("memberRepository.delete")) {
      violations.add("memberRepository.delete — 계정 행은 WITHDRAWN 으로 남긴다");
    }

    assertThat(violations)
      .as("탈퇴 즉시 지우면 같은 소셜 계정으로 재가입해 무료 사용량을 0 부터 다시 받는다")
      .isEmpty();
  }

  @Test
  @DisplayName("남기기로 정한 표는 실제로 회원을 참조하는 표여야 한다")
  void retainedTablesStillReferenceMember() throws IOException {
    // 표 이름이 바뀌었는데 목록만 남아 있으면, 그 표는 검사 없이 탈퇴에서 빠진다.
    assertThat(entitiesReferencingMember()).containsAll(RETAINED_ON_WITHDRAW.keySet());
  }

  @Test
  @DisplayName("완전 삭제는 회원을 참조하는 표를 모두 정리한 뒤 계정 행을 지운다")
  void purgeCleansEveryMemberReference() throws IOException {
    String purgeBody = methodBody(WITHDRAWN_MEMBER_SERVICE, "public void purge(");
    assertThat(purgeBody).as("완전 삭제도 나가기 규칙으로 이룸이를 정리한다").contains("guardianshipService.leaveAll(");
    assertThat(purgeBody).as("완전 삭제도 알림 데이터를 지운다").contains("notificationCleanupService.deleteAllOf(");
    assertThat(purgeBody).as("완전 삭제는 묶음의 만든 사람을 뗀다").contains("routineGroupService.detachCreatorOf(");
    assertThat(purgeBody).as("완전 삭제도 이야기 데이터를 지운다").contains("talkCleanupService.deleteAllOf(");
    String purge = purgeBody + guardianshipSource() + serviceSource(FEEDBACK_SERVICE) + serviceSource(NOTIFICATION_CLEANUP_SERVICE)
      + serviceSource(ROUTINE_GROUP_SERVICE) + serviceSource(TALK_CLEANUP_SERVICE) + serviceSource(ROUTINE_MEMORY_SERVICE);
    List<String> uncovered = new ArrayList<>();

    for (String entity : entitiesReferencingMember()) {
      // 지우든(delete…) 식별자를 떼든(detach…) 이 표의 저장소를 불러야 한다.
      String repositoryCall = repositoryOf(entity) + ".";
      if (purge.contains(repositoryCall)) {
        continue;
      }
      // 저장소를 직접 부르지 않았으면 위임 표에 적힌, 실제로 그 저장소를 부르는 서비스에 맡겨야 한다.
      PurgeDelegation delegation = PURGE_DELEGATIONS.get(entity);
      if (delegation == null) {
        uncovered.add("%s (%s 호출이 없고 위임 표에도 없다)".formatted(entity, repositoryCall));
        continue;
      }
      String problem = delegationProblem(entity, delegation, purgeBody);
      if (problem != null) {
        uncovered.add(problem);
      }
    }

    assertThat(uncovered)
      .as("외래키가 걸린 표가 남으면 계정 삭제가 실패하고, 외래키 없는 표가 남으면 "
        + "보관 기간이 지난 뒤에도 누구 것인지가 남는다")
      .isEmpty();
    assertThat(purge).contains("memberRepository.delete");
  }

  @Test
  @DisplayName("위임 표의 서비스 메서드는 완전 삭제가 부르고, 실제로 그 표의 저장소를 부른다")
  void purgeDelegationsReachTheirRepository() throws IOException {
    String purgeBody = methodBody(WITHDRAWN_MEMBER_SERVICE, "public void purge(");
    List<String> problems = new ArrayList<>();
    PURGE_DELEGATIONS.forEach((entity, delegation) -> {
      try {
        String problem = delegationProblem(entity, delegation, purgeBody);
        if (problem != null) {
          problems.add(problem);
        }
      } catch (IOException e) {
        throw new IllegalStateException(e);
      }
    });
    assertThat(problems)
      .as("위임이 끊기면 그 표는 완전 삭제에서 조용히 빠진다")
      .isEmpty();
    // 표 이름이 바뀌었는데 위임 표만 남아 있으면 그 줄은 아무것도 지키지 않는다
    assertThat(entitiesReferencingMember()).containsAll(PURGE_DELEGATIONS.keySet());
  }

  /// 위임이 성립하지 않는 이유. 성립하면 null.
  /// 완전 삭제가 위임 메서드를 부르고, 그 서비스가 이 표의 저장소를 필드로 갖고, 그 메서드가 그 필드를 불러야 성립한다.
  private static String delegationProblem(String entity, PurgeDelegation delegation, String purgeBody)
    throws IOException {
    if (!purgeBody.contains(delegation.callInPurge())) {
      return "%s (완전 삭제에 %s 호출이 없다)".formatted(entity, delegation.callInPurge());
    }
    String serviceSource = serviceSource(delegation.service());
    String field = "%sRepository %s;".formatted(entity, delegation.repositoryField());
    if (!serviceSource.contains(field)) {
      return "%s (%s 에 %s 필드가 없다)".formatted(entity, delegation.service().getFileName(), field);
    }
    String method = methodBody(delegation.service(), delegation.method());
    if (!method.contains(delegation.repositoryField() + ".")) {
      return "%s (%s 의 %s 가 %s 를 부르지 않는다)".formatted(
        entity, delegation.service().getFileName(), delegation.method(), delegation.repositoryField());
    }
    return null;
  }

  /// member_id 로 회원을 참조하는 엔티티 이름들. 외래키(JoinColumn)와 식별자 컬럼(Column) 둘 다 본다.
  private List<String> entitiesReferencingMember() throws IOException {
    List<String> entities = new ArrayList<>();
    try (Stream<Path> files = Files.walk(SOURCE_ROOT)) {
      for (Path file : files.filter(p -> p.toString().endsWith(".java")).toList()) {
        String source = Files.readString(file);
        boolean isEntity = source.contains("@Entity");
        // routine.created_by 도 member 를 외래키로 잡는다 (V25). 남기면 완전 삭제의 계정 삭제가 막힌다.
        boolean referencesMember = source.contains("@JoinColumn(name = \"member_id\"")
          || source.contains("@Column(name = \"member_id\"")
          || source.contains("@Column(name = \"created_by\"");
        if (isEntity && referencesMember) {
          entities.add(file.getFileName().toString().replace(".java", ""));
        }
      }
    }
    assertThat(entities)
      .as("검사가 헛돌지 않도록 — 회원을 참조하는 엔티티가 하나도 안 잡히면 규칙이 깨진 것이다")
      .isNotEmpty();
    return entities;
  }

  /// 탈퇴 본문 + 탈퇴가 부르는 나가기. 탈퇴가 나가기를 부르지 않으면 나가기 쪽 지우기는 세지 않는다.
  private static String withdrawWithLeaving() throws IOException {
    String withdraw = methodBody(MEMBER_SERVICE, "public void withdraw(");
    assertThat(withdraw).as("탈퇴는 나가기 규칙으로 이룸이를 정리한다").contains("guardianshipService.leaveAll(");
    assertThat(withdraw).as("탈퇴는 의견을 지운다").contains("feedbackService.deleteAllOf(");
    assertThat(withdraw).as("탈퇴는 알림 데이터를 지운다").contains("notificationCleanupService.deleteAllOf(");
    assertThat(withdraw).as("탈퇴는 이야기 데이터를 지운다").contains("talkCleanupService.deleteAllOf(");
    assertThat(guardianshipSource()).as("나가기는 보호자의 AI 메모리를 지운다").contains("routineMemoryService.forgetMember(");
    return withdraw + guardianshipSource() + serviceSource(FEEDBACK_SERVICE) + serviceSource(NOTIFICATION_CLEANUP_SERVICE)
      + serviceSource(TALK_CLEANUP_SERVICE) + serviceSource(ROUTINE_MEMORY_SERVICE);
  }

  /// 나가기 서비스 전체(주석 뺀). 나가기·마지막 보호자 정리가 private 도우미에 나뉘어 있어 파일로 본다.
  private static String guardianshipSource() throws IOException {
    return Files.readString(GUARDIANSHIP_SERVICE).replaceAll("//[^\n]*", "");
  }

  /// 위임받은 서비스 전체(주석 뺀)
  private static String serviceSource(Path file) throws IOException {
    return Files.readString(file).replaceAll("//[^\n]*", "");
  }

  /// Profile → profileRepository, AiCallLog → aiCallLogRepository
  private static String repositoryOf(String entity) {
    return Character.toLowerCase(entity.charAt(0)) + entity.substring(1) + "Repository";
  }

  /// 메서드 본문. 줄 주석은 뺀다 — 주석에 적힌 호출 이름이 검사를 속이지 않게 한다.
  private static String methodBody(Path file, String signature) throws IOException {
    String source = Files.readString(file);
    int start = source.indexOf(signature);
    assertThat(start).as("%s 에서 %s 를 찾지 못했다 — 이름이 바뀌었다면 검사도 고쳐야 한다",
      file.getFileName(), signature).isGreaterThan(0);
    int end = source.indexOf("\n  }", start);
    String body = source.substring(start, end > 0 ? end : source.length());
    return body.replaceAll("//[^\n]*", "");
  }
}
