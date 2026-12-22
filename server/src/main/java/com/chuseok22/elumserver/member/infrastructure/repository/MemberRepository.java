package com.chuseok22.elumserver.member.infrastructure.repository;

import com.chuseok22.elumserver.auth.infrastructure.oauth.OAuthProvider;
import com.chuseok22.elumserver.common.application.stats.StatsBucketCount;
import com.chuseok22.elumserver.member.core.MemberAccountKind;
import com.chuseok22.elumserver.member.infrastructure.entity.Member;
import com.chuseok22.elumserver.member.infrastructure.entity.MemberStatus;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface MemberRepository extends JpaRepository<Member, String> {

  boolean existsByUsername(String username);

  boolean existsByNickname(String nickname);

  // 보호자 닉네임 변경: 대소문자 무시, 본인 제외
  boolean existsByNicknameIgnoreCaseAndIdNot(String nickname, String id);

  /** 닉네임이 없는 계정 (V46 이전 가입자). 기동 시 일괄 채움용 */
  List<Member> findAllByNicknameIsNull();

  /**
   * 계정 행을 잠그고 읽는다. 같은 보호자의 새 이룸이 만들기가 겹칠 때 차례로 줄 세우려는 것이다 —
   * 아직 없는 이룸이는 잠글 행이 없어서, 이 보호자의 계정 행을 대신 잠근다.
   */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select m from Member m where m.id = :id")
  Optional<Member> findByIdForUpdate(@Param("id") String id);

  Optional<Member> findByUsername(String username);

  /**
   * 관리자 회원 목록: 상태 · 검색어(회원 id 조각 · 아이디 · 보호자 닉네임 · 이룸이 호칭) · 지금 유효한 요금제로 거른다.
   *
   * <p>요금제는 {@code Subscription.effectivePlan} 과 같은 기준(ACTIVE · 만료 전 PRO)이다. 구독을 그 조건으로
   * left join 하므로 s 가 있으면 지금 PRO, 없으면 FREE(구독 행이 없는 회원 포함)이고 정렬 "s.plan" 도 같은 기준이 된다
   * (회원당 구독은 최대 1행). 검색어는 호출부가
   * {@code AdminListQuery.likePattern()} 으로 이스케이프해 넘긴다.
   * 한 보호자에 이룸이가 여럿이어도 중복되지 않도록 이룸이 호칭은 join 대신 exists 를 쓴다.
   *
   * @param hasKeyword  false 면 pattern 을 보지 않는다 (null 파라미터 타입 추론 문제를 피하려고 따로 받음)
   * @param planFilter  ALL, PRO, FREE
   * @param joinedFrom  가입일 기간 시작(포함). 필터가 없으면 아주 이른 날 (null 바인딩을 피하려고 늘 값을 넣음)
   * @param hasLastActivePeriod false 면 최근 활동 기간을 보지 않음 (활동 기록 없는 회원도 나옴)
   * @param hasProvider false 면 로그인 제공자를 보지 않음. providers 는 늘 1개 이상 (빈 in 을 피함)
   * @param accountKinds 계정 종류 (필터가 없으면 전체 종류, 늘 1개 이상 #1436)
   */
  @Query("""
    select m from Member m
    left join Subscription s on s.member = m
      and s.plan = com.chuseok22.elumserver.license.core.PlanType.PRO
      and s.status = com.chuseok22.elumserver.license.core.SubscriptionStatus.ACTIVE
      and (s.expiresAt is null or s.expiresAt >= :now)
    where m.status in :statuses
      and m.createdAt >= :joinedFrom and m.createdAt < :joinedToExclusive
      and (:hasLastActivePeriod = false
        or (m.lastActivityAt >= :lastActiveFrom and m.lastActivityAt < :lastActiveToExclusive))
      and (:hasProvider = false
        or exists (
          select 1 from AuthIdentity a
          where a.memberId = m.id and a.provider in :providers
        ))
      and m.accountKind in :accountKinds
      and (:hasKeyword = false
        or lower(m.id) like lower(:pattern) escape '\\'
        or lower(m.username) like lower(:pattern) escape '\\'
        or lower(m.nickname) like lower(:pattern) escape '\\'
        or exists (
          select 1 from ProfileGuardian g
          where g.member = m
            and lower(g.profile.nickname) like lower(:pattern) escape '\\'
        ))
      and (:planFilter = 'ALL'
        or (:planFilter = 'PRO' and s.id is not null)
        or (:planFilter = 'FREE' and s.id is null))
    """)
  Page<Member> searchForAdmin(
    @Param("hasKeyword") boolean hasKeyword, @Param("pattern") String pattern,
    @Param("statuses") Collection<MemberStatus> statuses, @Param("planFilter") String planFilter,
    @Param("now") LocalDateTime now, @Param("joinedFrom") LocalDateTime joinedFrom,
    @Param("joinedToExclusive") LocalDateTime joinedToExclusive,
    @Param("hasLastActivePeriod") boolean hasLastActivePeriod, @Param("lastActiveFrom") LocalDateTime lastActiveFrom,
    @Param("lastActiveToExclusive") LocalDateTime lastActiveToExclusive,
    @Param("hasProvider") boolean hasProvider, @Param("providers") Collection<OAuthProvider> providers,
    @Param("accountKinds") Collection<MemberAccountKind> accountKinds,
    Pageable pageable
  );

  long countByStatus(MemberStatus status);

  // --- 탈퇴 계정 ---
  // 탈퇴해도 행이 남으므로, 탈퇴 전처럼 "회원"을 세고 보여주려면 WITHDRAWN 을 빼야 한다.

  long countByStatusNot(MemberStatus status);

  /// 마지막 활동이 after 이후인 회원 수 (탈퇴 제외, 일반 계정만 #1436)
  @Query(value = """
    select count(*) from member m
    where m.last_activity_at > :after and m.status <> 'WITHDRAWN'
      and\s""" + MemberAccountKind.COUNTED_MEMBER_SQL, nativeQuery = true)
  long countCountedActiveAfter(@Param("after") LocalDateTime after);

  /**
   * 보관 기간이 지난 탈퇴 계정. 완전 삭제 스케줄러가 쓴다.
   *
   * <p>탈퇴 시각이 비어 있는 탈퇴 계정도 고른다 — 언제 탈퇴했는지 모르면 보관 기간 안이라고
   * 말할 수 없다.
   */
  @Query("""
    select m.id from Member m
    where m.status = :status
      and (m.withdrawnAt is null or m.withdrawnAt <= :threshold)
    """)
  List<String> findWithdrawnIdsUntil(
    @Param("status") MemberStatus status, @Param("threshold") LocalDateTime threshold
  );

  /**
   * 관리자 크레딧 회원 검색 — 회원 id 그대로 · 아이디 · 이룸이 호칭 일부로 찾는다.
   *
   * <p>크레딧 표는 계정 단위라 회원 목록처럼 Member 를 페이지로 받지 않는다. 맞는 id 만 받아 계정 쪽에서 거른다.
   */
  @Query("""
    select m.id from Member m
    where m.id = :keyword
       or lower(m.username) like lower(concat('%', :keyword, '%'))
       or exists (
         select 1 from ProfileGuardian g
         where g.member = m
           and lower(g.profile.nickname) like lower(concat('%', :keyword, '%'))
       )
    """)
  List<String> findIdsByKeyword(@Param("keyword") String keyword);

  /// 자동 알림 (#1275): 이 상태로 마지막 활동이 [from, to) 인 회원 id (마지막 활동 = 인증 요청마다 60초 스로틀 갱신)
  @Query("""
    select m.id from Member m
    where m.status = :status and m.lastActivityAt >= :from and m.lastActivityAt < :to
    """)
  List<String> findIdsByStatusAndLastActivityBetween(@Param("status") MemberStatus status,
    @Param("from") LocalDateTime from, @Param("to") LocalDateTime to);

  /// 운영자 알림 조건 고르기: 이 상태로 joinedBefore 전에 가입한 회원 id (가입 오래된 순)
  @Query("select m.id from Member m where m.status = :status and m.createdAt < :joinedBefore order by m.createdAt asc")
  List<String> findIdsByStatusAndJoinedBefore(
    @Param("status") MemberStatus status, @Param("joinedBefore") LocalDateTime joinedBefore
  );

  /// 기간[from, to) 가입 수 (탈퇴 회원 포함 — 그날 가입한 사실은 남음, 일반 계정만 #1436)
  @Query(value = """
    select count(*) from member m
    where m.created_at >= :from and m.created_at < :to
      and\s""" + MemberAccountKind.COUNTED_MEMBER_SQL, nativeQuery = true)
  long countCountedJoinedBetween(@Param("from") LocalDateTime from, @Param("to") LocalDateTime to);

  /// 기간[from, to) 칸별 가입 수 (unit: day, month, 일반 계정만)
  @Query(value = """
    select to_char(date_trunc(cast(:unit as text), m.created_at), 'YYYY-MM-DD') as bucket, count(*) as total
    from member m
    where m.created_at >= :from and m.created_at < :to
      and\s""" + MemberAccountKind.COUNTED_MEMBER_SQL + """
     group by 1
    """, nativeQuery = true)
  List<StatsBucketCount> countJoinedByBucket(
    @Param("unit") String unit, @Param("from") LocalDateTime from, @Param("to") LocalDateTime to);

  /// 기간[from, to) 칸별 탈퇴 수 (되살린 계정은 탈퇴 시각이 비어 빠짐, 일반 계정만)
  @Query(value = """
    select to_char(date_trunc(cast(:unit as text), m.withdrawn_at), 'YYYY-MM-DD') as bucket, count(*) as total
    from member m
    where m.withdrawn_at >= :from and m.withdrawn_at < :to
      and\s""" + MemberAccountKind.COUNTED_MEMBER_SQL + """
     group by 1
    """, nativeQuery = true)
  List<StatsBucketCount> countWithdrawnByBucket(
    @Param("unit") String unit, @Param("from") LocalDateTime from, @Param("to") LocalDateTime to);

  /**
   * 관리자 설정 회원 고르기: 회원 id 그대로 · 아이디 일부 · 보호자 닉네임 일부 (최근 가입순, 호출부가 건수 제한)
   * pattern 은 호출부가 %·_ 를 이스케이프해 앞뒤에 % 를 붙여 넘김
   */
  @Query("""
    select m from Member m
    where m.id = :keyword
       or lower(m.username) like lower(:pattern) escape '\\'
       or lower(m.nickname) like lower(:pattern) escape '\\'
    order by m.createdAt desc
    """)
  List<Member> findForAdminPicker(
    @Param("keyword") String keyword, @Param("pattern") String pattern, Pageable pageable);

  /**
   * 관리자 목록 회원 조건: 회원 id 그대로 · 아이디 일부 · 이룸이 호칭 일부 > 회원 id (호출부가 건수 제한)
   * pattern 은 호출부가 %·_ 를 이스케이프해 앞뒤에 % 를 붙여 넘김
   */
  @Query("""
    select m.id from Member m
    where m.id = :keyword
       or lower(m.username) like lower(:pattern) escape '\\'
       or exists (
         select 1 from ProfileGuardian g
         where g.member = m
           and lower(g.profile.nickname) like lower(:pattern) escape '\\'
       )
    order by m.createdAt desc
    """)
  List<String> findIdsByKeywordPattern(
    @Param("keyword") String keyword, @Param("pattern") String pattern, Pageable pageable);

  /// 회원 id·마지막 활동 시각 투영
  interface MemberLastActivityRow {

    String getId();

    LocalDateTime getLastActivityAt();
  }

  /// 보호자 활동 기록 (staleBefore 이후 이미 기록됐으면 건너뜀)
  @Modifying
  @Query("update Member m set m.lastGuardianActivityAt = :now where m.id = :memberId "
    + "and (m.lastGuardianActivityAt is null or m.lastGuardianActivityAt < :staleBefore)")
  void touchGuardianActivity(@Param("memberId") String memberId, @Param("now") LocalDateTime now,
    @Param("staleBefore") LocalDateTime staleBefore);

  /// 이 회원들 중 activeAfter 이후 보호자로 활동한 회원 id
  @Query("select m.id from Member m where m.id in :memberIds and m.lastGuardianActivityAt >= :activeAfter")
  List<String> findIdsWithGuardianActivityAfter(@Param("memberIds") Collection<String> memberIds,
    @Param("activeAfter") LocalDateTime activeAfter);

  /// 알림 효과 (#1409): 이 회원들의 마지막 활동 시각
  @Query("select m.id as id, m.lastActivityAt as lastActivityAt from Member m where m.id in :memberIds")
  List<MemberLastActivityRow> findLastActivitiesByIdIn(@Param("memberIds") Collection<String> memberIds);

  /// 회원 id·가입 시각 투영
  interface MemberSignupRow {

    String getId();

    LocalDateTime getCreatedAt();
  }

  /// 선물·체험 일괄 판정: 이 회원들의 가입 시각
  @Query("select m.id as id, m.createdAt as createdAt from Member m where m.id in :memberIds")
  List<MemberSignupRow> findSignupsByIdIn(@Param("memberIds") Collection<String> memberIds);

  /// 이 상태가 아닌 회원 id 전부 (탈퇴 제외 전체 회원의 실제 요금제 집계용)
  @Query("select m.id from Member m where m.status <> :status")
  List<String> findIdsByStatusNot(@Param("status") MemberStatus status);
}
