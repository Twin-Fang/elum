import 'memory/memory_applied_pill.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/app_pop_in.dart';
import '../../../shared/models/action_card.dart';
import '../application/card_review_focus.dart';
import '../application/memory_observation_notice.dart';
import '../application/card_review_coach_notifier.dart';
import '../application/routine_notifier.dart';
import 'card_review_added_image.dart';
import 'card_review_rename.dart';
import 'card_review_schedule_send.dart';
import 'widgets/action_card_view.dart';
import 'widgets/card_review_coach_mark.dart';
import '../../../core/layout/layout_context_ext.dart';
import '../../../shared/models/routine.dart';
import 'widgets/card_review_parts.dart';
import 'widgets/card_review_phone_ratio_card_slot.dart';
import 'widgets/card_review_tablet_portrait_body.dart';
import 'widgets/card_review_wide_body.dart';
import '../../../core/widgets/coach_mark_parts.dart';
import 'widgets/card_review_reorder_list.dart';
import 'widgets/aurora_background.dart';
import 'widgets/routine_flow_scaffold.dart';
import '../../../core/router/routes.dart';
import '../../notification/application/push_permission_prompt.dart';
import '../../../core/theme/card_layout.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import 'widgets/routine_sent_toast.dart';
import '../application/first_send_celebration.dart';
import '../../../core/widgets/elum_danger_confirm_dialog.dart';
import '../../../shared/models/image_style.dart';
import '../../member/application/member_providers.dart';
import '../../member/application/plan_access.dart';
import '../../subscription/domain/plan_benefit.dart';
import '../application/credit_cost_preview.dart';
import '../data/card_photo.dart';
import '../domain/card_add_picture_choice.dart';
import 'widgets/card_edit_sheet.dart';
import 'widgets/card_voice_block.dart';
import '../../child/data/speech_service.dart';

part 'card_review_card_editing.dart';
part 'card_review_card_speech.dart';
part 'card_review_screen_parts.dart';

/// Figma `보호자_카드확인`(1173:5541 기본 · 1197:5798 순서 변경).
///
/// 하단은 도구 버튼 3~4개(순서 변경 · 수정 · 추가 · 예약)이고 순서 변경은 같은 화면이 모드로 바뀐다.
///
/// AI가 만든 카드를 보호자가 확인하고 저장한다. **승인 전에는 아동에게
/// 노출되지 않는다** (docs 원칙 3번).
///
/// 카드가 가로로 넘어가고 뒤 카드가 살짝 보인다. 몇 장인지 한눈에 알 수 있게
/// `viewportFraction`으로 옆 카드를 걸쳐 보여준다.
class CardReviewScreen extends ConsumerStatefulWidget {
  const CardReviewScreen({super.key});

  /// Figma 262:5124의 배경은 단색 #F7F2EF뿐이다 — 글로우가 없다.
  /// 흐름 배경이 이 값을 보고 오로라를 가라앉힌다.
  static const aurora = AuroraTone.none;

  /// 카드 폭과 카드 사이 (시안 `262:5124` 카드 333 @ x=30 · 옆 카드 x=373).
  ///
  /// 한 장 폭을 카드+사이로 잘라야 가운데 카드가 x=30 에 서고 옆 카드가 20 보인다.
  static const _cardWidth = CardLayout.cardWidth;
  static const _cardGap = 10.0;

  /// 옆 카드가 걸쳐 보이는 정도. 1.0이면 한 장만 꽉 찬다.
  static const _viewportFraction = (_cardWidth + _cardGap) / 393;

  @override
  ConsumerState<CardReviewScreen> createState() => _CardReviewScreenState();
}

class _CardReviewScreenState extends ConsumerState<CardReviewScreen>
    with
        BusyStateMixin<CardReviewScreen>,
        CardReviewAddedImage<CardReviewScreen>,
        CardReviewRename<CardReviewScreen>,
        CardReviewScheduleSend<CardReviewScreen>,
        CardReviewCardSpeech<CardReviewScreen>,
        CardReviewCardEditing<CardReviewScreen> {
  late PageController _controller = _newController(0);

  /// 순서 변경 모드를 나오면 페이지 뷰가 새로 만들어진다. 이전 위치를 기억하면 카드
  /// 순서가 바뀐 뒤 엉뚱한 카드에 서 있으므로, 나오는 쪽이 서 있을 카드를 정해 준다.
  static PageController _newController(int page, {bool isWide = false}) =>
      PageController(
        initialPage: page,
        // 두 칸(가로 태블릿)은 카드가 칸 높이에 맞춰 한 장씩, 폰은 옆 카드가 걸침
        viewportFraction: isWide ? 1 : CardReviewScreen._viewportFraction,
        keepPage: false,
      );

  /// 지금 컨트롤러가 두 칸용인가 (회전으로 바뀌면 보던 카드에서 새로 만듦)
  bool _isControllerWide = false;

  void _syncControllerToLayout(bool isWide) {
    if (_isControllerWide == isWide) return;
    _isControllerWide = isWide;
    final previous = _controller;
    _controller = _newController(_currentIndex, isWide: isWide);
    // 그리는 중에 붙어 있는 컨트롤러를 바로 버리지 않음 (다음 프레임에)
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  /// 순서 변경 모드 (시안 1197:5798). 같은 화면이 모드로 바뀐다.
  var _reorderMode = false;

  /// 모드에 들어오는 순간의 순서 (마칠 때 바뀌었는지 견줌)
  ({List<ActionCard> steps, bool dirty})? _orderSnapshot;

  /// 모드에 들어올 때 보던 카드 자리 (순서 목록이 이 카드에서 시작)
  int _indexAtEnter = 0;

  /// 순서 바꾸기 모드에서 정면에 서 있는 카드 자리. 마치면 그 카드부터 이어 본다.
  int _reorderFocus = 0;

  /// 지금 보고 있는 카드 인덱스. `이 카드 수정하기`가 이 카드를 대상으로 한다.
  int _currentIndex = 0;

  /// 튀어나오기를 이미 한 카드 id (넘겨 갔다 돌아와도 다시 튀지 않게, 처음 한 번만)
  final _poppedCardIds = <String>{};

  final _coachKeys = CardReviewCoachKeys();

  @override
  void initState() {
    super.initState();
    // 첫 프레임 뒤: 소리 서비스 잡기, 만든 일과 그림 안내 (토스트는 Scaffold 가 선 뒤에 띄움)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      holdSpeechService();
      showMissingAiImageNoticeIfPending();
      _openRequestedCard();
    });
  }

  /// 특정 카드를 고치러 들어왔으면 그 카드로 넘기고 수정 시트를 엶
  void _openRequestedCard() {
    final stepId = ref.read(cardReviewFocusStepIdProvider.notifier).take();
    final steps = ref.read(routineFlowProvider).routine?.steps ?? const <ActionCard>[];
    final index = steps.indexWhere((card) => card.id == stepId);
    if (index < 0) return;
    setState(() => _currentIndex = index);
    if (_controller.hasClients) _controller.jumpToPage(index);
    editCard(steps[index]);
  }

  @override
  void dispose() {
    // 화면을 벗어나도 소리가 남으면 다음 화면까지 따라온다
    stopSpeech();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() => runBusy(_saveNow);

  /// 서버 임시저장 상태: 저장하면 승인되어 이룸이 기기로 감
  static const _draftStatus = 'PENDING_REVIEW';

  /// 다음 프레임에 페이지 수가 늘어난 뒤 그 카드로 간다.
  @override
  void showNewCard(int index) {
    setState(() => _currentIndex = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients) {
        _controller.animateToPage(
          index,
          duration: AppMotion.normal,
          curve: AppMotion.entry,
        );
      }
    });
  }

  /// 순서 변경 모드에 들어간다. 읽던 소리는 끊는다 — 카드가 움직이는데 이어 읽으면 어긋난다.
  void _enterReorder() {
    stopSpeech();
    setState(() {
      speakingId = null;
      _orderSnapshot = ref.read(routineFlowProvider.notifier).snapshotOrder();
      // 보던 카드에서 시작한다 — 아니면 늘 1번으로 돌아간다.
      _indexAtEnter = _currentIndex;
      _reorderFocus = _currentIndex;
      _reorderMode = true;
    });
  }

  /// `완료`·`✕`·뒤로 — 바꾼 순서를 두고 나온다 (서버에는 저장하기가 보냄). 바뀌었으면 짧게 알림
  void _finishReorder() {
    final steps = ref.read(routineFlowProvider).routine?.steps ?? const <ActionCard>[];
    final isOrderChanged = _isOrderChanged(_orderSnapshot?.steps, steps);
    _leaveReorder(_reorderFocus);
    if (isOrderChanged) {
      showElumToast(
        context,
        context.l10n.cardReviewReorderChangedToast,
        state: ElumStateKind.success,
      );
    }
  }

  /// 모드 동안 다른 도구를 누름 > 모드를 마치고 그 도구 실행 (눌러도 아무 일 없는 버튼 없음)
  void _runAfterLeavingReorder(VoidCallback runTool) {
    if (!_reorderMode) return runTool();
    _finishReorder();
    // 페이지 뷰가 다시 만들어진 다음 프레임에 (카드 고치기 대상 = 정면 카드)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) runTool();
    });
  }

  /// 들어올 때 순서 <-> 지금 순서 (카드 id 차례 비교)
  bool _isOrderChanged(List<ActionCard>? before, List<ActionCard> after) {
    if (before == null || before.length != after.length) return before != null;
    for (var index = 0; index < after.length; index++) {
      if (before[index].id != after[index].id) return true;
    }
    return false;
  }

  /// 모드를 나온다. 페이지 뷰는 새로 만들어지므로 [index] 카드에 세워 이어 본다.
  void _leaveReorder(int index) {
    final last = ref.read(routineFlowProvider).routine?.steps.length ?? 1;
    final page = index.clamp(0, last > 0 ? last - 1 : 0);
    final old = _controller;
    setState(() {
      _reorderMode = false;
      _orderSnapshot = null;
      _currentIndex = page;
      _controller = _newController(page);
    });
    // 이전 컨트롤러는 모드 동안 붙은 화면이 없다. 새 프레임이 그려진 뒤 치운다.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final routine = ref.watch(routineFlowProvider.select((flow) => flow.routine));
    final cards = routine?.steps ?? const <ActionCard>[];
    final routineId = routine?.id ?? '';
    final notifier = ref.read(routineFlowProvider.notifier);
    final hasScheduleTool = shouldShowScheduleTool;

    // 만들어진 카드가 없으면 확인할 것이 없다. 홈으로 돌려보낸다.
    if (cards.isEmpty) {
      return RoutineFlowScaffold(
        aurora: CardReviewScreen.aurora,
        child: CardReviewEmpty(
          // 같은 입력으로 다시 쏘면 서버가 같은 빈 일과를 돌려줄 수 있고 AI 비용도
          // 든다 — 흐름을 비우고 입력 첫 단계로 돌아간다.
          onRetry: () {
            notifier.reset();
            context.pushReplacement(Routes.routineInput);
          },
        ),
      );
    }

    // 가로 태블릿 두 칸: 왼쪽 머리 · 카드 | 오른쪽 보상 · 도구 · 저장 (#1457)
    final isWideLayout = context.layoutMetrics.hasTwoPanes;
    // 태블릿 세로: 폰 기둥 대신 화면 폭을 쓰는 한 열 (카드 크게 · 큰 버튼)
    final isTabletPortrait = context.layoutMetrics.isScaleOverridden && !isWideLayout;
    final isTabletLayout = isWideLayout || isTabletPortrait;
    _syncControllerToLayout(isTabletLayout);
    final saveButton = _buildSaveButton();
    // 크기 0 — 막은 루트 오버레이에 그린다. 모드가 바뀌어도 같은 자리에 둔다
    final coachMark = CardReviewCoachMark(
      keys: _coachKeys,
      cardCount: cards.length,
      hasScheduleTool: hasScheduleTool,
      canStart: !_reorderMode,
    );
    final headingBlock = _buildHeadingBlock(routine);
    final cardsView = _buildCardsView(
      cards: cards,
      routine: routine,
      routineId: routineId,
    );
    final rewardRow = _reorderMode
        ? const CardReviewReorderHint()
        : CardReviewRewardRow(
            reward: routine?.hasReward ?? false ? routine?.rewardDisplay : null,
            rewardLanguage: routine?.language ?? 'ko',
            onTap: () => context.push(Routes.routineReward, extra: true),
          );
    // 도구 크기: 폰 한 줄 · 태블릿 세로 큰 한 줄 · 가로 두 칸 큰 2×2
    final toolSize = isWideLayout
        ? CardReviewToolSize.largeGrid
        : isTabletPortrait
        ? CardReviewToolSize.largeRow
        : CardReviewToolSize.regular;
    final toolRow = _buildToolRow(cards: cards, hasScheduleTool: hasScheduleTool, size: toolSize);

    return RoutineFlowScaffold(
      // 순서 바꾸는 중에는 나가도 잃을 것이 없다 — 뒤로는 모드만 마친다(바꾼 순서 그대로).
      // 그 밖에는 카드를 만든 순간 서버에 임시저장으로 남는다 — 나가도 날아가지 않는다.
      // 홈에서 편집하러 온 이미 저장한 일과는 뺀 카드·바꾼 순서가 저장하기를 기다린다.
      leave: _reorderMode
          ? null
          : routine?.status == 'PENDING_REVIEW'
          ? RoutineLeave.draft
          // 뺀 카드나 바꾼 순서가 있을 때만 묻는다 (순서만 바꿨으면 그 말만)
          : RoutineLeave.ofEditing(
              hasRemovedCard: notifier.pendingRemovedStepIds.isNotEmpty,
              hasChangedOrder: notifier.hasPendingOrderChange,
            ),
      // 뒤로도 흐름을 떠난다 — 홈과 같이 묻고, 나가면 흐름을 연 화면(홈·임시저장)으로
      // 간다. 카드를 만든 뒤 흐름 안으로 되돌아가면 앞 화면들이 `남지 않아요` 라고
      // 사실과 다르게 말하고, 거기서 바꾼 보상·답은 다시 만들지 않아 버려진다.
      backLeavesFlow: true,
      onBack: _reorderMode ? _finishReorder : () => leaveRoutineFlow(context),
      topBar: _reorderMode
          ? CardReviewReorderTopBar(onClose: _finishReorder)
          : null,
      showDraftAction: !_reorderMode,
      // 나가는 길은 뒤로 · 임시저장 둘 (홈은 임시저장과 같은 일이라 뺌)
      isHomeVisible: false,
      onHelp: () => ref
          .read(cardReviewCoachProvider.notifier)
          .replay(cardCount: cards.length, hasScheduleTool: hasScheduleTool),
      // 코치마크 중 뒤로가기는 안내만 닫는다 (나가기 확인을 띄우지 않음)
      shouldIgnoreSystemBack: ref.watch(
        cardReviewCoachProvider.select((state) => state.isActive),
      ),
      // 태블릿은 저장 버튼이 배치 안에 (아래 고정 버튼 없음)
      bottomButton: isTabletLayout ? null : saveButton,
      aurora: CardReviewScreen.aurora,
      child: isTabletPortrait
          ? CardReviewTabletPortraitBody(
              coachMark: coachMark,
              heading: headingBlock,
              cards: cardsView,
              rewardRow: rewardRow,
              toolRow: toolRow,
              saveButton: saveButton,
              pageDots: _reorderMode ? null : CoachDots(count: cards.length, index: _currentIndex),
            )
          : isWideLayout
          ? CardReviewWideBody(
              coachMark: coachMark,
              heading: headingBlock,
              cards: cardsView,
              rewardRow: rewardRow,
              toolRow: toolRow,
              saveButton: saveButton,
              pageDots: _reorderMode ? null : CoachDots(count: cards.length, index: _currentIndex),
            )
          : Column(
              children: [
                coachMark,
                // 상단바(끝 111) → 머리 y=123 → 카드 y=161. 순서 모드는 머리가 없어도 같은 높이다.
                SizedBox(height: 12.h),
                headingBlock,
                SizedBox(height: 16.h),
                Expanded(child: cardsView),
                // 카드 끝 571 → 보상 줄 587
                SizedBox(height: 16.h),
                rewardRow,
                // 보상 줄 끝 633 → 도구 버튼 654
                SizedBox(height: 21.h),
                toolRow,
                // 하단 버튼 띠 위 흐림(16)에 도구 버튼 아랫부분이 가리지 않게
                SizedBox(height: ElumScaffold.bottomFadeHeight.h),
              ],
            ),
    );
  }


  /// 카드를 넘김: 수정 버튼의 대상도 바뀜
  void _onCardPageChanged(int index) => setState(() => _currentIndex = index);

}
