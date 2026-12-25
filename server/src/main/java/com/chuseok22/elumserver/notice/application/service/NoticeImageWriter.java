package com.chuseok22.elumserver.notice.application.service;

import com.chuseok22.elumserver.common.infrastructure.exception.CustomException;
import com.chuseok22.elumserver.common.infrastructure.exception.ErrorCode;
import com.chuseok22.elumserver.notice.core.NoticeImageType;
import com.chuseok22.elumserver.notice.infrastructure.storage.NoticeImageStorage;
import java.io.IOException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;

/** 공지 이미지 파일 쓰기: 검사 > 저장(되돌려지면 지움) > 옛 그림은 커밋 뒤 삭제 */
@Slf4j
class NoticeImageWriter {

  private final NoticeImageStorage noticeImageStorage;

  NoticeImageWriter(NoticeImageStorage noticeImageStorage) {
    this.noticeImageStorage = noticeImageStorage;
  }

  record PreparedImage(byte[] bytes, NoticeImageType type) {

  }

  /**
   * 올린 파일을 검사한다. 쓰기 전에 부른다. 파일 칸을 비워 보내면(빈 파일) 이미지가 없는 것이다.
   *
   * <p>크기는 <b>바이트를 읽기 전에</b> 본다. 서버 전체 업로드 한도는 200MB 라 큰 파일을 통째로
   * 메모리에 올린 뒤 거절하면 그 사이 서버가 버거워진다.
   */
  PreparedImage prepareImage(MultipartFile image) {
    if (image == null || image.isEmpty()) {
      return null;
    }
    if (image.getSize() > NoticeService.IMAGE_MAX_BYTES) {
      throw new CustomException(ErrorCode.NOTICE_IMAGE_TOO_LARGE);
    }
    byte[] bytes;
    try {
      bytes = image.getBytes();
    } catch (IOException e) {
      log.warn("[notice] image read failed : name={}", image.getOriginalFilename(), e);
      throw new CustomException(ErrorCode.NOTICE_IMAGE_INVALID_TYPE);
    }
    NoticeImageType type = NoticeImageType.detect(bytes)
      .orElseThrow(() -> new CustomException(ErrorCode.NOTICE_IMAGE_INVALID_TYPE));
    return new PreparedImage(bytes, type);
  }

  /**
   * 새 그림을 쓴다. 트랜잭션이 되돌려지면 방금 쓴 파일을 지운다 — 아무도 가리키지 않는 파일이
   * 쌓이지 않게.
   */
  String storeImage(String noticeId, PreparedImage prepared) {
    String key = noticeImageStorage.save(noticeId, prepared.bytes(), prepared.type());
    if (TransactionSynchronizationManager.isSynchronizationActive()) {
      TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
        @Override
        public void afterCompletion(int status) {
          if (status == STATUS_ROLLED_BACK) {
            noticeImageStorage.delete(key);
          }
        }
      });
    }
    return key;
  }

  /**
   * 옛 그림은 <b>커밋된 뒤에</b> 지운다. 먼저 지웠는데 트랜잭션이 되돌려지면 DB 는 옛 열쇠를
   * 가리키는데 파일이 없어 그림이 깨진다. 트랜잭션 밖(단위 테스트)에서는 바로 지운다.
   */
  void deleteImageAfterCommit(String key) {
    if (key == null) {
      return;
    }
    if (TransactionSynchronizationManager.isSynchronizationActive()) {
      TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
        @Override
        public void afterCommit() {
          noticeImageStorage.delete(key);
        }
      });
      return;
    }
    noticeImageStorage.delete(key);
  }
}
