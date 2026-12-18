import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_celebration.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_secondary_button.dart';
import '../../../core/widgets/elum_state_body.dart';
import '../../link/application/linked_device_check.dart';
import '../../notification/application/push_permission_prompt.dart';
import '../application/memory_observation_notice.dart';

/// 첫 일과 보내기 축하: 그림 튐 > 빛 > `이룸이 기기로 보냈어요` > 한 줄 > `이룸이 화면에서 보기` > (기기 없음) 기기 연결하기 > `홈으로`
/// 이룸이 화면에서 보기는 연결 여부와 무관 (한 기기로 쓰는 보호자도 바로 건네 줌, 돌아올 땐 비밀암호)
/// 축하는 화면 안에서만 (연결 상태 조회가 실패해도 축하는 그대로)
class RoutineSentCelebrationScreen extends ConsumerWidget {
  const RoutineSentCelebrationScreen({super.key, this.routineId});

  /// 보낸 일과 id (홈으로 갈 때 AI 메모 확인용, 일과관리에서 보냈으면 null)
  final String? routineId;

  /// 홈으로: 미뤄 둔 알림 권한 안내(시트)는 홈 위에서, AI 메모리 질문은 홈 안내 카드로 (시트 하나만)
  void _goHome(BuildContext context, WidgetRef ref) {
    final rootContext = Navigator.of(context, rootNavigator: true).context;
    final pushPermissionPrompt = ref.read(pushPermissionPromptProvider);
    final memoryObservationNotice = ref.read(memoryObservationNoticeProvider.notifier);
    context.go(Routes.guardian);
    // 맨 위 네비게이터는 이 화면보다 오래 살고, 두 함수 모두 mounted 를 다시 확인함
    unawaited(pushPermissionPrompt.maybeAsk(rootContext));
    final sentRoutineId = routineId;
    // AI 메모리 질문은 시트가 아니라 홈 안내 카드 한 장 (알림 권한 안내와 겹치지 않게)
    if (sentRoutineId != null) unawaited(memoryObservationNotice.watchAfterSend(sentRoutineId));
  }

  /// 기기 연결: 연결 화면에서 돌아오면 상태를 다시 받아 다음 행동을 바꿈
  Future<void> _linkDevice(BuildContext context, WidgetRef ref) async {
    await context.push(Routes.linkCode);
    ref.refreshLinkedDevice();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isDeviceLinked = ref.watch(hasLinkedDeviceProvider);
    final homeButton = ElumSecondaryButton(label: l10n.commonGoHome, onTap: () => _goHome(context, ref));
    return PopScope(
      // 시스템 뒤로가기 = 홈으로 (축하 화면은 go 로 열려 돌아갈 곳이 없을 수 있음)
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome(context, ref);
      },
      child: ElumScaffold(
        // 이 기기를 이룸이 화면으로 (홈 캐릭터 배지와 같은 길)
        bottomButton: ElumButton(label: l10n.routineSentViewOnElumiScreen, onPressed: () => context.go(Routes.child)),
        belowButton: isDeviceLinked == false
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElumSecondaryButton(label: l10n.routineSentLinkDevice, onTap: () => _linkDevice(context, ref)),
                  SizedBox(height: context.space.xs.h),
                  homeButton,
                ],
              )
            : homeButton,
        child: ElumStateBody(
          child: AppCelebration(
            illustrationAsset: AppAssets.celebrationSentToDevice,
            title: l10n.routineSentTitle,
            reasonText: isDeviceLinked == false ? l10n.routineSentReasonNotLinked : l10n.elumiFinishNotifyLine,
          ),
        ),
      ),
    );
  }
}
