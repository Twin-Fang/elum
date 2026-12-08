import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../haptics/tap_haptics.dart';
import '../theme/app_motion.dart';

/// 눌림 반응 공통 위젯.
///
/// 버튼·카드·아이콘의 터치 피드백을 한 곳에서 통일한다. 위젯마다 제각각이면
/// 같은 앱인데 반응이 달라 보인다. (docs/motion.md)
///
/// **누를 때는 즉시 줄이고, 뗄 때만 물리적으로 복귀한다.**
/// 누르는 순간에도 애니메이션을 걸면 반응이 굼떠 보인다 — 토스가 "즉각 반응"을
/// 강조하는 이유다.
///
/// 동작 줄이기를 켠 사용자에게는 크기 변화 없이 누른 동안 옅어지기만 한다.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.scaleDown = scaleButton,
    this.behavior = HitTestBehavior.opaque,
    this.semanticLabel,
    this.hasTapHaptic = false,
  });

  final Widget child;

  /// null이면 비활성으로 보고 눌림 반응도 하지 않는다.
  /// 비활성 버튼이 반응하면 눌리는 줄 안다.
  final VoidCallback? onTap;

  final VoidCallback? onLongPress;

  /// 누를 때 줄어드는 비율. 면적이 넓을수록 덜 줄인다.
  final double scaleDown;

  final HitTestBehavior behavior;

  /// 화면 낭독기가 읽을 이름. **그림만 있는 버튼에 준다**.
  ///
  /// 주면 이 이름이 버튼의 전부가 된다 — 안의 그림·글자는 읽지 않는다.
  /// 별 배지처럼 안의 글자(`10`)만으로는 뜻이 안 통하는 자리도 이것으로 덮는다.
  /// 글자가 이미 뜻을 다 말하는 버튼(CTA 등)에는 주지 않는다. 안 주면 지금처럼
  /// 안의 글자가 이름이 된다.
  final String? semanticLabel;

  /// 누를 때 가벼운 선택 진동 한 번 ([playTapHaptic]). 버튼 부품(ElumButton · ElumDialogButton · ElumSecondaryButton)이 켬
  ///
  /// 이룸이 화면처럼 진동 스위치를 따르는 곳은 끄고 [onTap] 안에서 따로 울린다.
  final bool hasTapHaptic;

  /// 버튼 (CTA·FAB 등 전형적인 버튼)
  static const scaleButton = AppMotion.pressScale;

  /// 카드·리스트 아이템 (면적이 넓어 조금만 줄여도 충분하다)
  static const scaleCard = AppMotion.pressScaleCard;

  /// 아이콘 버튼 (뒤로가기 등 작은 터치 영역)
  static const scaleIcon = AppMotion.pressScaleIcon;

  /// 줄이지 않음 — 안쪽 그림이 눌림을 따로 보여 줄 때 (보호자 칸 아이콘 등)
  static const scaleNone = 1.0;

  /// 뗄 때 복귀 스프링. 안쪽 그림이 따로 눌림을 보여 줄 때도 같은 느낌으로 맞춘다.
  ///
  /// damping ratio = damping / (2 × √(mass × stiffness)) = 0.45
  /// 넘침 약 20%: 폭 가득 버튼 기준 3px 안팎으로 눈에 보이게 튕긴다.
  static const releaseSpring = SpringDescription(
    mass: 1,
    stiffness: 400,
    damping: 18,
  );

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );

  /// 동작 줄이기일 때 누른 상태 (크기 대신 옅게)
  bool _isDimmed = false;

  bool get _isEnabled => widget.onTap != null || widget.onLongPress != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (!_isEnabled) return;
    if (_isReducedMotion) {
      setState(() => _isDimmed = true);
      return;
    }
    // 애니메이션 없이 즉시 반영한다 — 이게 "즉각 반응"의 핵심이다
    _controller
      ..stop()
      ..value = widget.scaleDown;
  }

  void _releaseWithSpring() {
    // 누른 사이 꺼진 버튼(보내는 중)도 원래 모습으로
    if (_isDimmed) setState(() => _isDimmed = false);
    if (_isReducedMotion) return;
    _controller.animateWith(
      SpringSimulation(AppPressable.releaseSpring, _controller.value, 1, 0),
    );
  }

  /// 접근성 — 동작 줄이기. 움직임이 어지럼증을 유발하는 사용자가 있다.
  bool get _isReducedMotion => AppMotion.isReducedMotionOf(context);

  @override
  Widget build(BuildContext context) {
    final label = widget.semanticLabel;
    final pressable = GestureDetector(
      behavior: widget.behavior,
      onTapDown: _onTapDown,
      onTapUp: (_) => _releaseWithSpring(),
      // 밖으로 끌어내 취소해도 원래 크기로 돌아와야 한다
      onTapCancel: _releaseWithSpring,
      onTap: widget.hasTapHaptic ? withTapHaptic(widget.onTap) : widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _controller,
        // child를 밖에서 만들어 스케일이 바뀔 때마다 다시 빌드하지 않는다
        child: label == null ? widget.child : ExcludeSemantics(child: widget.child),
        builder: (context, child) => Transform.scale(
          scale: _controller.value,
          child: _isReducedMotion
              ? Opacity(opacity: _isDimmed ? AppMotion.pressedOpacityWhenReducedMotion : 1, child: child)
              : child,
        ),
      ),
    );
    if (label == null) return pressable;

    // 이름을 제스처 **바깥**에서 감싼다. 안쪽(그림)에 붙이면 이름 노드와 누르는
    // 노드가 갈라져, 실기기에서 이름 없는 버튼과 누를 수 없는 그림이 따로 잡힌다.
    // container 로 제 노드를 세워 아래 GestureDetector 의 탭 동작을 여기로 모은다.
    return Semantics(
      container: true,
      button: true,
      enabled: _isEnabled,
      label: label,
      child: pressable,
    );
  }
}
