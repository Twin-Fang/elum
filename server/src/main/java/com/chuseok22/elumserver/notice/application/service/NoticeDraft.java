package com.chuseok22.elumserver.notice.application.service;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.locale.AppLocale;
import com.chuseok22.elumserver.notice.application.dto.request.NoticeInput;
import com.chuseok22.elumserver.notice.core.NoticeEmphasis;
import com.chuseok22.elumserver.notice.core.NoticePlatform;
import com.chuseok22.elumserver.notice.core.NoticeTargetCountries;
import com.chuseok22.elumserver.notice.infrastructure.entity.AppNotice;
import java.net.URI;
import java.net.URISyntaxException;
import java.time.LocalDateTime;
import java.time.format.DateTimeParseException;

/** 검증을 통과한, 다듬은 값. 이것만 엔티티에 들어간다. */
record NoticeDraft(
    String title, String body, String buttonLabel, String buttonUrl, NoticePlatform platform,
    AppLocale locale, String targetCountries, int priority, LocalDateTime startsAt, LocalDateTime endsAt,
    boolean enabled
) {

  private static final String HTTPS_PREFIX = "https://";

  void applyTo(AppNotice notice) {
    notice.setTitle(title);
    notice.setBody(body);
    notice.setButtonLabel(buttonLabel);
    notice.setButtonUrl(buttonUrl);
    notice.setPlatform(platform);
    notice.setLocale(locale);
    notice.setTargetCountries(targetCountries);
    notice.setPriority(priority);
    notice.setStartsAt(startsAt);
    notice.setEndsAt(endsAt);
    notice.setEnabled(enabled);
  }

  static NoticeDraft validate(NoticeInput input) {
    // 제목은 한 줄 칸이지만 요청을 직접 보내면 줄바꿈이 들어올 수 있다. 앱 제목 줄이 깨지지 않게 편다.
    String title = trim(input.title()).replaceAll("[\\r\\n]+", " ");
    // 공백만, 표기만(****) 있는 제목은 저장하면 앱에 빈 제목이 뜬다. 브라우저 required 는 공백을 통과시킨다.
    if (NoticeEmphasis.visibleText(title).isBlank()) {
      throw new CustomException(ErrorCode.NOTICE_TITLE_BLANK);
    }
    if (title.length() > AppNotice.TITLE_MAX_LENGTH) {
      throw new CustomException(ErrorCode.NOTICE_TITLE_TOO_LONG);
    }
    if (!NoticeEmphasis.isPaired(title)) {
      throw new CustomException(ErrorCode.NOTICE_TITLE_EMPHASIS_UNPAIRED);
    }

    // 브라우저 textarea 는 줄바꿈을 CRLF 로 보낸다. LF 로 맞춰야 앱에 CR 이 섞이지 않고,
    // 글자 수도 줄마다 1자씩 부풀지 않는다.
    String body = trim(input.body() == null ? null : input.body().replace("\r\n", "\n"));
    if (body.isEmpty()) {
      throw new CustomException(ErrorCode.NOTICE_BODY_BLANK);
    }
    if (body.length() > AppNotice.BODY_MAX_LENGTH) {
      throw new CustomException(ErrorCode.NOTICE_BODY_TOO_LONG);
    }

    String buttonLabel = trim(input.buttonLabel());
    String buttonUrl = trim(input.buttonUrl());
    if (buttonLabel.isEmpty() != buttonUrl.isEmpty()) {
      throw new CustomException(ErrorCode.NOTICE_BUTTON_INCOMPLETE);
    }
    if (buttonLabel.length() > AppNotice.BUTTON_LABEL_MAX_LENGTH) {
      throw new CustomException(ErrorCode.NOTICE_BUTTON_LABEL_TOO_LONG);
    }
    if (!buttonUrl.isEmpty() && !isHttpsUrl(buttonUrl)) {
      throw new CustomException(ErrorCode.NOTICE_BUTTON_URL_INVALID);
    }

    NoticePlatform platform = NoticePlatform.parse(input.platform());
    AppLocale locale = parseLocale(input.locale());
    String targetCountries = NoticeTargetCountries.normalize(input.targetCountries()).orElse(null);
    int priority = parsePriority(input.priority());
    LocalDateTime startsAt = parseDateTime(input.startsAt());
    if (startsAt == null) {
      throw new CustomException(ErrorCode.NOTICE_PERIOD_INVALID);
    }
    LocalDateTime endsAt = parseDateTime(input.endsAt());
    if (endsAt != null && !startsAt.isBefore(endsAt)) {
      throw new CustomException(ErrorCode.NOTICE_PERIOD_INVALID);
    }

    return new NoticeDraft(title, body, emptyToNull(buttonLabel), emptyToNull(buttonUrl), platform,
      locale, targetCountries, priority, startsAt, endsAt, input.enabled());
  }

  /**
   * {@code https://} 로 시작하고 호스트가 있는 주소만. 앱은 이 링크를 외부 브라우저로 여는데,
   * {@code http} 나 {@code javascript:} 가 섞이면 보호자를 엉뚱한 곳으로 보낼 수 있다.
   * 앱도 같은 접두어로 한 번 더 거른다 — 대문자 {@code HTTPS://} 를 받으면 앱 쪽 검사와 어긋난다.
   */
  private static boolean isHttpsUrl(String url) {
    if (!url.startsWith(HTTPS_PREFIX) || url.length() > AppNotice.BUTTON_URL_MAX_LENGTH
      || url.chars().anyMatch(Character::isWhitespace)) {
      return false;
    }
    try {
      String host = new URI(url).getHost();
      return host != null && !host.isBlank();
    } catch (URISyntaxException e) {
      return false;
    }
  }

  /** 비었으면 ko, 코드는 소문자 정확 일치만. 모르는 값은 거부한다 — ko 로 바꾸면 영어 공지가 한국어 보호자에게 샌다. */
  private static AppLocale parseLocale(String raw) {
    String value = trim(raw);
    if (value.isEmpty()) {
      return AppLocale.KO;
    }
    try {
      return AppLocale.fromCode(value);
    } catch (IllegalArgumentException e) {
      throw new CustomException(ErrorCode.NOTICE_LOCALE_INVALID);
    }
  }

  private static int parsePriority(String raw) {
    String value = trim(raw);
    if (value.isEmpty()) {
      return 0;
    }
    try {
      return Integer.parseInt(value);
    } catch (NumberFormatException e) {
      throw new CustomException(ErrorCode.NOTICE_PRIORITY_INVALID);
    }
  }

  /** 비었으면 null. 읽을 수 없으면 거부한다 — 틀린 종료일을 "끝없음"으로 바꾸면 공지가 영영 남는다. */
  private static LocalDateTime parseDateTime(String raw) {
    String value = trim(raw);
    if (value.isEmpty()) {
      return null;
    }
    try {
      return LocalDateTime.parse(value);
    } catch (DateTimeParseException e) {
      throw new CustomException(ErrorCode.NOTICE_PERIOD_INVALID);
    }
  }

  private static String trim(String value) {
    return value == null ? "" : value.strip();
  }

  private static String emptyToNull(String value) {
    return value.isEmpty() ? null : value;
  }
}
