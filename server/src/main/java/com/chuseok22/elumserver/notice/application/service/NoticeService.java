package com.chuseok22.elumserver.notice.application.service;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.common.locale.AppLocale;
import com.chuseok22.elumserver.common.locale.CurrentLocale;
import com.chuseok22.elumserver.notice.application.dto.request.NoticeInput;
import com.chuseok22.elumserver.notice.application.dto.response.AppNoticeResponse;
import com.chuseok22.elumserver.notice.application.dto.response.AppNoticesResponse;
import com.chuseok22.elumserver.notice.core.NoticePlatform;
import com.chuseok22.elumserver.notice.core.NoticeStatus;
import com.chuseok22.elumserver.notice.infrastructure.entity.AppNotice;
import com.chuseok22.elumserver.notice.infrastructure.repository.AppNoticeRepository;
import com.chuseok22.elumserver.notice.infrastructure.storage.NoticeImageStorage;
import com.chuseok22.elumserver.notice.infrastructure.storage.NoticeImageStorage.ImageContent;
import com.chuseok22.elumserver.systemconfig.application.service.SystemConfigService;
import com.chuseok22.elumserver.systemconfig.core.ConfigKey;
import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.Comparator;
import java.util.List;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

/**
 * 보호자 홈 공지 팝업.
 *
 * <p>게시 판단(켜짐·기간·플랫폼·순서)은 여기서 한다. 관리자 목록 배지와 앱 API 가 같은 판단을 써야
 * 둘이 어긋나지 않는다. 저장 검증은 {@link NoticeDraft}, 이미지 파일은 {@link NoticeImageWriter}.
 */
@Service
@Transactional(readOnly = true)
public class NoticeService {

  /** 관리자가 한국 시각으로 적는다. 서버 JVM 시간대와 무관하게 이 시간대로 판단한다. */
  public static final ZoneId ZONE = ZoneId.of("Asia/Seoul");

  /** 한 팝업에 넣는 최대 장수 (N24). 넘기면 보호자가 슬라이드를 끝까지 넘기지 않는다. */
  public static final int MAX_SLIDES = 5;

  /** 이미지 한도. 앱이 홈에 들어올 때 받으므로 크면 팝업이 늦게 뜬다. */
  public static final long IMAGE_MAX_BYTES = 2L * 1024 * 1024;

  private static final int HIDE_DAYS_MIN = 1;
  private static final int HIDE_DAYS_MAX = 30;
  /// 관리자 검색에 기간이 없을 때 쿼리에 넣는 끝값 (null 바인딩 대신)
  private static final LocalDateTime UNBOUNDED_PERIOD_FROM = LocalDateTime.of(2000, 1, 1, 0, 0);
  private static final LocalDateTime UNBOUNDED_PERIOD_TO = LocalDateTime.of(9999, 1, 1, 0, 0);

  /** 슬라이드 순서 — 우선순위가 큰 것 먼저, 같으면 시작이 늦은 것 먼저. 마지막은 순서를 고정하려는 것이다. */
  static final Comparator<AppNotice> SLIDE_ORDER = Comparator
    .comparingInt(AppNotice::getPriority).reversed()
    .thenComparing(AppNotice::getStartsAt, Comparator.reverseOrder())
    .thenComparing(AppNotice::getId, Comparator.nullsLast(Comparator.naturalOrder()));

  private final AppNoticeRepository appNoticeRepository;
  private final SystemConfigService systemConfigService;
  private final NoticeImageStorage noticeImageStorage;
  private final NoticeImageWriter noticeImageWriter;
  private final Clock clock;

  @Autowired
  public NoticeService(
    AppNoticeRepository appNoticeRepository,
    SystemConfigService systemConfigService,
    NoticeImageStorage noticeImageStorage
  ) {
    this(appNoticeRepository, systemConfigService, noticeImageStorage, Clock.system(ZONE));
  }

  /** 테스트가 시계를 고정할 수 있게 둔다. */
  NoticeService(
    AppNoticeRepository appNoticeRepository,
    SystemConfigService systemConfigService,
    NoticeImageStorage noticeImageStorage,
    Clock clock
  ) {
    this.appNoticeRepository = appNoticeRepository;
    this.systemConfigService = systemConfigService;
    this.noticeImageStorage = noticeImageStorage;
    this.noticeImageWriter = new NoticeImageWriter(noticeImageStorage);
    this.clock = clock;
  }

  // ── 앱 ──────────────────────────────────────────────

  /** 서버 시계의 한국 시각. 시계가 어느 시간대로 만들어졌든 한국 시각으로 바꾼다. */
  public LocalDateTime now() {
    return LocalDateTime.ofInstant(clock.instant(), ZONE);
  }

  /**
   * 앱에 줄 공지. 게시 중이고 요청 언어와 같고 이 플랫폼·국가에 닿는 것을 순서대로 최대 5개.
   * 다른 나라 공지가 5장 자리를 차지하지 않게 자르기 전에 거른다.
   *
   * <p>그 언어 공지가 없으면 빈 목록이다 — 한국어 공지를 대신 보내지 않는다.
   *
   * @param region 요청 국가 ({@code CurrentRegion.get()}, 국가 미상이면 null)
   *
   * <p>숨김은 기기에 있으므로 서버는 거르지 않는다 — 앱이 숨긴 것을 빼고 남은 것을 보여준다.
   */
  public AppNoticesResponse publishedFor(String platform, String region) {
    NoticePlatform requested = NoticePlatform.parse(platform);
    AppLocale requestedLocale = CurrentLocale.get();
    List<AppNoticeResponse> notices = liveInSlideOrder().stream()
      .filter(notice -> notice.getLocale() == requestedLocale)
      .filter(notice -> notice.getPlatform().reaches(requested))
      .filter(notice -> notice.isVisibleInRegion(region))
      .limit(MAX_SLIDES)
      .map(AppNoticeResponse::from)
      .toList();
    return new AppNoticesResponse(hideDays(), notices);
  }

  /**
   * 지금 게시 중인 공지 전부(플랫폼 무관)를 슬라이드 순서로. 관리자 "전체 미리보기"가 이것을 받아
   * 플랫폼별로 걸러 보여준다 — 앱 API 와 같은 판단·같은 순서를 써야 미리보기가 앱과 같다.
   */
  public List<AppNotice> liveInSlideOrder() {
    LocalDateTime now = now();
    return appNoticeRepository.findAll().stream()
      .filter(notice -> notice.statusAt(now).isLive())
      .sorted(SLIDE_ORDER)
      .toList();
  }

  /**
   * 보지 않기 일수. 관리자 화면은 1~30 만 받지만 DB 를 손으로 고치면 벗어날 수 있다 —
   * 0 이면 숨겨도 바로 다시 뜨고, 너무 크면 사실상 영영 안 뜬다. 가까운 끝으로 맞춘다.
   */
  public int hideDays() {
    int configured = systemConfigService.getInt(ConfigKey.NOTICE_HIDE_DAYS);
    return Math.clamp(configured, HIDE_DAYS_MIN, HIDE_DAYS_MAX);
  }

  /**
   * 앱에 내보낼 이미지. <b>게시 중이 아니면 404</b> — 끝난 공지의 이미지를 주소만 알면 계속
   * 받아 갈 수 있으면 안 된다. 없는 공지와 게시 전 공지를 같은 404 로 돌려 존재를 흘리지 않는다.
   */
  public ImageContent liveImage(String id) {
    AppNotice notice = appNoticeRepository.findById(id)
      .filter(found -> found.statusAt(now()).isLive())
      .filter(found -> found.getImageKey() != null)
      .orElseThrow(() -> new CustomException(ErrorCode.NOTICE_IMAGE_NOT_FOUND));
    return noticeImageStorage.read(notice.getImageKey());
  }

  // ── 관리자 ──────────────────────────────────────────

  /**
   * 관리자 목록: 검색·플랫폼·기간은 쿼리, 상태는 statusAt(앱 API 와 같은 판단) + 정렬·페이지는 호출부 Pageable
   * 상태 필터가 있으면 조건에 맞는 공지를 전부 읽어 자바에서 거른 뒤 쪽을 자름 (공지는 손으로 올리는 몇십 건)
   */
  public Page<AppNotice> search(NoticeAdminSearch condition, Pageable pageable) {
    if (condition.status() == null) {
      return searchByQuery(condition, pageable);
    }
    LocalDateTime now = now();
    List<AppNotice> matched = searchByQuery(condition, Pageable.unpaged(pageable.getSort())).getContent().stream()
      .filter(notice -> notice.statusAt(now) == condition.status())
      .toList();
    int fromIndex = (int) Math.min(pageable.getOffset(), matched.size());
    int toIndex = Math.min(fromIndex + pageable.getPageSize(), matched.size());
    return new PageImpl<>(matched.subList(fromIndex, toIndex), pageable, matched.size());
  }

  // 조건 > 쿼리 파라미터: 없는 조건은 플래그 false·전체 플랫폼·끝값 (null 바인딩 타입 문제를 피함)
  private Page<AppNotice> searchByQuery(NoticeAdminSearch condition, Pageable pageable) {
    boolean hasKeyword = condition.likePattern() != null;
    List<NoticePlatform> platforms = condition.platform() == null
      ? List.of(NoticePlatform.values())
      : List.of(condition.platform());
    return appNoticeRepository.searchForAdmin(hasKeyword, hasKeyword ? condition.likePattern() : "", platforms,
      condition.periodFrom() == null ? UNBOUNDED_PERIOD_FROM : condition.periodFrom(),
      condition.periodToExclusive() == null ? UNBOUNDED_PERIOD_TO : condition.periodToExclusive(),
      pageable);
  }

  public NoticeStatus statusOf(AppNotice notice) {
    return notice.statusAt(now());
  }

  public AppNotice get(String id) {
    return appNoticeRepository.findById(id)
      .orElseThrow(() -> new CustomException(ErrorCode.NOTICE_NOT_FOUND));
  }

  /** 관리자 편집 화면 미리보기. 게시 전 공지의 이미지도 본다. */
  public ImageContent adminImage(String id) {
    AppNotice notice = get(id);
    if (notice.getImageKey() == null) {
      throw new CustomException(ErrorCode.NOTICE_IMAGE_NOT_FOUND);
    }
    return noticeImageStorage.read(notice.getImageKey());
  }

  /**
   * 새로 만든다. <b>모든 칸과 이미지를 먼저 검사하고</b> 그다음에 쓴다 — 이미지가 걸렸는데
   * 글만 저장되는 반쪽 공지가 생기지 않게.
   */
  @Transactional
  public AppNotice create(NoticeInput input, MultipartFile image, String adminId) {
    NoticeDraft draft = NoticeDraft.validate(input);
    NoticeImageWriter.PreparedImage prepared = noticeImageWriter.prepareImage(image);

    AppNotice notice = new AppNotice();
    draft.applyTo(notice);
    notice.setRevision(1);
    notice.setCreatedBy(actor(adminId));
    notice.setUpdatedBy(actor(adminId));
    // UUID 는 저장할 때 붙는다. 이미지 열쇠가 공지 아이디로 시작하므로 먼저 저장한다.
    AppNotice saved = appNoticeRepository.save(notice);
    if (prepared != null) {
      saved.setImageKey(noticeImageWriter.storeImage(saved.getId(), prepared));
    }
    return saved;
  }

  /**
   * 고친다.
   *
   * @param bumpRevision "다시 보이게" — 켜면 판이 올라 숨긴 사람에게도 다시 뜬다
   * @param removeImage  새 그림 없이 켜면 그림을 지운다. 새 그림이 있으면 새 그림이 이긴다
   */
  @Transactional
  public AppNotice update(
    String id, NoticeInput input, boolean bumpRevision, MultipartFile image, boolean removeImage,
    String adminId
  ) {
    AppNotice notice = get(id);
    NoticeDraft draft = NoticeDraft.validate(input);
    NoticeImageWriter.PreparedImage prepared = noticeImageWriter.prepareImage(image);

    draft.applyTo(notice);
    if (bumpRevision) {
      notice.setRevision(notice.getRevision() + 1);
      // 공지 안 읽음 판정 기준 (V46)
      notice.setRevisedAt(now());
    }
    notice.setUpdatedBy(actor(adminId));

    String oldKey = notice.getImageKey();
    if (prepared != null) {
      notice.setImageKey(noticeImageWriter.storeImage(notice.getId(), prepared));
      noticeImageWriter.deleteImageAfterCommit(oldKey);
    } else if (removeImage && oldKey != null) {
      notice.setImageKey(null);
      noticeImageWriter.deleteImageAfterCommit(oldKey);
    }
    return appNoticeRepository.save(notice);
  }

  @Transactional
  public AppNotice setEnabled(String id, boolean enabled, String adminId) {
    AppNotice notice = get(id);
    notice.setEnabled(enabled);
    notice.setUpdatedBy(actor(adminId));
    return appNoticeRepository.save(notice);
  }

  /** 지운다. 이미지 파일도 함께 지운다 (N17). */
  @Transactional
  public void delete(String id) {
    AppNotice notice = get(id);
    String imageKey = notice.getImageKey();
    appNoticeRepository.delete(notice);
    noticeImageWriter.deleteImageAfterCommit(imageKey);
  }

  // ── 도움 ────────────────────────────────────────────

  private static String actor(String adminId) {
    return adminId == null || adminId.isBlank() ? "알 수 없음" : adminId;
  }
}
