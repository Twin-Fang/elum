package com.chuseok22.elumserver.common.infrastructure.config;

import com.chuseok22.elumserver.admin.infrastructure.security.AdminLoginAttemptFilter;
import com.chuseok22.elumserver.admin.infrastructure.security.AdminLoginSuccessHandler;
import com.chuseok22.elumserver.common.infrastructure.constant.SecurityPaths;
import com.chuseok22.elumserver.common.infrastructure.jwt.JwtAuthenticationEntryPoint;
import com.chuseok22.elumserver.common.infrastructure.jwt.JwtAuthenticationFilter;
import com.chuseok22.elumserver.systemconfig.infrastructure.security.MaintenanceModeFilter;
import com.chuseok22.elumserver.systemconfig.application.service.MigrationLock;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.common.infrastructure.jwt.JwtProvider;
import com.chuseok22.elumserver.common.infrastructure.jwt.LinkAccessValidator;
import com.chuseok22.elumserver.common.infrastructure.jwt.TokenAccessValidator;
import com.chuseok22.elumserver.common.infrastructure.security.MetricsScrapeTokenFilter;
import com.chuseok22.elumserver.common.infrastructure.store.SharedStateStore;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.core.annotation.Order;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.ProviderManager;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.AnonymousAuthenticationFilter;
import org.springframework.security.web.authentication.HttpStatusEntryPoint;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

  private static final String GUARDIAN = "ROLE_GUARDIAN";
  private static final String ELUMI = "ROLE_ELUMI";


  private final UserDetailsService memberUserDetailsService;
  private final UserDetailsService adminUserDetailsService;

  private final LinkAccessValidator linkAccessValidator;
  private final JwtProvider jwtProvider;
  private final JwtAuthenticationEntryPoint jwtAuthenticationEntryPoint;
  private final TokenAccessValidator tokenAccessValidator;
  private final SystemConfigService systemConfigService;
  private final SharedStateStore sharedStateStore;

  // Lombok @RequiredArgsConstructor는 필드의 @Qualifier를 생성자 파라미터로 복사하지 않고,
  // UserDetailsService 구현체를 직접 import하면 common -> member/admin 역방향 패키지 의존이
  // 생기므로, 인터페이스 타입 + 빈 이름 기반 @Qualifier로 명시적 생성자를 작성한다.
  // TokenAccessValidator도 같은 이유로 인터페이스 타입으로 받는다(구현은 member 도메인).
  public SecurityConfig(
    @Qualifier("memberUserDetailsService") UserDetailsService memberUserDetailsService,
    @Qualifier("adminUserDetailsService") UserDetailsService adminUserDetailsService,
    JwtProvider jwtProvider,
    JwtAuthenticationEntryPoint jwtAuthenticationEntryPoint,
    TokenAccessValidator tokenAccessValidator,
    LinkAccessValidator linkAccessValidator,
    SystemConfigService systemConfigService,
    SharedStateStore sharedStateStore
  ) {
    this.memberUserDetailsService = memberUserDetailsService;
    this.adminUserDetailsService = adminUserDetailsService;
    this.jwtProvider = jwtProvider;
    this.jwtAuthenticationEntryPoint = jwtAuthenticationEntryPoint;
    this.linkAccessValidator = linkAccessValidator;
    this.tokenAccessValidator = tokenAccessValidator;
    this.systemConfigService = systemConfigService;
    this.sharedStateStore = sharedStateStore;
  }

  @Bean
  public PasswordEncoder passwordEncoder() {
    return new BCryptPasswordEncoder();
  }

  // Member/Admin이 동일한 BCryptPasswordEncoder 인스턴스로 encode/match를 수행하도록
  // DaoAuthenticationProvider를 도메인별로 직접 구성한다.
  // Spring Security 7.1.0에서는 DaoAuthenticationProvider의 무인자 생성자와
  // setUserDetailsService(...)가 제거되었으므로(javap로 실측 확인),
  // UserDetailsService를 받는 단일 생성자를 사용한다.
  @Primary
  @Bean
  public AuthenticationManager memberAuthenticationManager() {
    DaoAuthenticationProvider provider = new DaoAuthenticationProvider(memberUserDetailsService);
    provider.setPasswordEncoder(passwordEncoder());
    return new ProviderManager(provider);
  }

  @Bean
  public AuthenticationManager adminAuthenticationManager() {
    DaoAuthenticationProvider provider = new DaoAuthenticationProvider(adminUserDetailsService);
    provider.setPasswordEncoder(passwordEncoder());
    return new ProviderManager(provider);
  }

  /**
   * actuator 체인 (#1222): 지표 경로만 수집기 토큰으로 열고 나머지 actuator 는 전부 막음
   * 401 토큰 없음·불일치·설정 토큰 비어 있음, 403 토큰은 맞지만 지표 외 경로
   */
  @Bean
  @Order(0)
  public SecurityFilterChain actuatorSecurityFilterChain(
    HttpSecurity http,
    // 운영 값은 application-prod.yml(시크릿 APPLICATION_PROD_YML). 비면 지표도 401
    @Value("${elum.metrics.scrape-token:}") String metricsScrapeToken
  ) throws Exception {
    http
      .securityMatcher(SecurityPaths.ACTUATOR_MATCHER)
      .csrf(csrf -> csrf.disable())
      .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
      .authorizeHttpRequests(auth -> auth
        .requestMatchers(HttpMethod.GET, SecurityPaths.ACTUATOR_PROMETHEUS)
        .hasAuthority(MetricsScrapeTokenFilter.METRICS_SCRAPER_AUTHORITY)
        .anyRequest().denyAll()
      )
      // 상태 코드만 (sendError 의 /error 재진입 없음)
      .exceptionHandling(handling -> handling
        .authenticationEntryPoint(new HttpStatusEntryPoint(HttpStatus.UNAUTHORIZED))
        .accessDeniedHandler((request, response, exception) -> response.setStatus(HttpServletResponse.SC_FORBIDDEN))
      )
      .addFilterBefore(new MetricsScrapeTokenFilter(metricsScrapeToken), AnonymousAuthenticationFilter.class);

    return http.build();
  }

  @Bean
  @Order(1)
  public SecurityFilterChain adminSecurityFilterChain(HttpSecurity http) throws Exception {
    http
      .securityMatcher(SecurityPaths.ADMIN_MATCHER)
      .authenticationManager(adminAuthenticationManager())
      .authorizeHttpRequests(auth -> auth
        .requestMatchers(
          SecurityPaths.ADMIN_LOGIN,
          SecurityPaths.ADMIN_ASSETS_MATCHER,
          SecurityPaths.ADMIN_SCRIPTS_MATCHER
        ).permitAll()
        .anyRequest().authenticated()
      )
      .formLogin(form -> form
        .loginPage(SecurityPaths.ADMIN_LOGIN)
        // loginPage()만으로는 POST 처리 URL이 기본값 "/login"으로 남는다.
        // admin/login.html의 폼이 "/admin/login"으로 제출하므로 명시적으로 맞춰준다.
        .loginProcessingUrl(SecurityPaths.ADMIN_LOGIN)
        // 성공하면 그 아이디의 시도 기록을 지우고 대시보드로 (실패만 센다, #1102)
        .successHandler(new AdminLoginSuccessHandler(sharedStateStore))
        .permitAll()
      )
      .logout(logout -> logout
        .logoutUrl(SecurityPaths.ADMIN_LOGOUT)
        .logoutSuccessUrl(SecurityPaths.ADMIN_LOGIN)
      )
      // 관리자 화면 안에서만 iframe 허용 (API 문서 화면). 외부 사이트가 끼워 넣는 것은 계속 막는다.
      .headers(headers -> headers.frameOptions(frame -> frame.sameOrigin()))
      // 로그인 시도 제한: 인증 처리보다 먼저 (한도 초과 시 비밀번호를 대조하지 않는다)
      .addFilterBefore(new AdminLoginAttemptFilter(sharedStateStore), UsernamePasswordAuthenticationFilter.class);

    return http.build();
  }

  @Bean
  @Order(2)
  public SecurityFilterChain apiSecurityFilterChain(HttpSecurity http) throws Exception {
    JwtAuthenticationFilter jwtAuthenticationFilter = new JwtAuthenticationFilter(jwtProvider, tokenAccessValidator, linkAccessValidator);
    // 빈으로 두지 않는다 — @Component 로 두면 Spring Boot 가 서블릿 필터로 한 번 더 등록해
    // 관리자 경로까지 타게 된다. API 체인에만 건다.
    MaintenanceModeFilter maintenanceModeFilter = new MaintenanceModeFilter(systemConfigService, new MigrationLock(systemConfigService));

    http
      .securityMatcher(SecurityPaths.API_MATCHER)
      .csrf(csrf -> csrf.disable())
      .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
      .authorizeHttpRequests(auth -> auth
        .requestMatchers(SecurityPaths.API_AUTH_MATCHER).permitAll()
        .requestMatchers(HttpMethod.GET, SecurityPaths.API_APP_STATUS).permitAll()
        .requestMatchers(HttpMethod.GET, SecurityPaths.API_CONSENT_DOCUMENTS).permitAll()
        // Google 보상형 광고 콜백 — 인증은 서명이다
        .requestMatchers(HttpMethod.GET, SecurityPaths.API_ADS_SSV).permitAll()
        // 스토어 결제 알림 — 인증은 Apple 서명·Google 푸시 토큰이다 (#1071)
        .requestMatchers(HttpMethod.POST, SecurityPaths.API_SUBSCRIPTION_APPLE_NOTIFICATIONS,
          SecurityPaths.API_SUBSCRIPTION_GOOGLE_NOTIFICATIONS).permitAll()
        // 공지 팝업 — 읽기 전용, 인증 없음
        .requestMatchers(HttpMethod.GET, SecurityPaths.API_APP_NOTICES, SecurityPaths.API_APP_NOTICE_IMAGE).permitAll()
        // ── 이룸이 휴대폰이 할 수 있는 것 ──
        // 두 휴대폰은 같은 계정이라 memberId가 같다. 나누지 않으면 이룸이 휴대폰에서
        // 일과 삭제·회원 탈퇴가 그대로 된다. **허용할 것만 적고 나머지는 막는다** —
        // 반대로 하면 엔드포인트가 늘 때마다 막는 걸 잊는다.
        .requestMatchers(HttpMethod.GET, "/api/routines/**", "/api/member/me").hasAnyAuthority(ELUMI, GUARDIAN)
        .requestMatchers(HttpMethod.PUT, "/api/routines/*/progress").hasAnyAuthority(ELUMI, GUARDIAN)
        // 가족 시간대: 보호자 값 저장, 이룸이 휴대폰은 새 앱 표시만 (#1744)
        .requestMatchers(HttpMethod.PUT, "/api/member/time-zone").hasAnyAuthority(ELUMI, GUARDIAN)
        // 이룸이 휴대폰이 자기 연결을 끊는다. 보호자 토큰도 컨트롤러까지 보내 코드가 있는 403 으로 답하게 한다.
        .requestMatchers(HttpMethod.DELETE, "/api/device-links/current").hasAnyAuthority(ELUMI, GUARDIAN)
        // 이룸이 휴대폰도 푸시 토큰을 등록·해제한다. 이룸이 기기 구분은 서버가 토큰의 연결 ID 로 붙인다.
        .requestMatchers(HttpMethod.PUT, "/api/push-devices").hasAnyAuthority(ELUMI, GUARDIAN)
        .requestMatchers(HttpMethod.DELETE, "/api/push-devices/*").hasAnyAuthority(ELUMI, GUARDIAN)
        // 수동 검증용 창구는 아무도 못 부름. anyRequest 보다 앞 (뒤면 보호자 권한 규칙에 먼저 걸려 가입한 누구나 부름)
        .requestMatchers(SecurityPaths.API_INTERNAL_MATCHER).denyAll()
        // 연결 암호 넣기(/api/device-links/redeem)도 여기 걸린다 — 이룸이 휴대폰도 로그인한 뒤에만 연결한다.
        .anyRequest().hasAuthority(GUARDIAN)
      )
      .exceptionHandling(handling -> handling.authenticationEntryPoint(jwtAuthenticationEntryPoint))
      .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class)
      // 점검 중이면 인증보다 먼저 503 — 만료 토큰이 401을 받고 갱신에 나서지 않게 한다.
      .addFilterBefore(maintenanceModeFilter, JwtAuthenticationFilter.class);

    return http.build();
  }
}
