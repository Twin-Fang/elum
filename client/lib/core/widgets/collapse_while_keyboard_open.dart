import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// 키보드가 열려 입력칸에 포커스가 있는 동안 접히는 칸: 높이와 투명도 > 0, 키보드가 내려가기 시작하면 바로 펼침 (동작 줄이기면 즉시)
/// 같은 자리에서 크기와 투명도만 바꿈 > 이웃 입력칸이 다시 만들어지지 않고, 접힌 동안 눌림, 포커스, 낭독에서 빠짐
class CollapseWhileKeyboardOpen extends StatefulWidget {
  const CollapseWhileKeyboardOpen({super.key, required this.child});

  final Widget child;

  @override
  State<CollapseWhileKeyboardOpen> createState() => _CollapseWhileKeyboardOpenState();
}

class _CollapseWhileKeyboardOpenState extends State<CollapseWhileKeyboardOpen>
    with SingleTickerProviderStateMixin {
  /// 펼침 정도: 1 펼침, 0 접힘
  late final AnimationController _expansionController;
  late final CurvedAnimation _expansion;

  /// 지금 향하고 있는 값 (키보드 높이가 프레임마다 바뀌어도 애니메이션을 다시 시작하지 않으려고 기억)
  double _targetExpansion = 1;
  double _keyboardHeight = 0;
  bool _isReducedMotion = false;
  bool _hasSynced = false;

  @override
  void initState() {
    super.initState();
    _expansionController = AnimationController(vsync: this, duration: AppMotion.normal, value: 1);
    _expansion = CurvedAnimation(parent: _expansionController, curve: AppMotion.standard);
    FocusManager.instance.addListener(_syncWithKeyboard);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    _isReducedMotion = AppMotion.isReducedMotionOf(context);
    _syncWithKeyboard();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_syncWithKeyboard);
    _expansion.dispose();
    _expansionController.dispose();
    super.dispose();
  }

  /// 입력칸에 포커스가 있는가
  bool get _hasTextFieldFocus =>
      FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() != null;

  /// 키보드 상태 > 접힘 값 (처음 한 번과 동작 줄이기는 애니메이션 없이 바로)
  /// 접는 조건: 키보드 높이 > 0 그리고 입력칸 포커스 (높이만 보면 키보드 종류를 바꿀 때 펼쳐지고, 포커스만 보면 하드웨어 키보드에서도 접힘)
  void _syncWithKeyboard() {
    final target = _keyboardHeight > 0 && _hasTextFieldFocus ? 0.0 : 1.0;
    final isFirstSync = !_hasSynced;
    _hasSynced = true;
    if (isFirstSync || _isReducedMotion) {
      _targetExpansion = target;
      _expansionController.value = target;
      return;
    }
    if (target == _targetExpansion) return;
    _targetExpansion = target;
    _expansionController.animateTo(target);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _expansion,
      // 모양은 늘 같고 켜짐 값만 바뀜 (child 는 그대로 이어짐)
      builder: (context, child) {
        final isHidden = _expansion.value < 1;
        // 위를 기준으로 높이만 줄임 (가로는 가운데: SizeTransition 은 가로를 왼쪽에 붙여 가운데 놓인 그림이 쏠림)
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _expansion.value,
            child: Opacity(
              opacity: _expansion.value,
              child: ExcludeFocus(
                excluding: isHidden,
                child: ExcludeSemantics(
                  excluding: isHidden,
                  child: IgnorePointer(ignoring: isHidden, child: child),
                ),
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
