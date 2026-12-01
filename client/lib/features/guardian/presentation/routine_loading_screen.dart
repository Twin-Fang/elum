import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/layout/layout_context_ext.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_centered_headline.dart';
import '../../../core/widgets/elum_secondary_button.dart';
import '../../../core/widgets/gem_loading_centerpiece.dart';
import '../../../core/network/server_error_code.dart';
import '../../credit/application/credit_top_up_entry.dart';
import '../../credit/domain/credit_summary.dart';
import '../application/routine_notifier.dart';
import '../domain/routine_stage.dart';
import 'widgets/aurora_background.dart';
import 'lumi_peek.dart';
import 'routine_loading_stage_row.dart';
import 'widgets/routine_failure_body.dart';
import 'widgets/routine_flow_scaffold.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';
import '../application/routine_flow_state.dart';
import '../../../core/logger/app_logger.dart';

/// Figma `보호자_새로운 일과 만들기_로딩`.
///
/// 프레임이 둘이고 흐름의 서로 다른 자리에 놓인다 — [RoutineLoadingKind] 참조.
///
/// ```
/// 입력 → 보상 → prepare(262:4569) → 추가질문 → generate(262:4703) → 카드확인
/// ```
///
/// 보상이 입력 바로 다음이다 (Figma 섹션 `1049:4654`).
///
/// 단순 스피너 대신 3단계를 하나씩 체크해 **무엇을 하고 있는지** 보여준다.
/// 단계 전진(연출)과 서버 응답은 별개다. 응답이 빠르면 [RoutineStage.hold]를 다 채울 때까지
/// 기다리고, 늦으면 마지막 단계에 머문다. 결과가 없는데 넘기지 않고 가짜 100%도 없다.
class RoutineLoadingScreen extends ConsumerStatefulWidget {
  const RoutineLoadingScreen({super.key, required this.kind});

  /// 어느 로딩 화면인가 — 문구·진행률·다음 목적지가 여기서 갈린다
  final RoutineLoadingKind kind;

  /// 로딩 화면의 배경 색 — 시안이 둘을 다르게 칠했다.
  ///
  /// 준비(262:4569)는 옅은 연보라, 생성(262:4703)은 연두·산호다. 같은 뼈대라도
  /// 색이 달라야 "지금 두 번째 기다림"이라는 것이 보인다.
  static AuroraTone auroraOf(RoutineLoadingKind kind) => switch (kind) {
    RoutineLoadingKind.prepare => AuroraTone.preparing,
    RoutineLoadingKind.generate => AuroraTone.generating,
  };

  @override
  ConsumerState<RoutineLoadingScreen> createState() =>
      _RoutineLoadingScreenState();
}

class _RoutineLoadingScreenState extends ConsumerState<RoutineLoadingScreen> {
  /// 지금까지 드러난 스텝 수. 0이면 아무것도 안 보인다.
  ///
  /// 인덱스가 아니라 **개수**로 센다. 마지막 스텝까지 드러난 뒤에도
  /// 계속 대기할 수 있어야 하는데, 인덱스면 "다 끝났다"와 구분이 안 된다.
  var _revealed = 0;

  /// 스텝 노출이 전부 끝났는지. 화면을 넘길 수 있는 조건 중 하나다.
  var _stagesDone = false;

  /// 실제 작업(서버 응답)이 끝났는지. 나머지 한 조건이다.
  var _workDone = false;

  /// 화면을 이미 넘겼는가. 두 조건이 거의 동시에 충족될 때
  /// 양쪽에서 각각 넘겨 화면이 두 번 쌓이는 것을 막는다.
  var _navigated = false;

  /// 결과가 와서 넘어가기 직전인가 (카드 생성만): 100% 와 보석 반짝임 한 번을 보여 줌
  var _isComplete = false;

  /// 뒤로가기로 떠났는가: 반짝임을 보여 주는 동안 떠났으면 다음 화면을 올리지 않음
  var _hasLeft = false;

  /// 결과를 기다리는 상한. 무한 로딩을 두지 않는다 (카드 생성은 요청이 살아 있는 동안 에러로 바꾸지 않음).
  Timer? _deadline;

  /// 결과가 온 뒤에도 한 줄을 보여주는 최소 시간.
  ///
  /// 0으로 두면 세 줄이 한 프레임에 스쳐 지나가 무엇을 했는지 읽을 수 없다.
  static const _minVisible = Duration(milliseconds: 300);

  /// 대기를 쪼개는 간격. 통째로 기다리면 도중에 결과가 와도 깨어나지 못한다.
  static const _tick = Duration(milliseconds: 100);

  /// 카드 생성 결과가 온 뒤 진행률 (%)
  static const _completePercent = 100;

  // 가운데 보석 (#1548): 제목 > 진행률 > 보석 > 체크리스트 세로 리듬 (852 높이 기준 y)
  // 제목 y, 보석 상자 위 y · 한 변, 체크리스트 y
  static const _titleTopY = 225.0;
  static const _gemTopY = 315.0;
  static const _gemBoxSize = 300.0;
  static const _checklistTopY = 625.0;

  @override
  void initState() {
    super.initState();
    _revealStages();
    _deadline = Timer(AppConfig.loadingMaxWait, _onTimeout);
    // initState에서 provider를 건드리면 "빌드 중 수정" 오류가 난다.
    // 첫 프레임이 끝난 뒤로 미룬다.
    WidgetsBinding.instance.addPostFrameCallback((_) => _runWork());
  }

  @override
  void dispose() {
    _deadline?.cancel();
    super.dispose();
  }

  /// 상한을 넘겼다 — 기다리기를 그만두고 에러 코드와 재시도를 보여준다.
  /// 카드 생성 요청과 시간 초과 뒤 재확인이 살아 있으면 기다림 화면을 유지한다:
  /// 곧 결과가 오거나, 끝내 못 받았을 때 notifier 가 진짜 실패로 바꾼다
  void _onTimeout() {
    if (!mounted || _navigated || _workDone) return;
    final notifier = ref.read(routineFlowProvider.notifier);
    if (widget.kind == RoutineLoadingKind.generate && notifier.isCreatingRoutine) return;
    notifier.failOnTimeout();
  }

  /// 스텝을 하나씩 드러낸다. 각자 정해진 [RoutineStage.hold]만큼 머문다.
  ///
  /// `Timer.periodic`이 아니라 순차 `await`인 이유 — 스텝마다 시간이 다르다.
  /// 주기 타이머로는 4·3·4초를 표현할 수 없다.
  Future<void> _revealStages() async {
    for (final stage in widget.kind.stages) {
      if (!mounted) return;
      setState(() => _revealed++);
      await _hold(stage.hold);
    }
    if (!mounted) return;

    _stagesDone = true;
    _tryNavigate();
  }

  /// 한 줄이 머무는 시간. **결과가 이미 왔으면 남은 시간을 채우지 않는다**.
  ///
  /// 고정 시간을 통째로 기다리면 서버가 빨리 답해도 연출이 사용자를 붙잡는다.
  ///
  /// 그렇다고 0으로 만들지는 않는다 — [_minVisible]만큼은 보여준다.
  Future<void> _hold(Duration full) async {
    var waited = Duration.zero;
    while (waited < full) {
      if (!mounted) return;
      if (_workDone && waited >= _minVisible) return;
      await Future<void>.delayed(_tick);
      waited += _tick;
    }
  }

  /// 이 화면이 담당하는 작업을 수행한다.
  ///
  /// 카드 생성은 더 이상 로컬 폴백으로 흡수되지 않는다. 실패하면 notifier가
  /// [RoutineFlowStep.error]로 전환하고, 이 화면은 에러 UI(코드+재시도)를 띄운다.
  Future<void> _runWork() async {
    final notifier = ref.read(routineFlowProvider.notifier);

    switch (widget.kind) {
      case RoutineLoadingKind.prepare:
        // 응답이 빨라도 체크리스트 연출을 최소 시간 보여준다
        await Future<void>.delayed(AppConfig.prepareMinimumWait);
        await notifier.askQuestion();

      case RoutineLoadingKind.generate:
        await _generateCards(notifier);
    }

    if (!mounted) return;

    // 생성 실패면 다음 화면으로 넘기지 않는다 — 에러 UI가 이 화면에 그대로 뜬다.
    if (ref.read(routineFlowProvider).step == RoutineFlowStep.error) return;

    _workDone = true;
    _tryNavigate();
  }

  /// 실패 후 재시도 — 이 화면이 맡은 일을 다시 한다.
  ///
  /// 준비 로딩은 **질문을 다시 받는다**. 카드 생성 재시도로 이으면 질문을
  /// 건너뛰고 카드를 만든다. 생성 로딩은 AI(`POST /api/routines`)를 다시 호출한다.
  /// 연출(스텝 노출)은 이미 끝났을 수 있으므로 다시 돌려 로딩감을 준다.
  Future<void> _retry() async {
    _deadline?.cancel();
    _deadline = Timer(AppConfig.loadingMaxWait, _onTimeout);
    setState(() {
      _revealed = 0;
      _stagesDone = false;
      _workDone = false;
    });
    _revealStages();
    final notifier = ref.read(routineFlowProvider.notifier);
    switch (widget.kind) {
      case RoutineLoadingKind.prepare:
        await notifier.retryQuestion();
      case RoutineLoadingKind.generate:
        await notifier.retryGenerate();
    }
    if (!mounted) return;
    if (ref.read(routineFlowProvider).step == RoutineFlowStep.error) return;
    _workDone = true;
    _tryNavigate();
  }

  /// 크레딧 부족 > 크레딧 더 받기 시트. 광고로 받으면 받은 순간 창의 `이어서 만들기` 가 이 화면의 다시 하기
  Future<void> _openCreditTopUp() => openCreditTopUpAfterShortage(
    context,
    ref,
    retry: (
      label: context.l10n.creditTopUpRoutineContinue,
      run: () async {
        if (mounted) await _retry();
      },
    ),
  );

  /// 카드 생성. **`POST /api/routines`는 AI 호출이라 한 번이 곧 비용이다.**
  ///
  /// notifier에도 가드가 있지만 여기서 한 번 더 막는다 — 이 화면이 재생성되면
  /// `initState`가 다시 돌아 요청이 겹쳐 나간다.
  Future<void> _generateCards(RoutineFlowNotifier notifier) async {
    final flow = ref.read(routineFlowProvider);

    // 이미 만들어 둔 결과가 있으면 재요청하지 않는다.
    // 연출은 그대로 두고 넘어가기만 한다 — 스텝을 건너뛰지 않는다.
    if (flow.routine != null) {
      AppLogger.info(
        '[cost] loading screen rebuilt : cards already exist, request skipped',
      );
      return;
    }

    await notifier.generateCards();
  }

  /// 두 조건이 **모두** 충족됐을 때만 넘어간다.
  ///
  /// 연출이 끝나도 결과가 없으면 기다리고, 결과가 와도 연출이 남았으면 기다린다.
  /// 카드 생성은 넘기기 전 100% 와 보석 반짝임을 한 번 보여 준다.
  Future<void> _tryNavigate() async {
    if (_navigated || !_stagesDone || !_workDone || !mounted) return;
    _navigated = true;

    // 카드 생성 끝: 실제 결과가 온 뒤라 100% 가 참 > 보석 반짝임이 퍼지는 동안만 머묾 (준비는 질문이 이어져 바로 넘김)
    if (widget.kind == RoutineLoadingKind.generate) {
      setState(() => _isComplete = true);
      if (!AppMotion.isReducedMotionOf(context)) await Future<void>.delayed(AppMotion.celebrationEntrance);
      if (!mounted || _hasLeft) return;
    }

    context.pushReplacement(switch (widget.kind) {
      RoutineLoadingKind.prepare =>
        _hasQuestions
            ? Routes.routineQuestion
            // 물을 것이 없으면 질문 화면을 거치지 않고 바로 카드를 만든다.
            // 보상은 이미 앞에서 정했다. 질문 화면을 한 프레임 띄웠다
            // 넘기면 배경이 파랑 쪽으로 번지다 되돌아와 색이 한 번 출렁인다.
            : Routes.routineGenerating,
      RoutineLoadingKind.generate => Routes.routineReview,
    });
  }

  /// 받아 온 질문 중 보호자에게 물을 것이 있는가.
  /// 도움 목표에 준비물(PREPARE_*)이 없으면 서버가 빈 배열을 준다.
  bool get _hasQuestions =>
      ref.read(routineFlowProvider).question?.askable.isNotEmpty ?? false;

  /// 뒤로가기 — 기다리다 그만두고 이전 화면으로 돌아간다.
  ///
  /// `_navigated`를 먼저 세워, 뒤늦게 도착한 응답이 사용자가 떠난 화면 위로
  /// 다음 화면을 밀어 올리는 것을 막는다. 작업 자체는 취소하지 않는다 —
  /// 이미 나간 AI 요청은 되돌릴 수 없고, 결과는 상태에 남아 재진입 시 쓰인다.
  void _handleBack() {
    _navigated = true;
    _hasLeft = true;
    context.popOrHome();
  }

  /// 지금 보여줄 진행률 — 마지막으로 드러난 스텝의 값 (카드 생성 결과가 오면 100).
  int get _percent {
    if (_isComplete) return _completePercent;
    if (_revealed == 0) return widget.kind.stages.first.percent;
    return widget.kind.stages[_revealed - 1].percent;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final stages = widget.kind.stages;

    // 카드 생성이 실패하면 무한 로딩 대신 에러 UI를 띄운다(docs 예외처리 규칙).
    // 재시도는 로컬 가짜 일과가 아니라 AI를 다시 호출한다.
    final flow = ref.watch(routineFlowProvider);
    if (flow.step == RoutineFlowStep.error) {
      final blocked = isCreditBlockingCode(flow.errorCode);
      // 크레딧 부족만 받아서 풀 수 있음 (진행 중 · 동결은 크레딧을 받아도 같음) > 주 버튼이 `크레딧 더 받기`
      final canTopUp = flow.errorCode == ServerErrorCode.aiCreditInsufficient.wire;
      // 입력에 할 행동이 없다: 오류가 아니라 안내. 다시 해도 같아 적은 글이 남은 입력 화면으로 보낸다
      final needsBetterInput =
          flow.errorCode == ServerErrorCode.routineInputNotActionable.wire;
      // 서버 문구가 있으면 그대로 띄운다 — 앱이 다시 쓰면 서버에서 고쳐도 이전 문구가 나온다.
      // 서버에 닿지도 못했으면 인터넷을 확인하라고 한다.
      final description = switch (flow.errorMessage?.trim()) {
        final message? when message.isNotEmpty => message,
        _ => flow.errorHint ?? context.l10n.commonRetryLater,
      };
      return RoutineFlowScaffold(
        aurora: RoutineLoadingScreen.auroraOf(widget.kind),
        onBack: _handleBack,
        // 만들지 못했으니 서버에 남은 것이 없다 (T5). 뒤로는 흐름 안 한 칸이라 묻지 않는다.
        leave: RoutineLeave.discard,
        // 버튼은 다른 흐름 화면처럼 시안 자리(y=675)에 고정한다.
        // 크레딧 부족·진행 중·동결은 다시 해도 같다 — 홈으로가 주 버튼이다.
        bottomButton: ElumButton(
          label: needsBetterInput
              ? context.l10n.routineLoadingEditInput
              : canTopUp
              ? context.l10n.creditGetMore
              : blocked
              ? context.l10n.routineLoadingHome
              : context.l10n.routineLoadingRetry,
          onPressed: needsBetterInput
              ? () => context.go(Routes.routineInput)
              : canTopUp
              ? _openCreditTopUp
              : blocked
              ? () => context.go(Routes.guardian)
              : _retry,
        ),
        // 다시 해도 같은 실패가 반복될 때 빠져나갈 길. 같은 무게의 버튼으로 두지 않는다.
        // 크레딧 부족은 받으러 가지 않을 때 홈으로 나갈 길로 둔다
        belowButton: blocked && !canTopUp
            ? null
            : ElumSecondaryButton(
                label: context.l10n.routineLoadingHome,
                onTap: () => context.go(Routes.guardian),
              ),
        child: RoutineFailureBody(
          // 준비 로딩은 질문을 받다 실패한 것이다 — 카드는 아직 시작도 안 했다.
          // 크레딧 때문에 막힌 것은 AI 가 실패한 것이 아니다 — "만들지 못했어요"라고
          // 하면 다시 하면 될 줄 안다. 이유는 서버 문구가 말한다.
          message: needsBetterInput
              ? context.l10n.routineLoadingInputNeededTitle
              : blocked
              ? context.l10n.routineLoadingBlockedTitle
              : switch (widget.kind) {
                  RoutineLoadingKind.prepare =>
                    context.l10n.routineLoadingPrepareFailed,
                  RoutineLoadingKind.generate =>
                    context.l10n.routineLoadingGenerateFailed,
                },
          description: description,
          errorCode: needsBetterInput ? null : flow.errorCode,
        ),
      );
    }

    // ⚠️ Figma는 요소를 **절대 좌표**로 둔다(852 높이 기준).
    //
    // Column + Spacer로 남는 공간을 배분하면 체크리스트가 화면 바닥에 붙어
    // 시안과 전혀 달라진다 — 실제로 그렇게 만들었다가 아래로 박혔다.
    // 좌표를 그대로 옮기고 `.h`로 환산해 기기 높이에 맞춘다.
    //
    // 상단바(뒤로가기·홈)를 [RoutineFlowScaffold]가 이미 그리므로,
    // 그만큼(약 111) 뺀 값이 이 영역 안에서의 y가 된다.
    const topBarH = 111.0;

    return RoutineFlowScaffold(
      aurora: RoutineLoadingScreen.auroraOf(widget.kind),
      // 홈으로 떠날 때만 묻는다 — 뒤로는 기다리기를 그만두고 흐름 안 한 칸 돌아가는
      // 것이라 잃을 것이 없다. 생성 중에 떠나면 요청은 서버에서 끝까지 가서
      // 임시저장으로 남는다. 준비 중이면 아직 아무것도 없다.
      leave: switch (widget.kind) {
        RoutineLoadingKind.prepare => RoutineLeave.discard,
        RoutineLoadingKind.generate => RoutineLeave.draftWhenReady,
      },
      // Figma 262:4575 · 262:4709 — 두 로딩 프레임 모두 뒤로가기를 둔다.
      // 되돌릴 수 없다는 이유로 숨겼다가 시안과 어긋났다.
      // 오래 기다리는 화면이라 빠져나갈 길이 없으면 갇힌 느낌을 준다.
      onBack: _handleBack,
      // 태블릿에서 루미가 창 가장자리까지 나가도록 자르지 않는다 (폰은 화면이 곧 가장자리)
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 루미는 두 화면 모두 y=398에 있고 **좌우만 반대**다.
          // 준비(262:4569)는 왼쪽 밖으로 31, 생성(262:4703)은 오른쪽 밖으로 37
          // 걸친다. **덤프 좌표(y=383)가 아니라** 시안 export에 겹쳐 맞춘 값이다 —
          // 그룹 상자에 그려지지 않는 여백이 붙어 있다.
          //
          // 태블릿은 폰 비율 열 양옆만큼 넓혀 창 가장자리에서 엿보게 한다.
          Positioned(
            top: (398 - topBarH).h,
            left: -context.frameSideOverhang,
            right: -context.frameSideOverhang,
            child: LumiPeek(side: widget.kind.lumiSide),
          ),

          // 제목 > 진행률. 작은 반짝이 아이콘은 가운데 보석이 대신함 (#1548)
          Positioned(
            top: (_titleTopY - topBarH).h,
            left: 0,
            right: 0,
            child: Column(
              children: [
                ElumCenteredHeadline(
                  title: widget.kind.title,
                  titleStyle: context.typo.promptTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                // 시안 간격은 12다 (제목 바닥 351 → 진행률 363).
                SizedBox(height: space.sm),
                // 진행률 숫자(70 → 80 등)가 단계마다 튀지 않게 세면서 올라간다.
                // 진행 중임을 알리는 스피너는 [RoutineLoadingStageRow]가 보여준다.
                // 글자색은 체크리스트 끝난 줄과 같은 진하기 (오로라 위 40% 잉크는 너무 옅어 안 읽힘)
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: _percent.toDouble()),
                  duration: AppMotion.slow,
                  curve: AppMotion.decelerate,
                  builder: (context, value, _) => Text(
                    context.l10n.routineLoadingPercent(value.round()),
                    style: context.typo.promptBody.copyWith(
                      color: colors.stageDone,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 가운데 보석: 진행률만큼 빛이 차고, 카드 생성이 끝나면 반짝임 한 번.
          // 한 변은 폭 · 높이 중 작은 비율(.r)로 > 태블릿 가로에서도 체크리스트와 겹치지 않음
          Positioned(
            top: (_gemTopY - topBarH).h,
            left: 0,
            right: 0,
            child: Center(
              child: GemLoadingCenterpiece(
                size: _gemBoxSize.r,
                progress: _percent / _completePercent,
                isComplete: _isComplete,
              ),
            ),
          ),

          // 체크리스트 — Figma x=54 (y 는 보석 아래로 내림, #1548). 줄 간격 34.
          // 좌측 정렬해야 체크 아이콘이 한 줄로 선다.
          //
          // **오른쪽은 54로 묶지 않는다.** 시안 첫 줄이 x=353까지 가는데(폭 299)
          // 양쪽 54면 285밖에 안 남아 `…가려 / 요`로 꺾이고, 그 아래 두 줄까지
          // 통째로 밀린다. 화면 밖으로 나가지 않을 만큼만 남긴다.
          Positioned(
            top: (_checklistTopY - topBarH).h,
            left: 54.w,
            right: space.screenH.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, stage) in stages.indexed) ...[
                  if (index > 0) SizedBox(height: 14.h),
                  RoutineLoadingStageRow(
                    stage: stage,
                    // 뒤에 드러난 스텝이 있거나 결과가 왔으면 끝난 것
                    isDone: index < _revealed - 1 || _isComplete,
                    isVisible: index < _revealed,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
