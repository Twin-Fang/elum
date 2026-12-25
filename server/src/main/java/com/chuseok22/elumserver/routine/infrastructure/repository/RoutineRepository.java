package com.chuseok22.elumserver.routine.infrastructure.repository;

import com.chuseok22.elumserver.routine.infrastructure.entity.Routine;
import com.chuseok22.elumserver.routine.infrastructure.entity.RoutineStatus;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface RoutineRepository extends JpaRepository<Routine, String> {

  List<Routine> findAllByProfileId(String profileId);

  /// 주어진 이룸이들에 속한 일과만 (id 목록 중 남의 이룸이 일과는 걸러진다)
  List<Routine> findAllByIdInAndProfileIdIn(Collection<String> ids, Collection<String> profileIds);

  /** 이 이룸이에 일과가 하나라도 있는가. 합류한 사람의 빈 이룸이를 가릴 때 쓴다 (다중 보호자 4-4). */
  boolean existsByProfileId(String profileId);

  /**
   * 관리자 목록 검색: 상태 필터, 제목·이룸이 호칭 검색, 이룸이를 함께 조회(일과마다 따로 묻지 않음)
   * 검색어는 호출부가 {@code AdminListQuery.likePattern()} 으로 이스케이프해 넘김 (ESCAPE '\\')
   *
   * <p><b>원문({@code rawInputText})은 찾지 않는다.</b> 보호자가 적은 말 그대로라
   * 관리자가 그것으로 검색할 수 있으면 원문을 들여다보는 통로가 된다 (서비스 원칙 5번).
   *
   * <p>보호자 필터는 만든 보호자(createdBy)의 회원 ID 정확히 일치, 또는 아이디·닉네임 일부로 찾는다.
   *
   * @param hasKeyword  false 면 pattern 을 보지 않음 (null 파라미터 타입 추론 문제를 피하려고 따로 받음)
   * @param statuses    보여줄 상태 (필터 없으면 전체)
   * @param scheduledFrom 예정일 기간 시작(포함). 필터가 없으면 아주 이른 날 (null 바인딩을 피하려고 늘 값을 넣음)
   * @param hasGuardian false 면 guardianId·guardianPattern 을 보지 않음
   */
  @Query(value = """
    select r from Routine r join fetch r.profile p
    where r.status in :statuses
      and r.scheduledAt >= :scheduledFrom and r.scheduledAt < :scheduledToExclusive
      and (:hasKeyword = false
        or lower(r.title) like lower(:pattern) escape '\\'
        or lower(p.nickname) like lower(:pattern) escape '\\')
      and (:hasGuardian = false
        or r.createdBy = :guardianId
        or exists (
          select 1 from Member m
          where m.id = r.createdBy
            and (lower(m.username) like lower(:guardianPattern) escape '\\'
              or lower(m.nickname) like lower(:guardianPattern) escape '\\')
        ))
    """, countQuery = """
    select count(r) from Routine r join r.profile p
    where r.status in :statuses
      and r.scheduledAt >= :scheduledFrom and r.scheduledAt < :scheduledToExclusive
      and (:hasKeyword = false
        or lower(r.title) like lower(:pattern) escape '\\'
        or lower(p.nickname) like lower(:pattern) escape '\\')
      and (:hasGuardian = false
        or r.createdBy = :guardianId
        or exists (
          select 1 from Member m
          where m.id = r.createdBy
            and (lower(m.username) like lower(:guardianPattern) escape '\\'
              or lower(m.nickname) like lower(:guardianPattern) escape '\\')
        ))
    """)
  Page<Routine> searchForAdmin(
    @Param("hasKeyword") boolean hasKeyword, @Param("pattern") String pattern,
    @Param("statuses") Collection<RoutineStatus> statuses,
    @Param("scheduledFrom") LocalDateTime scheduledFrom,
    @Param("scheduledToExclusive") LocalDateTime scheduledToExclusive,
    @Param("hasGuardian") boolean hasGuardian, @Param("guardianId") String guardianId,
    @Param("guardianPattern") String guardianPattern, Pageable pageable);

  // 회원 목록 화면용 회원별 루틴 개수 집계 — N+1을 피하기 위해 in + group by 한 번에.
  @org.springframework.data.jpa.repository.Query("""
    select r.createdBy as memberId, count(r) as routineCount
    from Routine r
    where r.createdBy in :memberIds
    group by r.createdBy
    """)
  List<MemberRoutineCount> countByMemberIds(
    @org.springframework.data.repository.query.Param("memberIds") List<String> memberIds
  );

  interface MemberRoutineCount {

    String getMemberId();

    long getRoutineCount();
  }

  /// 이 보호자가 만든 일과 수 (온보딩 예시 제외). 보유 개수 한도에 쓴다 (다중 보호자 E42).
  ///
  /// 이룸이 밑 일과를 세면 함께 돌보는 사람이 만든 일과까지 내 한도를 먹는다. 요금제는 만드는 사람 기준이다.
  /// 예시는 고르기만 한 일과라 세지 않는다 — 예시 때문에 첫 일과 만들기가 막히면 안 된다 (#803)
  long countByCreatedByAndIsExampleFalse(String createdBy);

  /// 이 이룸이에 온보딩 예시 일과가 이미 있는가 — 예시를 두 벌 만들지 않는 기준 (#803)
  boolean existsByProfileIdAndIsExampleTrue(String profileId);

  /**
   * 홈 목록용 조회. 보이는 순서 → 예정 시각 차례로 줄 세운다.
   *
   * <p>순서를 한 번도 바꾸지 않았으면 전부 같은 값이라 예정 시각 순이 된다 — 지금
   * 동작과 같다.
   *
   * <p>일과관리 복사본(libraryOnly)은 빠진다 — 홈에는 보낸 일과만 뜬다 (#804).
   */
  @Query("""
    select r from Routine r
    where r.profile.id = :profileId
      and r.status in :statuses
      and r.scheduledAt between :from and :to
      and r.libraryOnly = false
    order by r.displayOrder asc, r.scheduledAt asc
    """)
  List<Routine> findTodayOrdered(
    @Param("profileId") String profileId,
    @Param("statuses") List<RoutineStatus> statuses,
    @Param("from") LocalDateTime from,
    @Param("to") LocalDateTime to
  );

  /// 순서를 새로 매길 때 기준이 되는 값. 새 일과는 이 뒤에 붙는다.
  @Query("select coalesce(max(r.displayOrder), 0) from Routine r where r.profile.id = :profileId")
  int maxDisplayOrder(@Param("profileId") String profileId);

  long countByStatus(RoutineStatus status);

  /// 주간 리포트용: 기간 안 일과를 카드까지 한 번에 읽음 (카드를 일과마다 따로 읽지 않게)
  @Query("""
    select distinct r from Routine r left join fetch r.steps
    where r.profile.id = :profileId and r.status in :statuses
      and r.scheduledAt between :start and :end
    order by r.scheduledAt asc
    """)
  List<Routine> findAllWithStepsByProfileIdAndStatusInAndScheduledAtBetween(
    @Param("profileId") String profileId, @Param("statuses") List<RoutineStatus> statuses,
    @Param("start") LocalDateTime start, @Param("end") LocalDateTime end
  );

  /// 주간 리포트용: 그 시각 전에 끝낸 적 있는 일과 묶음 열쇠 (원본 ID, 없으면 자기 ID. 일과관리 복사본 제외)
  @Query("""
    select distinct coalesce(r.sourceRoutineId, r.id) from Routine r
    where r.profile.id = :profileId and r.status = :status and r.libraryOnly = false
      and r.scheduledAt < :before
    """)
  List<String> findCompletedRoutineKeysBefore(
    @Param("profileId") String profileId, @Param("status") RoutineStatus status, @Param("before") LocalDateTime before
  );

  // 보호자 홈 "지난 일과" — 오늘 이전에 예정됐던 것만 최신순.
  // 지우지 않고 접어두는 이유는 수행률 추이(P1)의 원본 데이터이기 때문이다.
  // 상태로도 거른다 — 임시저장(PENDING_REVIEW)은 이룸이에게 보낸 적이 없어 "지난" 일과가 아니다.
  List<Routine> findAllByProfileIdAndStatusInAndScheduledAtBeforeOrderByScheduledAtDesc(
    String profileId, List<RoutineStatus> statuses, LocalDateTime before
  );

  // 보호자 홈 "임시저장" — 카드는 만들었지만 아직 아이에게 보내지 않은 일과.
  List<Routine> findAllByProfileIdAndStatusOrderByCreatedAtDesc(
    String profileId, RoutineStatus status
  );

  // 보상 설정 화면의 "최근에 정한 보상" — 같은 보상을 다시 고르는 것이 대부분이라
  // 두 번째 일과부터는 탭 한 번으로 끝나게 한다.
  // 중복 제거·개수 제한은 서비스에서 처리한다 (JPQL distinct는 정렬 컬럼까지 묶여 의도대로 동작하지 않는다).
  List<Routine> findTop30ByProfileIdAndRewardTextIsNotNullOrderByCreatedAtDesc(String profileId);

  /// 한 이룸이에서 이 보호자가 만든 일과. 나가기가 지운다 (다중 보호자 4-3).
  List<Routine> findAllByProfileIdAndCreatedBy(String profileId, String createdBy);

  /// 이 보호자가 만든 일과 전부. 탈퇴 마지막에 관계 밖에 남은 것을 치운다.
  List<Routine> findAllByCreatedBy(String createdBy);

  /// 새 칸 순서의 기준 (#844). 순서를 정한 낱개 원본이 없으면 -1
  @Query("select coalesce(max(r.libraryOrder), -1) from Routine r where r.profile.id = :profileId")
  int maxLibraryOrder(@Param("profileId") String profileId);

  /// 일과관리 목록: 원본(보낸 일과 아님) · 지우지 않음 · 보낸 상태만, 최신순 (#804)
  @Query("""
    select r from Routine r
    where r.profile.id = :profileId
      and r.status in :statuses
      and r.sourceRoutineId is null
      and r.libraryHidden = false
    order by r.createdAt desc
    """)
  List<Routine> findLibraryOriginals(
    @Param("profileId") String profileId,
    @Param("statuses") List<RoutineStatus> statuses
  );

  /// 이 원본으로 보낸 일과가 기간 안에 있는가. 하루 한 번 보내기 확인 (#804)
  boolean existsBySourceRoutineIdAndScheduledAtBetween(String sourceRoutineId, LocalDateTime from, LocalDateTime to);

  /// 이 원본으로 보낸 그날 일과 중 가장 최근 것. 반복 일과 알림이 가리킬 오늘 일과 (#1080)
  Optional<Routine> findFirstBySourceRoutineIdAndScheduledAtBetweenOrderByCreatedAtDesc(String sourceRoutineId,
    LocalDateTime from, LocalDateTime to);

  /// 이 원본으로 보낸 일과가 하나라도 있는가. 있으면 원본을 지우지 않고 숨긴다 (#804)
  boolean existsBySourceRoutineId(String sourceRoutineId);

  /// 묶음 하나의 구성원, 묶음 안 차례대로 (#806)
  List<Routine> findAllByGroupIdOrderByGroupOrderAsc(String groupId);

  /// 여러 묶음의 구성원을 한 번에 (묶음 목록, 묶음마다 따로 묻지 않음) (#806)
  List<Routine> findAllByGroupIdInOrderByGroupOrderAsc(Collection<String> groupIds);
  // --- 주간 리포트 ---

  /// 마친 일과가 있는 주를 가르기 위한 예정 시각 (최신순, 일과관리 복사본 제외). 호출부가 limit 으로 줄임
  @Query("""
    select r.scheduledAt from Routine r
    where r.profile.id = :profileId and r.status = :status and r.libraryOnly = false
    order by r.scheduledAt desc
    """)
  List<LocalDateTime> findScheduledAtsByProfileIdAndStatus(
    @Param("profileId") String profileId, @Param("status") RoutineStatus status,
    org.springframework.data.domain.Pageable pageable);

  /// 마친 일과 중 가장 이른 예정 시각 (없으면 null)
  @Query("""
    select min(r.scheduledAt) from Routine r
    where r.profile.id = :profileId and r.status = :status and r.libraryOnly = false
    """)
  LocalDateTime findEarliestScheduledAtByProfileIdAndStatus(
    @Param("profileId") String profileId, @Param("status") RoutineStatus status);

  /// 기간 안에 해당 상태 일과가 있는 그 시간대 가족의 이룸이 id (일과관리 복사본 제외)
  @Query("""
    select distinct r.profile.id from Routine r
    where r.status = :status and r.scheduledAt between :from and :to and r.libraryOnly = false and r.profile.timeZone = :timeZone
    """)
  List<String> findProfileIdsWithStatusBetween(
    @Param("status") RoutineStatus status, @Param("from") LocalDateTime from, @Param("to") LocalDateTime to, @Param("timeZone") String timeZone);

  // --- AI 메모리 ---

  /// 수정 찾기를 놓친 일과: AI 처음 카드가 있고 아직 반영 안 한 확정·완료 일과 중 안정된(settledBefore 이전 수정)·최근(recentAfter 이후) 것
  @Query("""
    select r.id from Routine r
    where r.aiDraftCards is not null and r.memoryReflectedAt is null and r.status in :statuses
      and r.updatedAt < :settledBefore and r.updatedAt > :recentAfter
      and exists (select 1 from ProfileGuardian g
        where g.profile = r.profile and g.member.lastGuardianActivityAt >= :activeAfter)
    order by r.updatedAt asc
    """)
  List<String> findIdsMissedByMemoryExtraction(
    @Param("statuses") Collection<RoutineStatus> statuses, @Param("settledBefore") LocalDateTime settledBefore,
    @Param("recentAfter") LocalDateTime recentAfter,
    @Param("activeAfter") LocalDateTime activeAfter, Pageable pageable);

  /// 수정 찾기 선점: 아직 반영 표시가 없을 때만 표시 (한 일과를 한 번만 처리). 바뀐 행 수 1 이면 선점 성공
  @Modifying
  @Query("update Routine r set r.memoryReflectedAt = :now where r.id = :routineId and r.memoryReflectedAt is null")
  int claimMemoryExtraction(@Param("routineId") String routineId, @Param("now") LocalDateTime now);

  /// 예시 후보: 그 보호자가 만든 AI 처음 카드가 있는 확정·완료 일과 최근 10개
  List<Routine> findTop10ByProfileIdAndCreatedByAndAiDraftCardsIsNotNullAndStatusInOrderByCreatedAtDesc(
    String profileId, String createdBy, Collection<RoutineStatus> statuses);

  /// 메모리 모두 지우기: 이 보호자가 만든 이 이룸이 일과의 AI 처음 카드 사본을 비움 (다시 쓰이지 않게). 바뀐 행 수
  @Modifying
  @Query("""
    update Routine r set r.aiDraftCards = null, r.memoryReflectedAt = :now
    where r.profile.id = :profileId and r.createdBy = :memberId and r.aiDraftCards is not null
    """)
  int clearAiDraftCardsOfOwner(
    @Param("profileId") String profileId, @Param("memberId") String memberId, @Param("now") LocalDateTime now);

  // --- 자동 알림 (#1275) ---

  /// 보낸 일과 요약 (보낸 보호자, 이룸이, 제목, 예정 시각)
  interface SentRoutineRow {

    String getMemberId();

    String getProfileId();

    String getTitle();

    LocalDateTime getScheduledAt();
  }

  /**
   * 어제 보냈는데 오늘 아직 안 보낸 보호자의 어제 일과 (최신순)
   * 제외: 예시 일과, 일과관리 복사본, 임시저장, 반복 일과를 가진 보호자
   */
  @Query("""
    select r.createdBy as memberId, r.profile.id as profileId, r.title as title, r.scheduledAt as scheduledAt
    from Routine r
    where r.libraryOnly = false and r.isExample = false and r.status in :statuses
      and r.scheduledAt >= :yesterdayStart and r.scheduledAt < :todayStart
      and not exists (
        select t.id from Routine t
        where t.createdBy = r.createdBy and t.libraryOnly = false and t.isExample = false
          and t.status in :statuses and t.scheduledAt >= :todayStart and t.scheduledAt < :tomorrowStart)
      and not exists (select s.id from RoutineSchedule s where s.ownerMemberId = r.createdBy)
    order by r.scheduledAt desc
    """)
  List<SentRoutineRow> findSentYesterdayNotToday(@Param("statuses") Collection<RoutineStatus> statuses,
    @Param("yesterdayStart") LocalDateTime yesterdayStart, @Param("todayStart") LocalDateTime todayStart,
    @Param("tomorrowStart") LocalDateTime tomorrowStart);

  /// since 이후 끝난 일과 중 그 이룸이의 첫 완료 (더 이른 완료가 없는 것)
  @Query("""
    select r.createdBy as memberId, r.profile.id as profileId, r.title as title, r.scheduledAt as scheduledAt
    from Routine r
    where r.status = :completed and r.completedAt >= :since and r.isExample = false and r.libraryOnly = false
      and not exists (
        select e.id from Routine e
        where e.profile = r.profile and e.status = :completed and e.isExample = false and e.completedAt < r.completedAt)
    """)
  List<SentRoutineRow> findFirstCompletionsSince(@Param("completed") RoutineStatus completed,
    @Param("since") LocalDateTime since);

  /// 보호자마다 가장 최근에 보낸 일과 (최신순, 호출부가 회원별 첫 줄만 씀)
  @Query("""
    select r.createdBy as memberId, r.profile.id as profileId, r.title as title, r.scheduledAt as scheduledAt
    from Routine r
    where r.createdBy in :memberIds and r.libraryOnly = false and r.isExample = false and r.status in :statuses
      and r.scheduledAt >= :since
    order by r.scheduledAt desc
    """)
  List<SentRoutineRow> findRecentSentByMembers(@Param("memberIds") Collection<String> memberIds,
    @Param("statuses") Collection<RoutineStatus> statuses, @Param("since") LocalDateTime since);

  // --- 리텐션 자동 알림·연속 기록 (#1409) ---

  /**
   * 오늘 보낸 확정 일과 중, 그 이룸이가 오늘 일과·카드를 하나도 안 마친 것 (최신순, 보호자당 첫 줄만 씀)
   * 제외: 예시 일과, 일과관리 복사본. 이룸이 기기 연결 여부는 호출부가 거름
   */
  @Query("""
    select r.createdBy as memberId, r.profile.id as profileId, r.title as title, r.scheduledAt as scheduledAt
    from Routine r
    where r.status = :confirmed and r.isExample = false and r.libraryOnly = false
      and r.scheduledAt >= :todayStart and r.scheduledAt < :tomorrowStart
      and not exists (
        select c.id from Routine c
        where c.profile = r.profile and c.completedAt >= :todayStart and c.completedAt < :tomorrowStart)
      and not exists (
        select s.id from RoutineStep s
        where s.routine.profile = r.profile and s.completedAt >= :todayStart and s.completedAt < :tomorrowStart)
    order by r.scheduledAt desc
    """)
  List<SentRoutineRow> findSentTodayWithoutProgress(@Param("confirmed") RoutineStatus confirmed,
    @Param("todayStart") LocalDateTime todayStart, @Param("tomorrowStart") LocalDateTime tomorrowStart);

  /// 이 보호자들 중 일과를 하나라도 만든 사람 (예시 제외, 임시저장 포함)
  @Query("select distinct r.createdBy from Routine r where r.createdBy in :memberIds and r.isExample = false")
  List<String> findCreatorIdsAmong(@Param("memberIds") Collection<String> memberIds);

  /**
   * 처음 보낸 일과가 [from, to) 에 만들어진 보호자의 그 일과 (만든 차례, 호출부가 보호자당 첫 줄만 씀)
   * 제외: 예시 일과, 일과관리 복사본, 그 이룸이가 마친 일과가 있는 경우(같은 기기 이룸이 화면으로 쓰는 중)
   */
  @Query("""
    select r.createdBy as memberId, r.profile.id as profileId, r.title as title, r.scheduledAt as scheduledAt
    from Routine r
    where r.status in :statuses and r.isExample = false and r.libraryOnly = false
      and r.createdAt >= :from and r.createdAt < :to
      and not exists (
        select e.id from Routine e
        where e.createdBy = r.createdBy and e.status in :statuses and e.isExample = false and e.libraryOnly = false
          and e.createdAt < :from)
      and not exists (select c.id from Routine c where c.profile = r.profile and c.status = :completed)
    order by r.createdAt asc
    """)
  List<SentRoutineRow> findFirstSentBetween(@Param("statuses") Collection<RoutineStatus> statuses,
    @Param("completed") RoutineStatus completed, @Param("from") LocalDateTime from, @Param("to") LocalDateTime to);

  /// 이룸이 한 명의 일과를 마친 시각 (since 이후, 일과관리 복사본 제외)
  @Query("""
    select r.completedAt from Routine r
    where r.profile.id = :profileId and r.status = :completed and r.libraryOnly = false
      and r.completedAt >= :since
    """)
  List<LocalDateTime> findCompletedAtsByProfileSince(@Param("profileId") String profileId,
    @Param("completed") RoutineStatus completed, @Param("since") LocalDateTime since);

  /// 이룸이·마친 시각 한 줄
  interface ProfileCompletionRow {

    String getProfileId();

    LocalDateTime getCompletedAt();
  }

  /// 여러 이룸이의 일과를 마친 시각 (since 이후, 일과관리 복사본 제외)
  @Query("""
    select r.profile.id as profileId, r.completedAt as completedAt from Routine r
    where r.profile.id in :profileIds and r.status = :completed and r.libraryOnly = false
      and r.completedAt >= :since
    """)
  List<ProfileCompletionRow> findCompletedAtsByProfilesSince(@Param("profileIds") Collection<String> profileIds,
    @Param("completed") RoutineStatus completed, @Param("since") LocalDateTime since);

  /// [from, to) 에 일과를 마친 이룸이 id
  @Query("""
    select distinct r.profile.id from Routine r
    where r.status = :completed and r.libraryOnly = false and r.completedAt >= :from and r.completedAt < :to
    """)
  List<String> findProfileIdsCompletedBetween(@Param("completed") RoutineStatus completed,
    @Param("from") LocalDateTime from, @Param("to") LocalDateTime to);

  /** 일과를 읽지 않고 이룸이 id 만. 이룸이 행을 먼저 잠근 뒤 일과를 새로 읽으려는 호출부용 */
  @Query("select r.profile.id from Routine r where r.id = :routineId")
  Optional<String> findProfileIdById(@Param("routineId") String routineId);
}
