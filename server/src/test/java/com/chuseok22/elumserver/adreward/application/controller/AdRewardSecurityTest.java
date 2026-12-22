package com.chuseok22.elumserver.adreward.application.controller;

import com.chuseok22.elumserver.adreward.application.service.AdSsvRelayService;
import com.chuseok22.elumserver.systemconfig.application.service.MigrationLock;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.chuseok22.elumserver.adreward.application.service.AdRewardGrantService;
import com.chuseok22.elumserver.adreward.application.service.AdRewardOffer;
import com.chuseok22.elumserver.adreward.application.service.AdRewardResult;
import com.chuseok22.elumserver.adreward.application.service.AdRewardSessionInfo;
import com.chuseok22.elumserver.adreward.application.service.AdRewardSessionService;
import com.chuseok22.elumserver.adreward.application.service.SsvCallback;
import com.chuseok22.elumserver.adreward.application.service.SsvCallbackVerifier;
import com.chuseok22.elumserver.adreward.application.service.SsvInvalidException;
import com.chuseok22.elumserver.adreward.application.service.SsvKeysUnavailableException;
import com.chuseok22.elumserver.common.infrastructure.config.SecurityConfig;
import com.chuseok22.elumserver.common.infrastructure.jwt.JwtAuthenticationEntryPoint;
import com.chuseok22.elumserver.common.infrastructure.jwt.JwtProvider;
import com.chuseok22.elumserver.common.infrastructure.jwt.LinkAccessValidator;
import com.chuseok22.elumserver.common.infrastructure.jwt.TokenAccessValidator;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.common.infrastructure.store.SharedStateStore;
import java.time.LocalDateTime;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.data.jpa.mapping.JpaMetamodelMappingContext;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

/**
 * 광고 보상 API 의 **문 앞** (#463): 누가 들어올 수 있는가, Google 콜백은 어떤 코드로 답하는가.
 *
 * <p>콜백이 인증 없이 열려 있는 만큼, 서명이 틀리면 반드시 막히고(400) 지급 서비스는 한 번도 불리지 않아야 한다. 반대로
 * 보호자 API 는 토큰이 있어야 하고, 이룸이 휴대폰(ELUMI)은 부를 수 없어야 한다 — 광고는 보호자 화면에만 있다.
 */
@WebMvcTest(controllers = {AdRewardController.class, AdSsvCallbackController.class})
@Import({SecurityConfig.class, JwtAuthenticationEntryPoint.class})
class AdRewardSecurityTest {

  private static final SimpleGrantedAuthority MEMBER = new SimpleGrantedAuthority("ROLE_MEMBER");
  private static final SimpleGrantedAuthority GUARDIAN = new SimpleGrantedAuthority("ROLE_GUARDIAN");
  private static final SimpleGrantedAuthority ELUMI = new SimpleGrantedAuthority("ROLE_ELUMI");

  @Autowired
  private MockMvc mockMvc;

  @MockitoBean
  private AdRewardSessionService sessionService;
  @MockitoBean
  private SsvCallbackVerifier verifier;
  @MockitoBean
  private AdRewardGrantService grantService;
  @MockitoBean
  private MigrationLock migrationLock;
  @MockitoBean
  private AdSsvRelayService adSsvRelayService;

  // SecurityConfig 생성자가 요구하는 빈들
  @MockitoBean(name = "memberUserDetailsService")
  private UserDetailsService memberUserDetailsService;
  @MockitoBean(name = "adminUserDetailsService")
  private UserDetailsService adminUserDetailsService;
  @MockitoBean
  private JwtProvider jwtProvider;
  @MockitoBean
  private TokenAccessValidator tokenAccessValidator;
  @MockitoBean
  private LinkAccessValidator linkAccessValidator;
  @MockitoBean
  private SystemConfigService systemConfigService;

  @MockitoBean
  private SharedStateStore sharedStateStore;
  @MockitoBean
  private JpaMetamodelMappingContext jpaMetamodelMappingContext;

  @Test
  @DisplayName("서명이 틀리면 400 이고 지급 서비스는 한 번도 불리지 않는다")
  void ssv_invalidSignature_returns400AndNeverGrants() throws Exception {
    when(verifier.verify(any())).thenThrow(new SsvInvalidException("서명이 맞지 않다"));

    mockMvc.perform(get("/api/ads/ssv?custom_data=nonce-1&signature=bad&key_id=1"))
      .andExpect(status().isBadRequest());

    verify(grantService, never()).grant(any());
  }
}
