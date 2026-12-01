import 'dart:async';

import 'package:flutter/services.dart';

// 보호자 화면 햅틱 단일 진입점 (이룸이 화면은 스위치를 따르는 child_haptics.dart)
// 세기 3단계: 선택 클릭 < 가벼운 한 번 < 중간 한 번

/// 보호자 화면 누름 햅틱 (가벼운 선택 한 번): 안내 창·시트 버튼 · 홈 안내 카드 · 칸 고름 · 자리 안착
void playTapHaptic() => unawaited(HapticFeedback.selectionClick());

/// 누름 동작에 햅틱을 붙임 (null 이면 꺼진 버튼 그대로 null)
VoidCallback? withTapHaptic(VoidCallback? onTap) {
  if (onTap == null) return null;
  return () {
    playTapHaptic();
    onTap();
  };
}

/// 가벼운 한 번: 밀어서 열림 · 묶을 대상에 걸림 · 틀림 흔들림
void playLightHaptic() => unawaited(HapticFeedback.lightImpact());

/// 중간 한 번: 길게 눌러 들어 올림 (순서 바꾸기 · 묶기 시작)
void playMediumHaptic() => unawaited(HapticFeedback.mediumImpact());

/// 보상 축하 햅틱 (중간 세기 한 번): AppCelebration 등장 순간
void playCelebrationHaptic() => playMediumHaptic();

/// 동작 끝 햅틱 (가벼운 한 번): 보낸 뒤 성공 토스트처럼 사용자가 시킨 일이 끝난 순간만
void playSuccessHaptic() => playLightHaptic();
