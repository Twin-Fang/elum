package com.chuseok22.elumserver.license.application.service;

import com.chuseok22.elumserver.license.core.AppliedPlan;
import com.chuseok22.elumserver.license.core.Entitlement;
import com.chuseok22.elumserver.license.core.PlanType;
import java.util.Collection;
import java.util.Map;

/**
 * 권한을 묻는 <b>단 하나의 통로</b>.
 *
 * <p>기능 코드는 이 인터페이스만 부르고 내부가 설정 값인지 테이블인지 모른다. 플랜이
 * 셋 이상 되거나 기관별 커스텀 한도가 필요해져 구현을 갈아끼워도 <b>부르는 쪽은 한 줄도
 * 바뀌지 않는다.</b>
 *
 * <p>예외는 {@link #requireAllowed} 만 던진다. 한도를 넘었을 때 무엇을 할지는 기능마다 다르기
 * 때문이다 — 일과 생성은 거부하지만 AI 삽화는 거부 대신 픽토그램으로 내려간다.
 */
public interface EntitlementService {

  /// 지금 적용되는 플랜: 구독 Pro + 선물·체험 Pro, 그 외 FREE. 앱 내 정보·크레딧 지급·관리자 크레딧 화면이 모두 이 판정을 쓴다.
  PlanType planOf(String memberId);

  /// planOf 와 같은 판정에 출처(구독·선물·체험)와 Pro 종료 시각을 붙인 결과. 조회 실패는 planOf 처럼 Free
  AppliedPlan appliedPlanOf(String memberId);

  /// appliedPlanOf 를 회원 여러 명에게 한 번에 (회원 id > 결과). 쿼리는 회원 수와 상관없이 종류마다 1000명당 1회
  /// 관리자 집계용이라 조회 실패를 Free 로 바꾸지 않고 예외로 알림
  Map<String, AppliedPlan> appliedPlansOf(Collection<String> memberIds);

  /// 켜짐/꺼짐 권한.
  boolean isAllowed(String memberId, Entitlement flag);

  /// Pro 검문: 꺼져 있으면 로그 + 403 {@link Entitlement#rejectionCode()} (기능 API 입구에서 부름)
  void requireAllowed(String memberId, Entitlement flag);

  /// 수치 한도. {@link Entitlement#UNLIMITED}(-1)이면 무제한.
  int limitOf(String memberId, Entitlement limit);

  /// 현재 사용량이 한도 안인가. 무제한이면 언제나 true.
  boolean isWithinLimit(String memberId, Entitlement limit, long current);

  // --- 플랜을 이미 아는 경우 ---
  //
  // 위 memberId 버전은 부를 때마다 구독을 다시 조회한다. 한 요청에서 권한을 여러 번
  // 물어야 하면 조회도 그만큼 늘어난다. 그런 자리에서는 plan을 한 번 구해 아래를 쓴다.

  boolean isAllowed(PlanType plan, Entitlement flag);

  int limitOf(PlanType plan, Entitlement limit);

  boolean isWithinLimit(PlanType plan, Entitlement limit, long current);

  EntitlementSnapshot snapshot(String memberId);

  /// 요금제 한 벌의 권한 (회원과 무관한 설정값). Free 앱이 요금제 화면 혜택을 그릴 원본 (#1165)
  EntitlementSnapshot planSnapshot(PlanType plan);
}
