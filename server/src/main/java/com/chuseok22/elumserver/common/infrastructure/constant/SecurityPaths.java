package com.chuseok22.elumserver.common.infrastructure.constant;

public final class SecurityPaths {

  public static final String ADMIN_MATCHER = "/admin/**";
  public static final String ADMIN_LOGIN = "/admin/login";
  public static final String ADMIN_DASHBOARD = "/admin/dashboard";
  public static final String ADMIN_LOGOUT = "/admin/logout";
  /**
   * 관리자 화면이 쓰는 CSS·JS. **로그인 전에도 받을 수 있어야 한다**.
   *
   * <p>막아 두면 브라우저가 이 파일을 요청했을 때 로그인 페이지(HTML)가 돌아오고,
   * MIME 타입이 맞지 않아 스타일과 스크립트가 통째로 무시된다. 로그인 화면부터
   * 글자만 남는다.
   */
  public static final String ADMIN_ASSETS_MATCHER = "/admin/vendor/**";
  public static final String ADMIN_SCRIPTS_MATCHER = "/admin/js/**";
  public static final String API_MATCHER = "/api/**";
  public static final String API_AUTH_MATCHER = "/api/auth/**";
  /**
   * 토큰 갱신. <b>점검 중에도 연다</b>.
   *
   * <p>갱신이 503을 받으면 앱은 세션이 끝난 것으로 처리할 수 있다. 점검 한 번에 모든 사용자가
   * 로그아웃되지 않게 이 경로만은 막지 않는다.
   */
  public static final String API_AUTH_REFRESH = "/api/auth/refresh";
  /** 이룸이 휴대폰이 연결 암호를 넣는 곳. 로그인 전에 부르므로 인증이 없다. */
  public static final String API_DEVICE_LINK_REDEEM = "/api/device-links/redeem";
  /**
   * 앱이 시작하며 서버 상태를 묻는 곳.
   *
   * <p>인증이 없다. 로그인 전에도, <b>점검 중에도</b> 부를 수 있어야 한다 —
   * 여기까지 막으면 앱이 점검 사실을 받을 방법이 없어 무한 로딩으로 보인다.
   */
  public static final String API_APP_STATUS = "/api/app/status";
  /**
   * 약관 전문을 주는 곳.
   *
   * <p>인증이 없다. <b>가입하기 전에 읽는 문서</b>라 로그인을 요구할 수 없다.
   */
  public static final String API_CONSENT_DOCUMENTS = "/api/consents/documents";
  /**
   * 보호자 홈 공지 팝업 목록과 이미지.
   *
   * <p>인증이 없다. 읽기 전용이고, 토큰이 만료된 순간에도 팝업 하나 때문에 갱신이 돌면 안 된다.
   * <b>점검 중에는 막는다</b>({@code MaintenanceModeFilter} 의 열린 경로에 넣지 않았다) —
   * 점검 중이면 앱이 점검 화면만 띄우므로 공지가 나갈 자리가 없다.
   */
  public static final String API_APP_NOTICES = "/api/app/notices";
  public static final String API_APP_NOTICE_IMAGE = "/api/app/notices/*/image";
  /**
   * Google AdMob 이 보상형 광고 시청이 끝날 때 부르는 서버 콜백.
   *
   * <p>토큰이 없다 — Google 서버가 부른다. **인증은 쿼리의 ECDSA 서명이다**(서명이 틀리면 400, 아무것도 주지 않는다).
   * 점검 중에는 막는다(다른 API 와 같다).
   */
  public static final String API_ADS_SSV = "/api/ads/ssv";
  /**
   * 스토어 결제 알림 (#1071): App Store Server Notifications V2, Google Play RTDN(Pub/Sub 푸시).
   *
   * <p>토큰이 없다 — 스토어 서버가 부른다. **인증은 Apple 알림 서명, Google 푸시 주소의 token** 이다.
   * 점검·이전 잠금 중에는 막는다(503 > 스토어가 다시 보낸다).
   */
  public static final String API_SUBSCRIPTION_APPLE_NOTIFICATIONS = "/api/subscriptions/apple/notifications";
  public static final String API_SUBSCRIPTION_GOOGLE_NOTIFICATIONS = "/api/subscriptions/google/notifications";
  /**
   * 수동 검증용 경로 (지금 이 경로의 컨트롤러는 없음). <b>API 체인에서 누구도 부를 수 없게 막는다.</b>
   *
   * <p>API 체인의 마지막 규칙이 보호자 권한이라, 따로 막지 않으면 가입한 누구나 부를 수 있음.
   * API 체인에는 관리자 역할이 없으므로 "관리자만"이 아니라 전부 막음. 관리자 프롬프트 시험 화면은 서비스를 직접 부름
   */
  public static final String API_INTERNAL_MATCHER = "/api/internal/**";
  /**
   * 관제소(suh-project-control)가 확인할 일을 모아 가는 곳 (#1229).
   *
   * <p><b>관리자·API 보안 체인 어디에도 걸리지 않는다</b>(/admin/**, /api/** 밖). 로그인·JWT 가 없고
   * 인증은 컨트롤러가 X-Control-Token 을 환경 변수 토큰과 상수 시간 비교로 확인한다. 점검 중에도 연다.
   */
  public static final String CONTROL_ATTENTION = "/control/attention";
  /**
   * 서버 성능 지표 (#1222). 같은 NAS 의 Prometheus 만 수집기 전용 토큰으로 부름
   *
   * <p>공개 도메인과 같은 포트라 체인 밖에 두면 누구나 읽음. 지표 경로 하나만 열고 나머지 actuator 는 전부 막음
   */
  public static final String ACTUATOR_MATCHER = "/actuator/**";
  public static final String ACTUATOR_PROMETHEUS = "/actuator/prometheus";
  // 서블릿 필터의 경로 앞부분 비교용 (요청 로그 숨김·5xx 급증 집계 제외)
  public static final String ACTUATOR_PATH_PREFIX = "/actuator/";

  private SecurityPaths() {
  }
}
