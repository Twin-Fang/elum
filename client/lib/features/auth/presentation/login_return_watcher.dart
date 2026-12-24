import 'dart:async';

import 'package:flutter/widgets.dart';

/// 다른 앱에 갔다가 돌아온 뒤 [gracePeriod] 안에 SDK 결과가 없으면 알림 (#1779)
///
/// iOS 카카오톡은 로그인하지 않고 돌아오면 결과가 오지 않음
class LoginReturnWatcher {
  LoginReturnWatcher({required VoidCallback onReturnedWithoutResult, this.gracePeriod = const Duration(seconds: 3)}) {
    _listener = AppLifecycleListener(
      // 시스템 로그인 시트·기기 인증은 inactive 까지만 감: 앱을 실제로 벗어난 경우만
      onHide: () => _hasLeftApp = true,
      onResume: () {
        if (!_hasLeftApp) return;
        _timer?.cancel();
        _timer = Timer(gracePeriod, onReturnedWithoutResult);
      },
    );
  }

  final Duration gracePeriod;
  late final AppLifecycleListener _listener;
  Timer? _timer;
  bool _hasLeftApp = false;
  bool _isDisposed = false;

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _timer?.cancel();
    _listener.dispose();
  }
}
