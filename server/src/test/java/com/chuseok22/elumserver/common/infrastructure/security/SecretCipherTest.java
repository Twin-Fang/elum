package com.chuseok22.elumserver.common.infrastructure.security;

import static org.assertj.core.api.Assertions.assertThat;

import com.chuseok22.elumserver.common.infrastructure.properties.SecretProperties;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class SecretCipherTest {

  private static final String API_KEY = "sk-proj-abcdefghijklmnopqrstuvwxyz0123456789";

  private SecretCipher cipher(String masterKey) {
    return new SecretCipher(new SecretProperties(masterKey));
  }

  @Test
  @DisplayName("값이 손상되면 조용히 통과하지 않고 실패한다 — 변조를 잡는다")
  void tamperedCiphertext_fails() {
    SecretCipher cipher = cipher("master-key");
    String encrypted = cipher.encrypt(API_KEY);

    // 마지막 글자를 바꿔 태그를 깨뜨린다
    char last = encrypted.charAt(encrypted.length() - 1);
    String tampered = encrypted.substring(0, encrypted.length() - 1) + (last == 'A' ? 'B' : 'A');

    assertThat(cipher.decrypt(tampered)).isNull();
  }
}
