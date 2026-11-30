import 'package:flutter/widgets.dart';

import '../../../../core/network/app_failure.dart';
import '../../../../core/widgets/elum_state_icon.dart';
import '../../../../core/widgets/elum_toast.dart';

/// 이룸이 화면 실패 알림: 붉은 팝업 대신 중립 토스트 한 줄 + 에러 코드 (겁주지 않음, 제보 추적은 유지)
/// 앱이 스스로 끊은 요청은 띄우지 않음 (showFailure 와 같은 기준)
void showElumiFailureNotice(
  BuildContext context,
  Object? error, {
  required String fallback,
  required String fallbackCode,
}) {
  final failure = AppFailure.of(error);
  if (failure.isSilent) return;
  // 문장 끝에 코드: `소리를 재생하지 못했어요 (E-TTS)`
  showElumToast(
    context,
    '${failure.messageOr(fallback)} (${failure.badgeOr(fallbackCode)})',
    // 이룸이 화면은 산호 실패 대신 라벤더 안내 (겁주지 않음, #1531 A8)
    state: ElumStateKind.info,
  );
}
