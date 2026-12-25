import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import '../layout/layout_context_ext.dart';
import '../text/keep_words.dart';
import '../theme/theme_context_ext.dart';
import 'app_pressable.dart';
import 'elum_overlay_toast.dart';
import 'elum_shell_toast_scope.dart';
import 'elum_state_icon.dart';
import 'elum_top_route_observer.dart';
import 'min_tap_target.dart';

/// 저장·변경 뒤 토스트 (앱 토스트는 모두 여기): 판 색·글자·모서리는 테마, 안쪽 배치만 여기
/// 앞 그림: [picture] > 평면 상태 판 [state] (해낸 일 성공 민트 체크, 못 한 일 실패, 알림만 안내 · #1551)
/// [state] 필수: 기본값이 있으면 실패·안내 문장에 성공 체크가 붙음 (#1562, #1599)
/// [actionLabel] + [onAction] 을 함께 주면 문구 옆 누르는 글자 (`보러 가기` 등, 문구와 같은 크기)
void showElumToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  Widget? picture,
  required ElumStateKind state,
}) => showElumToastOn(
  ScaffoldMessenger.maybeOf(context),
  message,
  actionLabel: actionLabel,
  onAction: onAction,
  picture: picture,
  state: state,
);

/// 화면을 옮기기 전에 잡아 둔 [messenger] 로 띄운다 — 옮긴 뒤에는 앞 화면의 context 가 없다.
/// 앱 루트 자리를 잡아 뒀는데 돌아온 곳이 하단 바 틀이면 칸 자리로 돌려 바·떠 있는 버튼 위에 띄운다
void showElumToastOn(
  ScaffoldMessengerState? requestedMessenger,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  Widget? picture,
  required ElumStateKind state,
}) {
  if (requestedMessenger == null) {
    // 알림 하나 못 띄웠다고 동작을 멈출 일은 아니다. 대신 흔적은 남긴다.
    debugPrint('[화면] 토스트를 띄울 자리가 없어 건너뜀: $message');
    return;
  }
  void showToastNow() => _showToastOnResolvedPlace(
    requestedMessenger,
    message,
    actionLabel: actionLabel,
    onAction: onAction,
    picture: picture,
    state: state,
  );
  // 시트가 맨 위면 자리 판단을 한 박자 미룸: `토스트 > 닫기` 순서로 부르면 닫힌 뒤 화면 기준으로 (#1602)
  if (ElumTopRouteObserver.isPopupRouteOnTop) {
    scheduleMicrotask(showToastNow);
    return;
  }
  showToastNow();
}

/// 띄울 자리 확정 > 띄움: 시트·팝업이 맨 위 > 맨 위 층, 그 외 > 칸·화면 알림 자리
void _showToastOnResolvedPlace(
  ScaffoldMessengerState requestedMessenger,
  String message, {
  required String? actionLabel,
  required VoidCallback? onAction,
  required Widget? picture,
  required ElumStateKind state,
}) {
  if (!requestedMessenger.mounted) {
    debugPrint('[화면] 토스트 자리가 사라져 건너뜀: $message');
    return;
  }
  // 시트·팝업이 맨 위면 칸·화면 알림 자리가 그 뒤에 가려진다 > 맨 위 층에 띄움 (#1602)
  final rootOverlay = ElumTopRouteObserver.rootOverlay;
  if (ElumTopRouteObserver.isPopupRouteOnTop && rootOverlay != null) {
    requestedMessenger.hideCurrentSnackBar();
    ElumOverlayToast.show(
      rootOverlay,
      _buildToastSnackBar(
        layoutContext: rootOverlay.context,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        picture: picture,
        state: state,
        onActionPressed: ElumOverlayToast.dismiss,
        // 오버레이 판은 밀어서 치우면 Dismissible 이 트리에 남아 오류 > 밀기 끔 (시간 지나면 사라짐)
        isSwipeDismissible: false,
      ),
    );
    return;
  }
  ElumOverlayToast.dismiss();
  // 띄울 자리 확정 (루트 자리에 남은 앞 토스트는 하단 바 위에 겹쳐 남으므로 함께 지움)
  final messenger = resolveToastMessenger(requestedMessenger);
  if (!identical(messenger, requestedMessenger)) {
    requestedMessenger.hideCurrentSnackBar();
  }
  // 앞 알림을 지운다. 그대로 두면 연달아 누를 때 4초씩 줄 서서 뒤늦게 뜬다.
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      _buildToastSnackBar(
        layoutContext: messenger.context,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        picture: picture,
        state: state,
        onActionPressed: messenger.hideCurrentSnackBar,
        isSwipeDismissible: true,
      ),
    );
}

/// 토스트 판 1장 (칸 알림 자리·맨 위 층 공통): 그림 + 문구 (+ 누르는 글자), 떠 있는 시간
SnackBar _buildToastSnackBar({
  required BuildContext layoutContext,
  required String message,
  required String? actionLabel,
  required VoidCallback? onAction,
  required Widget? picture,
  required ElumStateKind state,
  required VoidCallback onActionPressed,
  required bool isSwipeDismissible,
}) {
  // 큰 화면(태블릿)에서는 전폭으로 늘리지 않고 폭 상한으로 가운데에 둔다. 폰은 지금 그대로
  final metrics = layoutContext.layoutMetrics;
  final maxWidth = metrics.isScaleOverridden
      ? metrics.layout.sheetMaxWidth * metrics.scale
      : null;
  final hasAction = actionLabel != null && onAction != null;
  return SnackBar(
    content: _ToastContent(
      leading: picture == null
          ? ElumStateIcon.tile(kind: state, isPoppingIn: true)
          : _ToastPicture(picture: picture),
      message: message,
      // 누르는 글자: 문구와 같은 크기 (SnackBarAction 은 버튼 글꼴 22 굵게라 시끄러움)
      action: hasAction
          ? _ToastAction(
              label: actionLabel,
              onTap: () {
                onActionPressed();
                onAction();
              },
            )
          : null,
    ),
    width: maxWidth,
    dismissDirection: isSwipeDismissible ? null : DismissDirection.none,
    // 액션이 있으면 Flutter 가 기본으로 안 사라지게(persist) 두므로 끄고, 누를 시간만 조금 더 준다
    persist: hasAction ? false : null,
    duration: hasAction ? _actionToastDuration : _plainToastDuration,
  );
}

// 토스트가 떠 있는 시간: 액션 없음은 Flutter 기본값 그대로, 액션 있음은 누를 시간을 더 준다
const _plainToastDuration = Duration(seconds: 4);
const _actionToastDuration = Duration(seconds: 6);

/// 앞 그림 + 문구 한 줄 (+ 누르는 글자): 문구는 남는 폭 안에서 두 줄까지, 그림과 세로 가운데 맞춤
class _ToastContent extends StatelessWidget {
  const _ToastContent({required this.leading, required this.message, this.action});

  final Widget leading;
  final String message;

  /// 오른쪽 끝 누르는 글자. null 이면 자리 없음
  final Widget? action;

  // 그림 > 문구 10
  static const _leadingToMessage = 10.0;
  static const _messageMaxLines = 2;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leading,
        SizedBox(width: _leadingToMessage.w),
        Expanded(
          child: Text(
            // 어절 중간에서 꺾이지 않게 (`주세 / 요`), 낭독기에는 원문
            keepWords(message, locale: context.appLocale),
            semanticsLabel: message,
            maxLines: _messageMaxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        ?action,
      ],
    );
  }
}

/// 토스트 오른쪽 누르는 글자 (`보러 가기`): 문구와 같은 크기 · 차분한 강조색 · 누름 영역 최소 44
class _ToastAction extends StatelessWidget {
  const _ToastAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  // 문구 > 누르는 글자 12
  static const _messageToAction = 12.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: _messageToAction.w),
      child: AppPressable(
        onTap: onTap,
        semanticLabel: label,
        child: MinTapTarget(
          child: Text(
            label,
            maxLines: 1,
            // 크기·줄 높이는 문구(테마)와 같게, 색만 강조
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: context.colors.toastAction,
            ),
          ),
        ),
      ),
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
