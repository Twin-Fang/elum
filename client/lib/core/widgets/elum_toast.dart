import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../layout/layout_context_ext.dart';
import 'elum_state_icon.dart';

/// 저장·변경 뒤 토스트 (앱 토스트는 모두 여기): 판 색·글자·모서리는 테마, 안쪽 배치만 여기
/// 앞 그림: [picture] > 3D 상태 아이콘 [state] (기본 성공, 못 한 일 실패, 알림만 안내 · #1551)
/// [actionLabel] + [onAction] 을 함께 주면 문구 옆 누르는 글자 (`보러 가기` 등)
void showElumToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  Widget? picture,
  ElumStateKind state = ElumStateKind.success,
}) => showElumToastOn(
  ScaffoldMessenger.maybeOf(context),
  message,
  actionLabel: actionLabel,
  onAction: onAction,
  picture: picture,
  state: state,
);

/// 화면을 옮기기 전에 잡아 둔 [messenger] 로 띄운다 — 옮긴 뒤에는 앞 화면의 context 가 없다.
void showElumToastOn(
  ScaffoldMessengerState? messenger,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  Widget? picture,
  ElumStateKind state = ElumStateKind.success,
}) {
  if (messenger == null) {
    // 알림 하나 못 띄웠다고 동작을 멈출 일은 아니다. 대신 흔적은 남긴다.
    debugPrint('[화면] 토스트를 띄울 자리가 없어 건너뜀: $message');
    return;
  }
  // 앞 알림을 지운다. 그대로 두면 연달아 누를 때 4초씩 줄 서서 뒤늦게 뜬다.
  // 큰 화면(태블릿)에서는 전폭으로 늘리지 않고 폭 상한으로 가운데에 둔다. 폰은 지금 그대로
  final metrics = messenger.context.layoutMetrics;
  final maxWidth = metrics.isScaleOverridden
      ? metrics.layout.sheetMaxWidth * metrics.scale
      : null;
  final hasAction = actionLabel != null && onAction != null;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: _ToastContent(
          leading: picture == null
              ? ElumStateIcon(kind: state, isPoppingIn: true)
              : _ToastPicture(picture: picture),
          message: message,
        ),
        // 아이콘 쪽 왼 여백을 줄여 아이콘이 판 모서리 곡선 안에 맞게 (위아래는 글 두 줄도 숨 쉬게)
        padding: EdgeInsets.fromLTRB(_toastPaddingStart.w, _toastPaddingVertical.h, _toastPaddingEnd.w, _toastPaddingVertical.h),
        width: maxWidth,
        // 액션이 있으면 Flutter 가 기본으로 안 사라지게(persist) 두므로 끄고, 누를 시간만 조금 더 준다
        persist: hasAction ? false : null,
        duration: hasAction ? _actionToastDuration : _plainToastDuration,
        action: hasAction
            ? SnackBarAction(label: actionLabel, onPressed: onAction)
            : null,
      ),
    );
}

// 토스트가 떠 있는 시간: 액션 없음은 Flutter 기본값 그대로, 액션 있음은 누를 시간을 더 준다
const _plainToastDuration = Duration(seconds: 4);
const _actionToastDuration = Duration(seconds: 6);

// 판 안쪽 여백: 왼 12 (아이콘) · 오른 16 (글, 액션) · 위아래 12
const _toastPaddingStart = 12.0;
const _toastPaddingEnd = 16.0;
const _toastPaddingVertical = 12.0;

/// 앞 그림 + 문구 한 줄: 문구는 남는 폭 안에서 두 줄까지, 그림과 세로 가운데 맞춤
class _ToastContent extends StatelessWidget {
  const _ToastContent({required this.leading, required this.message});

  final Widget leading;
  final String message;

  // 그림 > 문구 12
  static const _leadingToMessage = 12.0;
  static const _messageMaxLines = 2;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leading,
        SizedBox(width: _leadingToMessage.w),
        Expanded(
          child: Text(
            message,
            maxLines: _messageMaxLines,
            overflow: TextOverflow.ellipsis,
            // 굵기만 한 단계 올림 (색, 크기, 줄 높이는 테마)
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// 부르는 쪽이 준 그림: 정사각 썸네일 38 · 모서리 10
class _ToastPicture extends StatelessWidget {
  const _ToastPicture({required this.picture});

  final Widget picture;

  static const _pictureSize = 38.0;
  static const _pictureRadius = 10.0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_pictureRadius.r),
      child: SizedBox(width: _pictureSize.w, height: _pictureSize.w, child: picture),
    );
  }
}
