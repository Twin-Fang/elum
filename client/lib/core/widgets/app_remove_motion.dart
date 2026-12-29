import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_motion.dart';

/// 지운 항목 빠지는 움직임: 줄은 접힘([AppCollapse]), 격자 칸은 줄어듦([AppShrinkOut])
/// 값이 되돌아오면 같은 길로 다시 나타남 (삭제 실패)
class AppCollapse extends StatelessWidget {
  const AppCollapse({super.key, required this.isCollapsed, required this.child});

  final bool isCollapsed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      // begin 없음: 처음 그릴 때는 움직이지 않음
      tween: Tween(end: isCollapsed ? 0 : 1),
      duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.normal,
      curve: AppMotion.standard,
      // 접히는 동안에만 잘라냄 (위젯 모양은 늘 같음 > 안쪽 상태 유지)
      builder: (context, openRatio, child) => ClipRect(
        clipBehavior: openRatio < 1 ? Clip.hardEdge : Clip.none,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: openRatio,
          child: Opacity(opacity: openRatio, child: child),
        ),
      ),
      // Align 이 폭 제약을 풀어 줄이 글자 폭으로 줄지 않게 폭을 채움
      child: IgnorePointer(ignoring: isCollapsed, child: SizedBox(width: double.infinity, child: child)),
    );
  }
}

/// 격자 칸: 자리는 그대로 두고 칸만 줄어들며 사라짐 (옆 칸 이동은 격자 몫)
class AppShrinkOut extends StatelessWidget {
  const AppShrinkOut({super.key, required this.isRemoved, required this.child});

  /// 다 사라질 때의 크기 비율
  static const _removedScale = 0.6;

  final bool isRemoved;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.normal;
    return IgnorePointer(
      ignoring: isRemoved,
      child: AnimatedScale(
        scale: isRemoved ? _removedScale : 1,
        duration: duration,
        curve: AppMotion.standard,
        child: AnimatedOpacity(
          opacity: isRemoved ? 0 : 1,
          duration: duration,
          curve: AppMotion.standard,
          child: child,
        ),
      ),
    );
  }
}

/// 지우는 항목의 숨김 상태: 요청 중에는 숨김, 성공 뒤 새 목록을 받으면 해제
/// (없어진 id 는 정리, 같은 id 로 남았거나 돌아온 항목은 다시 보임)
class RemovingItems {
  final Set<String> _hiddenIds = {};

  /// 지우기에 성공해 새 목록을 기다리는 id
  final Set<String> _deletedIds = {};

  Set<String> get hiddenIds => _hiddenIds;

  void hide(String id) => _hiddenIds.add(id);

  /// 지우지 못함 > 바로 다시 보임
  void restore(String id) => _hiddenIds.remove(id);

  void markDeleted(String id) => _deletedIds.add(id);

  /// 새로 받은 [list] 일 때만 해제 (받는 중·실패는 옛 목록이라 그대로). 바뀌었으면 true
  bool releaseOn(AsyncValue<Object?> list) {
    if (list.isLoading || list.hasError || !list.hasValue || _deletedIds.isEmpty) return false;
    _hiddenIds.removeAll(_deletedIds);
    _deletedIds.clear();
    return true;
  }
}
