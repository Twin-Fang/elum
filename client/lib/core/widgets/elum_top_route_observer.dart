import 'package:flutter/widgets.dart';

/// 루트 내비게이터의 맨 위 라우트 관찰자: 토스트가 시트·팝업 위 층에 떠야 하는지 판단하는 근거
/// 맨 위가 바뀔 때마다 기록 (pop 직후에도 바로 반영) > 앱의 라우터가 observers 에 한 번 붙임
class ElumTopRouteObserver extends NavigatorObserver {
  // 가장 최근에 맨 위가 바뀐 관찰자 (라우터를 새로 만들면 새 관찰자가 이어받음)
  static ElumTopRouteObserver? _latest;

  Route<dynamic>? _topRoute;

  /// 시트·팝업(PopupRoute)이 맨 위인가: 이때 칸·화면의 알림 자리(Scaffold)는 그 뒤에 가려진다
  static bool get isPopupRouteOnTop => _latest?._topRoute is PopupRoute<dynamic>;

  /// 루트 내비게이터의 오버레이 (시트·팝업보다 위 층), 없으면 null
  static OverlayState? get rootOverlay => _latest?.navigator?.overlay;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _topRoute = topRoute;
    _latest = this;
  }
}
