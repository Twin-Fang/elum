import 'package:flutter/widgets.dart';

/// 입력 묶음 키보드 따라 올리기: 안쪽 칸 포커스 or 키보드 높이 바뀜 > 묶음 전체를 스크롤 칸 안으로 (#1567)
/// Flutter 기본은 커서 줄만 보이게 올려 칸 테두리, 칸 안 알약, 아래 안내가 하단 버튼 띠 밑에서 잘림
/// 스크롤 칸 밖이거나 묶음이 스크롤 칸보다 크면 아무것도 안 함 (커서 따라가기는 Flutter 기본에 맡김)
class KeepVisibleWhileTyping extends StatefulWidget {
  const KeepVisibleWhileTyping({super.key, required this.child});

  final Widget child;

  @override
  State<KeepVisibleWhileTyping> createState() => _KeepVisibleWhileTypingState();
}

class _KeepVisibleWhileTypingState extends State<KeepVisibleWhileTyping> {
  bool _hasFocusInside = false;
  double _lastKeyboardHeight = 0;
  bool _isScrollScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 키보드가 올라오는 동안 프레임마다 바뀜 > 매번 바로 맞춤 (키보드와 함께 올라감)
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    if (keyboardHeight == _lastKeyboardHeight) return;
    _lastKeyboardHeight = keyboardHeight;
    if (_hasFocusInside) _scheduleScrollIntoView();
  }

  void _onFocusChange(bool hasFocus) {
    _hasFocusInside = hasFocus;
    if (hasFocus) _scheduleScrollIntoView();
  }

  /// 다음 프레임(배치 끝난 뒤) 1회: 묶음 아래 끝이 스크롤 칸 아래 끝 안에 들게
  void _scheduleScrollIntoView() {
    if (_isScrollScheduled) return;
    _isScrollScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isScrollScheduled = false;
      if (!mounted || !_hasFocusInside) return;
      if (!_canFitInViewport()) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  /// 스크롤 칸 안에 있고, 묶음 높이 <= 스크롤 칸 높이
  bool _canFitInViewport() {
    final position = Scrollable.maybeOf(context)?.position;
    final blockHeight = context.size?.height;
    if (position == null ||
        !position.hasViewportDimension ||
        blockHeight == null) {
      return false;
    }
    return blockHeight <= position.viewportDimension;
  }

  @override
  Widget build(BuildContext context) => Focus(
    // 포커스를 받지 않고 안쪽 칸의 포커스 변화만 듣는다
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: _onFocusChange,
    child: widget.child,
  );
}
