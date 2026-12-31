import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 상태 표시줄(시계·배터리) 글자 밝기를 정하는 한 곳
/// 앱 최상단이 밝은 배경 값을 깔고, 어두운 배경 위젯만 뒤집음 (화면마다 따로 정하지 않음)
class AppStatusBar extends StatelessWidget {
  /// 밝은 배경: 검은 글자
  const AppStatusBar.onLightBackground({super.key, required this.child})
    : _iconBrightness = Brightness.dark;

  /// 어두운 배경: 흰 글자
  const AppStatusBar.onDarkBackground({super.key, required this.child})
    : _iconBrightness = Brightness.light;

  final Brightness _iconBrightness;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // 상태 표시줄만 지정 (아래 내비게이션 막대는 기기 값 그대로)
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        // Android 는 글자 밝기, iOS 는 배경 밝기를 받음
        statusBarIconBrightness: _iconBrightness,
        statusBarBrightness: _iconBrightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: child,
    );
  }
}
