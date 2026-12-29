import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_remove_motion.dart';
import '../../../core/l10n/batchim.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/network/server_error_code.dart';
import '../../../core/router/routes.dart';
import '../../notification/application/push_permission_prompt.dart';
import '../../talk/application/talk_my_links_provider.dart';
import '../../talk/application/talk_my_shared_posts_provider.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/app_reveal.dart';
import '../../../core/widgets/elum_spinner.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../shared/models/routine.dart';
import '../application/first_send_celebration.dart';
import '../application/library_entries.dart';
import '../application/routine_schedule_controller.dart';
import '../application/library_talk_import_state.dart';
import '../application/routine_library_controller.dart';
import '../application/routine_notifier.dart';
import '../application/routine_providers.dart';
import 'routine_start_entry.dart';
import 'library_group_actions.dart';
import 'routine_link_flow.dart';
import 'routine_rename_flow.dart';
import 'widgets/library_arrange_exit_scope.dart';
import 'widgets/library_entry_grid.dart';
import 'widgets/library_parts.dart';
import 'widgets/library_quick_menu.dart';
import 'widgets/routine_manage_coach_mark.dart';
import 'widgets/routine_detail_sheet.dart';
import 'widgets/routine_sent_toast.dart';
import 'card_export/open_card_export.dart';
import '../../../core/widgets/elum_danger_confirm_dialog.dart';
import '../../../core/widgets/elum_state_body.dart';
import 'routine_reward_edit_entry.dart';

/// 하단 바 일과관리 칸: 만들어 둔 원본 일과를 바탕화면 아이콘처럼 모아 둔다 (#805, 설계 #797)
///
/// 누르면 상세 시트(오늘 보내기 · 카드 고치기), 길게 누르면 빠른 메뉴(보내기 · 이름 · 묶음에 넣기 · 복사 · 다른 언어 · 지우기).
/// 묶음(폴더, #807)은 격자 앞에 오고, 낱개를 끌어 다른 일과·묶음 위에 놓으면 묶인다. 묶음 동작은 [LibraryGroupActions].
class RoutineManageScreen extends ConsumerStatefulWidget {
  const RoutineManageScreen({super.key});

  @override
  ConsumerState<RoutineManageScreen> createState() =>
      _RoutineManageScreenState();
}

class _RoutineManageScreenState extends ConsumerState<RoutineManageScreen>
    with
        BusyStateMixin<RoutineManageScreen>,
        LibraryGroupActions<RoutineManageScreen> {
  /// 정리 상태: 칸이 흔들리고 ⊖ 가 붙고 바로 끌 수 있다 (#837)
  bool _isArranging = false;

  /// 지우기를 확인한 칸 (사라진 상태)
  final _removing = RemovingItems();

  // --- 동작 ---

  void _endArranging() => setState(() => _isArranging = false);

  @override
  Future<RoutineSheetAction?> openRoutineDetail(
    Routine routine, {
    bool isInGroup = false,
  }) async {
    final action = await RoutineDetailSheet.show(
      context,
      routine,
      isLibrary: true,
      isInGroup: isInGroup,
    );
    if (!mounted) return action;
    switch (action) {
      case RoutineSheetAction.send:
        await _send(routine);
      case RoutineSheetAction.edit:
        _editCards(routine);
      case RoutineSheetAction.more:
        await _openMenuSheet(routine);
      case RoutineSheetAction.editReward:
        await openRoutineRewardEditor(context, ref, routine);
      case RoutineSheetAction.export:
        openCardExport(context, routine);
      case RoutineSheetAction.rerun || null:
        break;
    }
    return action;
  }

  /// 길게 누른 칸 옆 메뉴
  Future<void> _openMenu(Routine routine, LibraryMenuAnchor anchor) async {
    final action = await showLibraryQuickMenu(
      context,
      routine,
      anchor: anchor.rect,
      highlight: anchor.tile,
      sharedPostIdBySourceRoutineId: _sharedPostIdBySourceRoutineId,
      linkPostIdBySourceRoutineId: _linkPostIdBySourceRoutineId,
    );
    await _runMenuAction(routine, action);
  }

  /// 상세 시트 ⋯ 로 연 같은 메뉴 (눌린 칸이 없어 아래 시트)
  Future<void> _openMenuSheet(Routine routine) async => _runMenuAction(
    routine,
    await showLibraryQuickMenuSheet(
      context,
      routine,
      sharedPostIdBySourceRoutineId: _sharedPostIdBySourceRoutineId,
      linkPostIdBySourceRoutineId: _linkPostIdBySourceRoutineId,
    ),
  );

  /// 격자가 그 칸으로 스크롤한 뒤 대상 비우기 (부를 때 notifier 를 읽음, build 에서 읽지 않음)
  void _clearScrollTarget() =>
      ref.read(libraryScrollTargetRoutineIdProvider.notifier).clear();

  /// 이야기에 올린 글(원본 일과 id > 글 id). 불러오는 중이거나 실패하면 빈 맵으로 본다
  Map<String, String> get _sharedPostIdBySourceRoutineId =>
      ref.read(talkMySharedPostsProvider).value ?? const {};

  /// 켜진 링크(원본 일과 id > 링크 글 id). 불러오는 중이거나 실패하면 빈 맵 (보내기는 서버가 있는 링크를 돌려준다)
  Map<String, String> get _linkPostIdBySourceRoutineId =>
      ref.read(talkMyLinksProvider).value ?? const {};

  /// 이야기로: 이미 올린 일과면 내 글 상세, 아니면 올리기 (올리기 중복은 서버도 막는다)
  void _shareToTalk(Routine routine) {
    final postId = _sharedPostIdBySourceRoutineId[routine.id];
    if (postId != null) {
      context.push(Routes.guardianTalkPostOf(postId));
      return;
    }
    context.push(Routes.guardianTalkShare, extra: routine.id);
  }

  Future<void> _runMenuAction(
    Routine routine,
    LibraryMenuAction? action,
  ) async {
    if (!mounted || action == null) return;
    switch (action) {
      case LibraryMenuAction.send:
        await _send(routine);
      case LibraryMenuAction.rename:
        await _rename(routine);
      case LibraryMenuAction.addToGroup:
        await chooseGroupFor(routine);
      case LibraryMenuAction.copy:
        await _copy(routine);
      case LibraryMenuAction.shareToTalk:
        _shareToTalk(routine);
      case LibraryMenuAction.sendLink:
        openRoutineLinkShare(
          context,
          routine,
          hasActiveLink: _linkPostIdBySourceRoutineId.containsKey(routine.id),
        );
      case LibraryMenuAction.turnOffLink:
        final linkPostId = _linkPostIdBySourceRoutineId[routine.id];
        if (linkPostId != null) {
          await turnOffRoutineLink(context, ref, linkPostId: linkPostId);
        }
      case LibraryMenuAction.remove:
        await _remove(routine);
    }
  }

  /// 오늘 보내기. 이미 보냈으면 서버에 가지 않고 알린다 (두 번 보내기는 서버도 막는다)
  Future<void> _send(Routine routine) async {
    final l10n = context.l10n;
    if (ref.read(sentTodaySourceIdsProvider).contains(routine.id)) {
      showElumToast(context, l10n.routineLibraryAlreadySent, state: ElumStateKind.info);
      return;
    }
    // 첫 보내기 판정은 보내기 전에 (보낸 뒤에는 오늘 목록에 새 일과가 섞임)
    final firstSendCelebration = ref.read(firstSendCelebrationProvider);
    final isFirstSend = firstSendCelebration.isFirstSendBeforeSending();
    final result = await runBusy(
      () => ref.read(routineLibraryControllerProvider).sendToday(routine.id),
    );
    if (result == null || !mounted) return;
    final failure = result.failure;
    if (failure == null) {
      unawaited(firstSendCelebration.markSent());
      // 첫 보내기: 축하 화면 (알림 권한 안내는 축하에서 홈으로 갈 때)
      if (isFirstSend) {
        unawaited(context.push(Routes.guardianRoutineSent, extra: (routineId: null)));
        return;
      }
      showRoutineSentToastOn(
        ScaffoldMessenger.maybeOf(context),
        l10n.routineLibrarySent(routine.displayTitle, batchimOf(routine.displayTitle)),
      );
      // 일과를 보낸 보호자에게 알림 권한 안내 (한 번만, 기다리지 않음)
      unawaited(ref.read(pushPermissionPromptProvider).maybeAsk(context));
      return;
    }
    // 다른 기기에서 먼저 보냈다 — 실패 팝업이 아니라 안내로 충분하다
    if (failure.server?.code == ServerErrorCode.routineAlreadySentToday) {
      ref.refreshRoutines();
      showElumToast(context, l10n.routineLibraryAlreadySent, state: ElumStateKind.info);
      return;
    }
    await showFailure(
      context,
      failure,
      title: l10n.routineLibrarySendFailedTitle,
      fallback: l10n.routineLibraryActionFailedFallback,
      fallbackCode: 'E-LIB-SEND',
    );
  }

  Future<void> _copy(Routine routine) async {
    final l10n = context.l10n;
    final result = await runBusy(
      () => ref.read(routineLibraryControllerProvider).copy(routine.id),
    );
    if (result == null || !mounted) return;
    if (result.isOk) {
      showElumToast(
        context,
        l10n.routineLibraryCopied,
        state: ElumStateKind.success,
      );
      return;
    }
    await showFailure(
      context,
      result.failure,
      title: l10n.routineLibraryCopyFailedTitle,
      fallback: l10n.routineLibraryActionFailedFallback,
      fallbackCode: 'E-LIB-COPY',
    );
  }

  Future<void> _rename(Routine routine) => renameRoutineWithSheet(
    context,
    ref,
    routineId: routine.id,
    currentTitle: routine.displayTitle,
    runBusy: runBusy,
  );

  /// 지우기: 확인 팝업 > 칸 사라짐 > 일과관리에서 뺀다 (이룸이가 한 기록은 서버가 남긴다)
  Future<void> _remove(Routine routine) async {
    final l10n = context.l10n;
    final isConfirmed = await confirmDangerousAction(
      context,
      icon: ElumDangerIcon.trash,
      title: l10n.routineLibraryRemoveConfirmTitle,
      message: l10n.routineLibraryRemoveConfirmMessage,
      // "남아요"가 "남아 / 요"로 끊기지 않게 낱말 단위로 줄바꿈
      keepWordsInMessage: true,
      actionLabel: l10n.routineLibraryMenuRemove,
    );
    if (!isConfirmed || !mounted) return;
    // 확인하면 바로 사라지게 하고, 지우지 못했으면 다시 보임
    final removeAttempt = await runBusy(() async {
      setState(() => _removing.hide(routine.id));
      var isRemoved = false;
      try {
        final failure = await ref
            .read(routineLibraryControllerProvider)
            .removeFromLibrary(routine.id);
        isRemoved = failure == null;
        if (isRemoved && mounted) {
          _removing.markDeleted(routine.id);
          // 컨트롤러가 이미 다시 받기를 시작함 > 벌써 받았으면 바로 해제
          if (_removing.releaseOn(ref.read(routineLibraryProvider))) setState(() {});
        }
        return (failure: failure);
      } finally {
        if (!isRemoved && mounted) setState(() => _removing.restore(routine.id));
      }
    });
    if (removeAttempt == null || !mounted) return;
    if (removeAttempt.failure == null) {
      showElumToast(
        context,
        l10n.routineLibraryRemoved,
        state: ElumStateKind.success,
      );
      return;
    }
    await showFailure(
      context,
      removeAttempt.failure,
      title: l10n.routineLibraryRemoveFailedTitle,
      fallback: l10n.routineLibraryActionFailedFallback,
      fallbackCode: 'E-LIB-DEL',
    );
  }

  /// 카드 고치기: 이미 만든 일과를 검토 화면에 올린다 (홈 `편집하기`와 같은 길)
  void _editCards(Routine routine) {
    ref.read(routineFlowProvider.notifier).loadExisting(routine);
    context.push(Routes.routineReview);
  }

  /// 칸 사이에 놓아 자리 옮기기: 새 전체 순서를 만들어 서버에 저장한다 (#837, #844). 저장했으면 true
  Future<bool> _moveCell(
    List<LibraryEntry> entries,
    LibraryEntry dragged,
    LibraryEntry target, {
    required bool isBefore,
  }) async {
    final cells = reorderCells(
      entries,
      movedId: dragged.id,
      targetId: target.id,
      isBefore: isBefore,
    );
    // 성공도 null 이라 기록으로 감싸 다른 동작 중이라 건너뛴 경우(saveAttempt == null)와 가른다
    final saveAttempt = await runBusy(
      () async => (
        failure: await ref.read(routineLibraryControllerProvider).saveOrder([
          for (final cell in cells) (type: cell.type.wire, id: cell.id),
        ]),
      ),
    );
    if (saveAttempt == null) return false;
    final failure = saveAttempt.failure;
    if (failure == null) return true;
    if (!mounted) return false;
    // 팝업을 기다리지 않는다 — 격자가 먼저 제자리로 돌아가야 무엇이 안 됐는지 보인다
    unawaited(
      showFailure(
        context,
        failure,
        title: context.l10n.routineGroupActionFailedTitle,
        fallback: context.l10n.routineLibraryActionFailedFallback,
        fallbackCode: 'E-LIB-ORDER',
      ),
    );
    return false;
  }

  /// 새 일과: 크레딧 확인 > 일과 만들기 흐름 (홈 버튼과 같은 길)
  @override
  Future<void> startCreateRoutine() async {
    setState(() => _isStartingCreate = true);
    await runBusy(() => startRoutineCreation(context, ref));
    if (mounted) setState(() => _isStartingCreate = false);
  }

  /// 새 일과 크레딧 확인 중인가 (바쁨 표시를 목록이 아니라 만들기 버튼에)
  bool _isStartingCreate = false;

  // --- 화면 ---

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    // 원본 목록으로 판단: 묶음 합친 목록은 다시 받는 중에도 data 라 새 목록인지 모름
    ref.listen(routineLibraryProvider, (_, next) {
      if (_removing.releaseOn(next)) setState(() {});
    });
    final async = ref.watch(libraryEntriesProvider);
    final sentIds = ref.watch(sentTodaySourceIdsProvider);
    // 메뉴가 열릴 때 올린 글·켜진 링크를 알도록 미리 받아 둔다 (autoDispose 라 보는 동안만 유지)
    final sharedPostIdBySourceRoutineId =
        ref.watch(talkMySharedPostsProvider).value ?? const <String, String>{};
    final linkPostIdBySourceRoutineId =
        ref.watch(talkMyLinksProvider).value ?? const <String, String>{};
    final scrollTargetRoutineId = ref.watch(
      libraryScrollTargetRoutineIdProvider,
    );
    final bottomSpace = CreateRoutineFab.scrollBottomSpace.h;

    final Widget body = switch (async) {
      // 목록이 오면 한 번 떠오름 (스피너에서 툭 바뀌지 않게)
      AsyncValue(:final value?) when value.isNotEmpty => AppReveal(child: LibraryEntryGrid(
        entries: value,
        removingIds: _removing.hiddenIds,
        sentIds: sentIds,
        bottomSpace: bottomSpace,
        onRoutineTap: busy ? null : openRoutineDetail,
        onRoutineMenu: busy ? null : _openMenu,
        onGroupTap: busy ? null : openGroup,
        onGroupMenu: busy ? null : openGroupMenu,
        isArranging: _isArranging,
        onArrangeStart: () => setState(() => _isArranging = true),
        onMoveCell: busy
            ? null
            : (dragged, target, {required isBefore}) =>
                  _moveCell(value, dragged, target, isBefore: isBefore),
        onRemoveRoutine: busy ? null : _remove,
        onRemoveGroup: busy ? null : (entry) => confirmUngroup(entry.group),
        onDropOnRoutine: busy ? null : groupByDrop,
        onDropOnGroup: busy
            ? null
            : (dragged, target) => addToGroup(target.group, [dragged.id]),
        scrollTargetRoutineId: scrollTargetRoutineId,
        sharedPostIdBySourceRoutineId: sharedPostIdBySourceRoutineId,
        linkPostIdBySourceRoutineId: linkPostIdBySourceRoutineId,
        onScrollTargetHandled: _clearScrollTarget,
        shouldReserveScheduleLine: ref.watch(hasActiveRoutineScheduleProvider),
      )),
      AsyncValue(:final value?) when value.isEmpty => LibraryEmptyState(
        bottomSpace: bottomSpace,
      ),
      AsyncValue(:final error?) => ElumStateBody(
        child: ElumErrorView.failure(
          error,
          fallback: context.l10n.routineLibraryLoadFailedFallback,
          fallbackCode: 'E-LIB',
          onRetry: () => ref
            ..invalidate(routineLibraryProvider)
            ..invalidate(routineGroupsProvider),
        ),
      ),
      _ => const ElumStateBody.loading(),
    };

    final scaffold = Scaffold(
      backgroundColor: colors.background,
      // 떠 있는 버튼으로 두어야 알림(토스트)이 버튼을 가리지 않고 그 위에 뜬다
      floatingActionButtonLocation: CreateRoutineFab.location,
      floatingActionButton: CreateRoutineFab(
        isBusy: busy,
        isLoading: _isStartingCreate,
        isArranging: _isArranging,
        // 정리 상태에서는 가운데 버튼이 `완료`
        onTap: _isArranging ? _endArranging : onCreatePressed,
      ),
      body: LibraryArrangeExitScope(
        isArranging: _isArranging,
        onExit: _endArranging,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LibraryManageHeader(),
              SizedBox(height: space.md.h),
              // 일과 · 묶음 동작 중이면 목록 위 가운데 스피너 (만들기 확인 중은 만들기 버튼에)
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: body),
                    if (busy && !_isStartingCreate)
                      const Positioned.fill(child: IgnorePointer(child: Center(child: ElumSpinner()))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Stack(
      children: [
        scaffold,
        // 처음 들어왔을 때만 연습 무대를 띄운다. 이 자리에는 아무것도 그리지 않는다
        const RoutineManageCoachTrigger(),
      ],
    );
  }
}
