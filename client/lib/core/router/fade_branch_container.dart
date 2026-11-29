import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// 칸(StatefulShellRoute 가지) 본문 담기: 고른 칸만 보이고, 칸을 옮기면 새 칸이 [AppMotion.normal] 동안 흐려지며 나타난다
///
/// 칸마다 화면 상태(스크롤 등)는 그대로 둔다 (가지를 한 번 만들면 버리지 않음, go_router 기본 IndexedStack 과 같음).
/// 안 보이는 칸은 [TickerMode] 로 멈춰 화면 밖 애니메이션이 돌지 않는다. 동작 줄이기면 바로 바꾼다.
class FadeBranchContainer extends StatefulWidget {
  const FadeBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  /// 지금 고른 칸
  final int currentIndex;

  /// 칸마다 내비게이터 (go_router 가 넘겨 준 순서 그대로)
  final List<Widget> children;

  @override
  State<FadeBranchContainer> createState() => _FadeBranchContainerState();
}

class _FadeBranchContainerState extends State<FadeBranchContainer>
    with SingleTickerProviderStateMixin {
  // 첫 칸은 화면 전환(fadePage)이 이미 흐려 보이므로 다 보인 상태(1)에서 시작
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AppMotion.normal,
    value: 1,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _fade,
    curve: AppMotion.entry,
  );

  @override
  void didUpdateWidget(FadeBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex == widget.currentIndex) return;
    // 칸 이동: 즉시 바꾸지 않고 새 칸을 흐려진 상태에서 띄운다 (motion.md "탭 전환 fade normal")
    if (AppMotion.isReducedMotionOf(context)) {
      _fade.value = 1;
      return;
    }
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: IndexedStack(
        index: widget.currentIndex,
        children: [
          for (final (index, child) in widget.children.indexed)
            Offstage(
              offstage: index != widget.currentIndex,
              child: TickerMode(
                enabled: index == widget.currentIndex,
                child: child,
              ),
            ),
        ],
      ),
    );
  }
}
