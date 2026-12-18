import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../shared/models/routine.dart';
import '../application/routine_notifier.dart';
import '../application/routine_providers.dart';

/// 일과 상세 보상 줄 > 보상 화면(고치기 모드, 만들기 흐름과 같은 화면): 흐름에 그 일과 올리기 > 보상 화면 > 돌아오면 목록 다시 받기
/// 보상 저장 · 실패 팝업(E-REWARD)은 보상 화면이 맡음
Future<void> openRoutineRewardEditor(BuildContext context, WidgetRef ref, Routine routine) async {
  // 화면이 먼저 사라져도 목록을 다시 받게 컨테이너를 잡아 둠
  final container = ProviderScope.containerOf(context, listen: false);
  ref.read(routineFlowProvider.notifier).loadExisting(routine);
  await context.push(Routes.routineReward, extra: true);
  container.refreshRoutines();
}
