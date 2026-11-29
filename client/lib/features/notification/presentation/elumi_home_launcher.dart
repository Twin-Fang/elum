import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_storage.dart';
import '../application/push_permission_prompt.dart';

/// 이룸이 홈을 감싸 첫 프레임 뒤 알림 켜기를 한 번 권함 (이룸이 기기만, 연결 직후 처음 들어올 때)
/// 업데이트 권유·반복 알림 권유·거부 기기 설정 안내는 띄우지 않음 — 보호자가 다루는 일이라 이룸이 화면에 두지 않음 (#1531)
class ElumiHomeLauncher extends ConsumerStatefulWidget {
  const ElumiHomeLauncher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ElumiHomeLauncher> createState() => _ElumiHomeLauncherState();
}

class _ElumiHomeLauncherState extends ConsumerState<ElumiHomeLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _launch());
  }

  Future<void> _launch() async {
    if (!mounted || !ref.read(localStorageProvider).isElumiDevice) return;
    await ref
        .read(pushPermissionPromptProvider)
        .maybeNudge(context, isFirstAskOnly: true);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
