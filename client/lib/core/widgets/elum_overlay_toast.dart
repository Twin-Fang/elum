import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

/// 시트·팝업 위에 띄우는 토스트: 칸·화면의 알림 자리(Scaffold)는 시트 뒤에 그려져 가려지므로 맨 위 층(루트 오버레이)에 같은 알림 판을 그린다
/// 한 번에 하나 (새로 띄우면 앞 것을 바로 지움), 뜨고 [SnackBar.duration] 뒤에 흐려지며 사라짐
abstract final class ElumOverlayToast {
  static OverlayEntry? _currentEntry;

  /// [overlay] 맨 위에 [snackBar] 를 띄운다
  static void show(OverlayState overlay, SnackBar snackBar) {
    dismiss();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _OverlayToast(snackBar: snackBar, onClosed: () => _remove(entry)),
    );
    _currentEntry = entry;
    overlay.insert(entry);
  }

  /// 떠 있는 토스트를 바로 지운다 (없으면 아무 일 없음)
  static void dismiss() {
    final entry = _currentEntry;
    if (entry != null) _remove(entry);
  }

  // 맨 위 층 토스트가 피할 바닥 고정 영역 (시트 주 버튼 띠), 마지막 등록 = 맨 위 시트
  static final List<RenderBox? Function()> _avoidAreaFinders = [];

  /// 맨 위 시트 바닥 띠의 윗변 > 화면 아래 거리 (없거나 아직 안 그려졌으면 0)
  static double _avoidAreaHeight(double screenHeight) {
    for (final findAvoidArea in _avoidAreaFinders.reversed) {
      final box = findAvoidArea();
      if (box == null || !box.attached || !box.hasSize) continue;
      return math.max(0, screenHeight - box.localToGlobal(Offset.zero).dy);
    }
    return 0;
  }

  // 현재 것만 지운다 (이미 지운 것을 또 지우면 오버레이가 거부)
  static void _remove(OverlayEntry entry) {
    if (!identical(entry, _currentEntry)) return;
    _currentEntry = null;
    entry.remove();
    entry.dispose();
  }
}

/// 맨 아래 가운데 알림 판: 홈 표시줄·키보드 위, 나타남·사라짐은 [SnackBar] 가 그리는 그대로
class _OverlayToast extends StatefulWidget {
  const _OverlayToast({required this.snackBar, required this.onClosed});

  final SnackBar snackBar;

  /// 사라짐이 끝난 뒤 오버레이에서 지우라고 알림
  final VoidCallback onClosed;

  @override
  State<_OverlayToast> createState() => _OverlayToastState();
}

class _OverlayToastState extends State<_OverlayToast> with SingleTickerProviderStateMixin {
  // 0 = 숨김, 1 = 다 나타남 (SnackBar 가 이 값으로 투명도·높이를 그림)
  late final AnimationController _visibility = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
  );
  Timer? _autoCloseTimer;

  @override
  void initState() {
    super.initState();
    // 다 나타난 뒤부터 머무는 시간을 센다 (SnackBar 와 같은 규칙)
    _visibility.forward().then((_) {
      if (!mounted) return;
      _autoCloseTimer = Timer(widget.snackBar.duration, _close);
    });
  }

  Future<void> _close() async {
    await _visibility.reverse();
    if (mounted) widget.onClosed();
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    _visibility.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 바닥 여백 = 키보드 + 홈 표시줄, 시트 주 버튼 띠가 더 높으면 그 위 (주 버튼을 덮지 않게 · #1566)
    final keyboardAndHomeIndicator =
        MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom;
    final bottomInset = math.max(
      keyboardAndHomeIndicator,
      ElumOverlayToast._avoidAreaHeight(MediaQuery.sizeOf(context).height),
    );
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: widget.snackBar.withAnimation(_visibility),
      ),
    );
  }
}

/// 맨 위 층 토스트가 피할 바닥 고정 영역 표시 (시트 주 버튼 띠): 붙어 있는 동안만 등록
class ElumOverlayToastAvoidArea extends StatefulWidget {
  const ElumOverlayToastAvoidArea({super.key, required this.child});

  final Widget child;

  @override
  State<ElumOverlayToastAvoidArea> createState() => _ElumOverlayToastAvoidAreaState();
}

class _ElumOverlayToastAvoidAreaState extends State<ElumOverlayToastAvoidArea> {
  // 위치는 토스트를 띄울 때 잰다 (시트가 올라오는 중 잰 값은 틀림), 메서드 떼어 내기는 == 로 같아 remove 가 맞게 지움
  // 이 띠가 들어 있는 시트 라우트 (닫히는 중인 시트는 피할 자리에서 뺌)
  ModalRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  RenderBox? _findAvoidArea() {
    if (_route?.isActive == false) return null;
    final renderObject = context.findRenderObject();
    return renderObject is RenderBox ? renderObject : null;
  }

  @override
  void initState() {
    super.initState();
    ElumOverlayToast._avoidAreaFinders.add(_findAvoidArea);
  }

  @override
  void dispose() {
    ElumOverlayToast._avoidAreaFinders.remove(_findAvoidArea);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
