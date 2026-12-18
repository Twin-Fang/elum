import 'package:flutter/material.dart';

// 하단 바 틀(셸)의 칸 전용 알림 자리 (앱에 하나)
final _shellMessengerKey = GlobalKey<ScaffoldMessengerState>(
  debugLabel: 'shellToastMessenger',
);

/// 하단 바 틀의 칸 본문 알림 자리: 이 안 토스트는 칸 화면 아래 칸(떠 있는 버튼) 위에 뜬다
/// 앱 루트로 온 토스트도 [resolveToastMessenger] 가 이 자리로 돌려 하단 바를 덮지 않게 한다
class ElumShellToastScope extends StatelessWidget {
  const ElumShellToastScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ScaffoldMessenger(key: _shellMessengerKey, child: child);
}

/// 앱 루트 알림 자리로 온 토스트 > 틀이 맨 위에 보이면 칸 자리로 (그 외는 받은 자리 그대로)
///
/// 꽉 찬 화면은 닫은 뒤에도 쓰려고 앱 루트 자리를 미리 잡아 두는데, 루트 자리의 토스트는 하단 바 위에 겹쳐 그려진다.
ScaffoldMessengerState resolveToastMessenger(
  ScaffoldMessengerState requestedMessenger,
) {
  final shellMessenger = _shellMessengerKey.currentState;
  if (shellMessenger == null || identical(shellMessenger, requestedMessenger)) {
    return requestedMessenger;
  }

  // 칸 자리를 감싼 바로 위(앱 루트) 자리에서 온 토스트만 돌린다
  final isRequestedFromAboveShell =
      shellMessenger.context.findAncestorStateOfType<ScaffoldMessengerState>() ==
      requestedMessenger;
  if (!isRequestedFromAboveShell) return requestedMessenger;

  // 꽉 찬 화면·시트가 틀 위에 떠 있으면 그 위에 보이게 루트 자리 그대로 (pop 직후에는 틀이 맨 위)
  final isShellOnTop = ModalRoute.of(shellMessenger.context)?.isCurrent ?? false;
  return isShellOnTop ? shellMessenger : requestedMessenger;
}
