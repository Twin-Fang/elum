import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../ads/presentation/ad_bottom_strip_slot.dart';
import '../../../core/config/ad_ids.dart';
import '../../../core/l10n/content_locale.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/routine_row_layout.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_remove_motion.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_state_body.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../shared/models/routine.dart';
import '../application/routine_notifier.dart';
import 'widgets/routine_swipe_actions.dart';
import 'widgets/library_routine_tile.dart' show RoutineThumbnailBox;
import '../../../core/router/pop_or_home.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/widgets/elum_spinner.dart';
import '../application/draft_routines_controller.dart';
import '../application/routine_providers.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/elum_danger_confirm_dialog.dart';
import '../../../core/widgets/elum_empty_state.dart';
import '../../../core/assets/app_assets.dart';

/// 임시저장 — 만들다 만 일과를 이어서 만든다 (Figma `설정_임시저장` 1045:4910 ·
/// 밀어서 삭제 `설정_임시저장_삭제` 1274:9262).
///
/// 줄은 361×68 이고 제목 아래에 `완료 시 · 보상` 을 적는다. 오른쪽에 흰 `이어서`
/// 알약이 서고, 줄을 왼쪽으로 밀면 삭제 하나가 나온다(수정은 없다 — 이어서 만들면
/// 고칠 수 있다). 지우기 전에 한 번 묻는다. 빈 상태와 실패 상태는 공통 위젯을 쓴다.
///
/// 서버의 `PENDING_REVIEW`가 곧 임시저장이다. **`승인 대기`라 부르지 않는다** —
/// 만들다 만 것이지 심사가 아니다 (용어 규칙).
class DraftRoutinesScreen extends ConsumerStatefulWidget {
  const DraftRoutinesScreen({super.key});

  @override
  ConsumerState<DraftRoutinesScreen> createState() =>
      _DraftRoutinesScreenState();
}

class _DraftRoutinesScreenState extends ConsumerState<DraftRoutinesScreen>
    with BusyStateMixin<DraftRoutinesScreen> {
  /// 지금 밀려 열려 있는 줄. 둘이 동시에 열리면 어느 버튼이 누구 것인지 모른다.
  String? _openId;

  /// 지우기를 확인한 줄 (접힌 상태)
  final _removing = RemovingItems();

  @override
  void initState() {
    super.initState();
    // **들어올 때마다 새로 받는다**. 전체 목록은 keepAlive 라 한 번 받은 것을
    // 계속 준다 — 다른 휴대폰에서 만들다 둔 것, 로딩 중에 나가 뒤늦게 생긴 것이
    // 안 보인다. 받는 동안에는 직전 목록을 그대로 보여주므로 깜빡이지 않는다.
    //
    // 서버 전용 `GET /api/routines/drafts` 는 쓰지 않는다. 목록이 하나 더 생기면
    // 셋(오늘·지난·전체)과 함께 무효화해야 하는 넷째가 되고, 한쪽만 갱신되는
    // 일이 다시 생긴다. 전체 목록을 걸러도 한 보호자의 일과는 많지 않다.
    //
    // 첫 프레임 뒤로 미룬다 — initState 는 빌드 중이라 여기서 무효화하면 이미
    // 목록을 보고 있는 위 화면까지 빌드 도중에 다시 그리라는 요청이 된다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(myRoutinesProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(draftRoutinesProvider, (_, next) {
      if (_removing.releaseOn(next)) setState(() {});
    });
    final drafts = ref.watch(draftRoutinesProvider);
    final space = context.space;

    return ElumScaffold.subPage(
      onBack: context.popOrHome,
      // 시안(`1045:4910`)도 같은 네비게이션 제목이다.
      title: context.l10n.draftRoutinesTitle,
      horizontalPadding: 16,
      // 하단 배너. 로드 전·실패 시 높이 0이라 자리를 남기지 않는다.
      bottomBanner: const AdBottomStripSlot(placement: AdPlacement.bannerDrafts),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 시안 — 첫 줄 윗변이 y=131 (머리 영역 끝 107 에서 24, 1045:4910)
          SizedBox(height: ElumScaffold.topBarToContent.h),
          Expanded(
            child: drafts.when(
              // 로딩과 0건을 **구분한다.** 같은 화면으로 두면 느린 연결에서
              // "없다"고 잘못 읽는다 (docs 예외처리 규칙).
              loading: () => const ElumStateBody.loading(),
              // 서버가 이유를 알려줬으면 그 문구가 아래 기본 문구를 이긴다.
              error: (e, _) => ElumStateBody(
                child: ElumErrorView.failure(
                  e,
                  fallback: context.l10n.draftRoutinesLoadFailedFallback,
                  fallbackCode: 'E-DRAFT',
                  onRetry: () => ref.invalidate(myRoutinesProvider),
                  // 제목 아래 남는 자리에 들어간다. 큰 쪽은 일러스트까지 세워
                  // 이 자리에서 넘친다.
                  compact: true,
                ),
              ),
              data: (list) => list.isEmpty
                  // Align 은 폭을 풀어 칸이 글자 폭으로 줄어든다 — 폭을 채운다
                  ? const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [_Empty()],
                    )
                  : ListView.builder(
                      padding: EdgeInsets.only(bottom: space.xl),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final routine = list[i];
                        final isLastRow = i == list.length - 1;
                        // 줄 사이 8 (시안: 131 + 68 → 207). 접힐 때 간격도 같이 접히게 줄 안에 둠
                        return AppCollapse(
                          key: ValueKey(routine.id),
                          isCollapsed: _removing.hiddenIds.contains(routine.id),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: isLastRow ? 0 : space.xs.h),
                            child: RoutineSwipeActions(
                              isOpen: _openId == routine.id,
                              onOpenChanged: (open) => setState(
                                () => _openId = open ? routine.id : null,
                              ),
                              onDelete: () => _delete(routine),
                              // 시안(1274:9262) — 버튼 끝이 줄 끝(377)보다 2 안쪽이다
                              endInset: 2,
                              deleteLabel: context.l10n.draftRoutinesDeleteLabel,
                              // 지우는 중인 줄은 밀리지 않는다
                              enabled: !isBusy(routine.id),
                              child: _DraftTile(
                                routine: routine,
                                highlighted: _openId == routine.id,
                                deleting: isBusy(routine.id),
                                onDeletePressed: () => _delete(routine),
                                // 열려 있을 때 누르면 이어서가 아니라 닫는다
                                onTap: () => _openId == routine.id
                                    ? setState(() => _openId = null)
                                    : _resume(context, ref, routine),
                                // 길게 누르면 지우기 확인 (밀기를 모르는 보호자 길)
                                onLongPress: () => _delete(routine),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// 임시저장 지우기 — **먼저 묻고** 지운다.
  ///
  /// 바로 지우면 잘못 밀어도 되돌릴 길이 없다. 서버는 일과 삭제 API 로 지운다(임시저장도
  /// 일과다). 확인하면 줄을 접고, 실패하면 다시 펼쳐 에러 코드를 보여준다.
  Future<void> _delete(Routine routine) async {
    final confirmed = await confirmDangerousAction(
      context,
      icon: ElumDangerIcon.trash,
      title: context.l10n.draftRoutinesDeleteConfirmTitle,
      actionLabel: context.l10n.draftRoutinesDeleteAction,
    );
    // 바깥을 눌러 닫으면 false — 취소로 다룬다
    if (!confirmed || !mounted) return;

    // 같은 줄을 두 번 지우지 않게 줄 단위로 잠근다. 성공도 null 이라 기록으로 감싸
    // 진행 중이라 건너뛴 경우(deleteAttempt == null)와 가른다.
    // 확인하면 바로 접고, 지우지 못했으면 다시 펼침
    final deleteAttempt = await runBusy(() async {
      setState(() => _removing.hide(routine.id));
      var isDeleted = false;
      try {
        final failure = await ref
            .read(draftRoutinesControllerProvider)
            .delete(routine.id);
        isDeleted = failure == null;
        if (isDeleted) _removing.markDeleted(routine.id);
        return (failure: failure);
      } finally {
        if (!isDeleted && mounted) setState(() => _removing.restore(routine.id));
      }
    }, key: routine.id);
    if (deleteAttempt == null || !mounted) return;
    final failure = deleteAttempt.failure;
    if (failure == null) setState(() => _openId = null);
    if (failure != null) {
      await showFailure(
        context,
        failure,
        title: context.l10n.draftRoutinesDeleteFailedTitle,
        fallback: context.l10n.draftRoutinesDeleteFailedFallback,
        fallbackCode: 'E-DRAFT-DEL',
      );
      return;
    }
    // 지금 이어 만들던 일과를 지웠다면 흐름에 남은 것도 함께 치운다
    if (ref.read(routineFlowProvider).routine?.id == routine.id) {
      ref.read(routineFlowProvider.notifier).reset();
    }
    ref.refreshRoutines();
  }

  /// 이어서 만들기 — 카드확인 화면으로 보낸다.
  ///
  /// 그 사이 다른 기기에서 지워졌을 수 있다. 목록을 다시 받아 두어 돌아왔을 때
  /// 없어진 줄이 남아 있지 않게 한다.
  void _resume(BuildContext context, WidgetRef ref, Routine routine) {
    ref.read(routineFlowProvider.notifier).resumeDraft(routine);
    context.push(Routes.routineReview);
  }
}

/// 임시저장 한 줄 (Figma 1045:4910 · 1274:9262).
///
/// **보호자 홈의 [RoutineSummaryTile]을 쓰지 않는다.** 그 타일은 진행률 링·다시하기·
/// 예정일처럼 홈 화면의 데이터 모양을 전제하는데, 임시저장에는 셋 다 없다.
/// 글자 크기와 색은 홈 타일의 토큰을 그대로 쓴다 — 시안도 같은 값이다.
class _DraftTile extends StatelessWidget {
  const _DraftTile({
    required this.routine,
    required this.onTap,
    required this.onDeletePressed,
    required this.onLongPress,
    this.highlighted = false,
    this.deleting = false,
  });

  final Routine routine;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// 보이는 지우기 (밀어서 지우기와 같은 확인 창)
  final VoidCallback onDeletePressed;

  /// 서버에서 지우는 중이다. 누를 수 없고 `이어서` 자리에 스피너가 선다.
  final bool deleting;

  /// 밀려 열려 있다. 줄이 한 단계 어두워진다 (`#D7D3D1`).
  final bool highlighted;

  /// 지우기 그림 20 · 누를 자리 44
  static const _deleteIconSize = 20.0;
  static const _deleteTouchSize = 44.0;

  /// `완료 시`(18~55)와 보상(61~) 사이
  static const _labelGap = 6.0;

  /// `이어서` 알약의 오른쪽 여백. 시안은 알약 끝 345, 줄 끝 361.
  static const _padRight = 16.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;
    final space = context.space;
    // 보상을 안 정했으면 줄을 감추지 않고 `보상 아직 안 정했어요` 라 적는다 (시안 1274:9276, 말머리 없이 #1169).
    final reward = routine.hasReward
        ? routine.rewardText.trim()
        : context.l10n.draftRoutinesRewardUnset;

    final rewardText = Text(
      reward,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: typo.routineTileReward.copyWith(color: colors.routineTileReward),
    );

    return AppPressable(
      onTap: deleting ? null : onTap,
      onLongPress: deleting ? null : onLongPress,
      scaleDown: AppPressable.scaleCard,
      child: AnimatedContainer(
        duration: AppMotion.instant,
        // 최소 68 (큰 글자면 늘어남)
        constraints: BoxConstraints(minHeight: RoutineRowLayout.minHeight.h),
        padding: EdgeInsets.symmetric(vertical: space.xs.h),
        decoration: BoxDecoration(
          color: highlighted ? colors.routineTileSwiped : colors.routineTileBg,
          borderRadius: BorderRadius.circular(space.cardRadius),
        ),
        child: Row(
          children: [
            // 첫 카드 그림 (홈 일과 줄과 같은 칸)
            Padding(
              padding: EdgeInsets.all(RoutineRowLayout.thumbnailInset.w),
              child: RoutineThumbnailBox(
                routine: routine,
                size: RoutineRowLayout.thumbnailSize,
                radius: RoutineRowLayout.thumbnailRadius,
              ),
            ),
            SizedBox(width: (RoutineRowLayout.thumbnailToText - RoutineRowLayout.thumbnailInset).w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ContentLocale(
                    language: routine.language,
                    child: Text(
                      routine.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typo.routineTileTitle.copyWith(
                        color: colors.chipLabel,
                      ),
                    ),
                  ),
                  SizedBox(height: RoutineRowLayout.titleToMeta.h),
                  Row(
                    children: [
                      // `완료 시` 말머리는 보상이 있을 때만 (없을 때 `완료 시 보상 아직…` 으로 읽히지 않게)
                      if (routine.hasReward) ...[
                        Text(
                          context.l10n.draftRoutinesRewardLabel,
                          style: typo.routineTileMeta.copyWith(
                            color: colors.routineTileLabel,
                          ),
                        ),
                        SizedBox(width: _labelGap.w),
                      ],
                      Expanded(
                        // 보상 글만 일과 언어다. 보상 없음 문구는 화면 문구라 따르지 않는다.
                        child: routine.hasReward
                            ? ContentLocale(
                                language: routine.language,
                                child: rewardText,
                              )
                            : rewardText,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 지우는 중에는 알약 대신 스피너 — 이어서를 눌러도 되는 줄로 읽히지 않게 한다
            if (deleting)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: ElumSpinner(size: 20.w, strokeWidth: 2.w),
              )
            else
              // 누르면 무엇이 되는지 말로 적는다 — 줄 전체가 눌린다
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(context.space.pillRadius),
                ),
                child: Text(
                  context.l10n.draftRoutinesResume,
                  style: typo.routineSectionLabel.copyWith(
                    color: colors.chipLabel,
                  ),
                ),
              ),
            // 보이는 지우기 (밀지 않아도 찾을 수 있게)
            AppPressable(
              onTap: deleting ? null : onDeletePressed,
              scaleDown: AppPressable.scaleIcon,
              semanticLabel: context.l10n.draftRoutinesDeleteLabel,
              child: SizedBox.square(
                dimension: _deleteTouchSize.w,
                child: Center(
                  child: SvgPicture.asset(
                    AppAssets.iconTrash,
                    width: _deleteIconSize.w,
                    height: _deleteIconSize.w,
                    excludeFromSemantics: true,
                    colorFilter: ColorFilter.mode(colors.routineTileLabel, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
            SizedBox(width: (_padRight - RoutineRowLayout.thumbnailInset).w),
          ],
        ),
      ),
    );
  }
}

/// 0건. **로딩과 다른 화면이어야 한다.** 화면 한 장 빈 상태 공통 모양 (그림 > 제목 > 한 줄)
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: context.space.lg.h),
      child: ElumEmptyState(
        illustrationAsset: AppAssets.emptyStateNoRoutines,
        title: context.l10n.draftRoutinesEmptyTitle,
      ),
    );
  }
}
