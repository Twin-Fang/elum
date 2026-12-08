import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

/// 잠깐 위에 뜨는 것(팝업 · 옆 패널 · 카드 크게 보기 · 안내 무대) 공통 전환: 흐려짐 + 살짝 밀려 옴
///
/// 세 전환 모두 라우트 transitionBuilder 모양 그대로 넘긴다. 시간은 [overlayDuration] 하나 (바닥 시트만 [AppMotion.sheet]) (나갈 때도 같은 시간: 돌아오는 길이 더 빠르면 튕겨 나온 것처럼 보임).
/// 동작 줄이기면 밀리지 않고 흐려지기만 한다. 바닥 시트는 Flutter 시트가 직접 올리므로 시간만 맞춘다 ([sheetAnimationStyleOf]).
abstract final class ElumOverlayTransition {
  /// 뜨고 닫히는 시간 (motion.md "모달 · 바텀시트 = slow")
  static const overlayDuration = AppMotion.slow;

  /// 팝업이 아래에서 올라오는 거리 (논리 px, AppReveal 과 같은 16)
  static const riseDistance = AppMotion.revealSlideDistance;

  /// 바닥 시트 시간: 보통 [AppMotion.sheet], 동작 줄이기면 [AppMotion.fast] (시트는 Flutter 가 밀어 올리므로 짧게만)
  static AnimationStyle sheetAnimationStyleOf(BuildContext context) {
    final duration = AppMotion.isReducedMotionOf(context) ? AppMotion.fast : AppMotion.sheet;
    return AnimationStyle(duration: duration, reverseDuration: duration);
  }

  /// 가운데 팝업: 흐려짐 + 아래에서 [riseDistance] 올라옴 + 살짝 커지며 한 번 튕김
  static Widget rise(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = _decelerating(animation);
    final faded = FadeTransition(opacity: curved, child: child);
    if (AppMotion.isReducedMotionOf(context)) return faded;
    // 커지는 곡선만 따로: 끝을 살짝 넘었다 돌아온다 (나갈 때는 감속)
    final popped = CurvedAnimation(
      parent: animation,
      curve: AppMotion.springPop,
      reverseCurve: AppMotion.decelerate.flipped,
    );
    return AnimatedBuilder(
      animation: curved,
      // child 를 밖에서 만들어 매 프레임 다시 빌드하지 않는다
      child: faded,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, (1 - curved.value) * riseDistance),
        child: Transform.scale(
          scale: AppMotion.dialogStartScale + (1 - AppMotion.dialogStartScale) * popped.value,
          child: child,
        ),
      ),
    );
  }

  /// 오른쪽 옆 패널: 흐려짐 + 오른쪽 끝에서 밀려 나옴
  static Widget slideFromRight(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = _decelerating(animation);
    final faded = FadeTransition(opacity: curved, child: child);
    if (AppMotion.isReducedMotionOf(context)) return faded;
    return SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(curved),
      child: faded,
    );
  }

  /// 흐려짐만 (전체 화면을 덮는 것: 카드 크게 보기 · 안내 무대)
  static Widget fade(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      FadeTransition(opacity: _decelerating(animation), child: child);

  /// 들어올 때 감속, 나갈 때도 시간으로 감속 (거꾸로 흐를 때는 곡선을 뒤집어야 끝에서 급히 사라지지 않음)
  static Animation<double> _decelerating(Animation<double> animation) => CurvedAnimation(
    parent: animation,
    curve: AppMotion.decelerate,
    reverseCurve: AppMotion.decelerate.flipped,
  );
}
