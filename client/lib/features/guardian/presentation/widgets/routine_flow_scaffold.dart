import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'routine_flow_top_bar.dart';

import '../../../../core/l10n/current_l10n.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/collapse_while_keyboard_open.dart';
import '../../../../core/widgets/elum_dialog.dart';
import '../../../../core/widgets/elum_scaffold.dart';
import '../../../../core/widgets/elum_toast.dart';
import 'aurora_background.dart';
import 'routine_flow_backdrop.dart';
import '../../application/routine_providers.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/widgets/elum_danger_confirm_dialog.dart';

/// 일과 만들기 흐름의 공통 뼈대.
///
/// 흐름 화면(입력·로딩·추가질문·보상·카드확인)이 같은 상단 버튼을 공유한다.
/// 배경은 흐름이 **한 장**([RoutineFlowBackdrop])을 함께 쓰고, 여기서는 그 위에
/// 투명하게 선다. 화면마다 [AuroraBackground]를 그리면 전환마다 새로
/// 만들어져 움직임이 튀고, 색이 다른 화면이 경계선째 밀려 들어온다.
///
/// Figma는 뒤로가기(x=24)와 홈(x=72)을 나란히 둔다. 홈은 흐름을 중간에
/// 빠져나가는 길이다 — 일과 만들기는 단계가 길어 되돌아갈 방법이 필요하다.
class RoutineFlowScaffold extends ConsumerWidget {
  const RoutineFlowScaffold({
    super.key,
    required this.child,
    this.onBack,
    this.bottomButton,
    this.aboveButton,
    this.aurora = AuroraTone.input,
    this.leave,
    this.backLeavesFlow = false,
    this.belowButton,
    this.topBar,
    this.showDraftAction = false,
    this.onHelp,
    this.shouldIgnoreSystemBack = false,
    this.shouldFollowKeyboard = false,
    this.isHomeVisible = true,
    this.shouldBodyAvoidKeyboard = false,
  });

  /// 상단바 홈을 그리는가. 카드 확인은 임시저장 그림 버튼과 같은 길이라 홈을 빼고 하나만 둠
  final bool isHomeVisible;

  final Widget child;

  /// null이면 뒤로가기를 그리지 않는다 (되돌릴 수 없는 단계)
  final VoidCallback? onBack;

  /// 하단 고정 CTA. 로딩 화면에는 없다.
  final Widget? bottomButton;

  /// CTA **위**에 붙는 부가 줄 (그림 방식 알약, 도움말 링크). CTA 와의 간격까지 포함해 넘긴다.
  /// 키보드가 열려 있는 동안 접혀 하단 묶음이 CTA 하나로 줄어든다
  final Widget? aboveButton;

  /// 배경 글로우의 색. **Figma에 Gradient가 없는 화면은 [AuroraTone.none]으로 끈다.**
  ///
  /// 글로우는 입력 화면(238:1643의 Gradient 238:1728)을 재현한 것이라
  /// 모든 화면에 있는 배경이 아니다. 카드확인(262:5124)은 단색 배경뿐이고,
  /// 보상 설정(1082:4709)은 분홍이다.
  ///
  /// ⚠️ 흐름 배경([RoutineFlowBackdrop]) 위에서는 이 값으로 그리지 않는다 —
  /// 라우터가 위치로 색을 정한다(`routineFlowToneOf`). 여기 값은 흐름 밖에서
  /// 단독으로 열렸을 때(테스트·대조 렌더) 쓴다. 두 값이 같은지는
  /// `routine_flow_backdrop_test`가 본다.
  final AuroraTone aurora;

  /// 상단바를 통째로 바꾼다. null 이면 뒤로가기 + 홈이다.
  ///
  /// 순서 변경 모드(시안 1197:5798)는 `✕` 와 가운데 제목이라 뒤로·홈이 없다.
  /// 높이는 기본 상단바와 **같아야** 한다 — 다르면 모드를 바꿀 때 화면이 출렁인다.
  final Widget? topBar;

  /// 상단바 오른쪽에 `임시저장` 을 둔다 (시안 1173:5589).
  ///
  /// 누르면 홈 버튼과 같다 — [leave] 로 나간다 (임시저장 일과는 묻지 않고 토스트). 임시저장은 이미 서버에 남아 있어
  /// 저장 동작이 따로 없고, 그래서 나가기와 같은 길로 보낸다.
  final bool showDraftAction;


  /// CTA **아래**에 붙는 빠져나가는 길 (`나중에 할게요`). [ElumScaffold]와 같은 자리 (CTA 아래 12, 마지막 버튼 아래 22)
  /// 키보드가 열려 있는 동안 접힘
  final Widget? belowButton;

  /// 상단바 `?` (사용법 다시 보기). null 이면 없다
  final VoidCallback? onHelp;

  /// 시스템 뒤로가기를 이 뼈대가 무시하는가 (나가기 확인도 띄우지 않음).
  /// 코치마크가 떠 있을 때: 뒤로가기는 코치마크의 PopScope 가 받아 안내만 닫는다
  final bool shouldIgnoreSystemBack;

  /// 키보드가 올라오면 하단 CTA 줄이 키보드 바로 위로 따라 올라가는가 (일과 입력)
  /// 배경은 키보드에 밀리지 않게 스캐폴드가 늘지 않으므로 CTA 아래 여백으로 띄움
  final bool shouldFollowKeyboard;

  /// 키보드가 CTA 를 따라 올리지 않는 화면에서 본문(스크롤 칸)만 키보드 위로 줄이는가 (직접 입력 칸이 있는 추가 질문, 보상, #1567)
  /// 본문이 스크롤 칸인 화면만 켠다. 고정 배치 화면은 줄이면 넘침
  final bool shouldBodyAvoidKeyboard;

  /// CTA 하단(741) ↔ 보조 버튼(753) 간격 (`ElumScaffold`와 같다, #1401)
  static const _belowGap = 12.0;


  /// 여기서 흐름을 떠나면 무엇이 남는가 — 나가기 전에 그것을 말하고 묻는다.
  /// null 이면 잃을 것이 없어 묻지 않는다.
  ///
  /// 카드 생성은 30초 넘게 걸려 중간에 나가면 되돌릴 수 없다. 다만 카드를 만든 뒤에는
  /// 서버에 임시저장으로 남으므로 `사라져요`라고 하면 사실이 아니다 — 시점마다 [RoutineLeave]가 다르다.
  /// 뒤로가기·홈·시스템 뒤로가기(제스처)를 모두 잡는다. 잃을 것이 없으면 null 로 둔다.
  final RoutineLeave? leave;

  /// 뒤로가 **흐름을 떠나는가**.
  ///
  /// false(기본)면 뒤로는 흐름 안에서 한 칸 돌아가는 것이다 — 적은 것이 그대로
  /// 남으므로 **묻지 않는다.** 보상·추가 질문·로딩이 그렇다. 떠나는 것은 홈뿐이라
  /// 홈만 [leave] 를 묻는다.
  ///
  /// true 면 뒤로도 떠나는 것이다 — 홈과 똑같이 묻고, 나가면 [onBack] 이 흐름을
  /// 통째로 닫는다([leaveRoutineFlow]). 카드 확인이 그렇다. 거기서 한 칸 돌아가면
  /// 이미 임시저장에 있는 일과를 두고 추가 질문 화면이 `남지 않아요` 라고 겁을 주고,
  /// 되돌아가 바꾼 보상·답은 생성 막음에 걸려 조용히 버려진다(E2E 2차 D1·D2).
  /// 기기 뒤로·스와이프도 화살표와 같은 길을 간다.
  final bool backLeavesFlow;

  /// 나가도 되는지 묻는다. 물어보지 않기로 했으면 그대로 통과시킨다.
  ///
  /// 임시저장에 남기고 나가면 목록을 다시 받는다 — 카드 확인에서 문장을 고쳤을 수
  /// 있고, 안 받으면 임시저장 화면이 이전 목록을 보여준다.
  ///
  /// **나간 다음 프레임에 받는다.** 지금은 돌아갈 화면(임시저장·홈)이 이 화면 아래에
  /// 가려져 구독을 쉬고 있다. 쉬는 동안 목록을 무효화하면, 그 화면이 다시 보이는
  /// 순간 파생 목록이 빌드 도중에 다시 그리라고 요청해 디버그에서
  /// `markNeedsBuild() called during build` 가 난다 (실제로 났다).
  Future<bool> _mayLeave(
    BuildContext context,
    WidgetRef ref, {
    required bool back,
  }) async {
    final kind = leave;
    if (kind == null || (back && !backLeavesFlow)) return true;
    final container = ProviderScope.containerOf(context, listen: false);
    // 이미 임시저장에 있는 카드 확인은 묻지 않고 나감 + 토스트 (잃는 것 없음)
    if (kind == RoutineLeave.draft) {
      showElumToast(context, context.l10n.routineLeaveDraftSavedToast);
      WidgetsBinding.instance.addPostFrameCallback((_) => container.refreshRoutines());
      return true;
    }
    // 대기 중인 편집이 없으면 묻지 않고 나감 (고친 문장이 목록에 보이게 목록은 다시 받음)
    if (kind == RoutineLeave.editNothingPending) {
      WidgetsBinding.instance.addPostFrameCallback((_) => container.refreshRoutines());
      return true;
    }
    final ok = await confirmLeaveRoutineFlow(context, kind);
    if (ok && kind != RoutineLeave.discard) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => container.refreshRoutines(),
      );
    }
    return ok;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;

    return PopScope(
      // 시스템 뒤로가기(제스처·버튼)를 여기서 잡는다. 한 칸 돌아가는 뒤로는 그냥
      // 보내고, 흐름을 떠나는 뒤로만 붙잡아 화살표와 같은 길([onBack])로 보낸다.
      canPop: !backLeavesFlow,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || shouldIgnoreSystemBack) return;
        final ok = await _mayLeave(context, ref, back: true);
        if (!ok || !context.mounted) return;
        dismissKeyboard();
        final back = onBack;
        back == null ? leaveRoutineFlow(context) : back();
      },
      child: _scaffold(context, ref, space),
    );
  }

  /// 마지막 버튼 아래 여백: 홈 표시줄 위 22 (앱 공통 버튼 띠)
  /// 키보드를 따라가는 화면: 키보드 바로 위 [AppSpacing.sm], 키보드가 닫히면 홈 표시줄 위 22 (둘 중 큰 값 > 내려오는 동안 끊김 없음)
  double _bottomGapBelowButton(BuildContext context, AppSpacing space) {
    final restingGap = ElumScaffold.bottomButtonToSafeArea.h;
    if (!shouldFollowKeyboard) return restingGap;
    final keyboardGap = MediaQuery.viewInsetsOf(context).bottom + space.sm;
    final restingGapWithHomeIndicator = MediaQuery.viewPaddingOf(context).bottom + restingGap;
    return math.max(keyboardGap, restingGapWithHomeIndicator);
  }

  Widget _scaffold(BuildContext context, WidgetRef ref, AppSpacing space) {
    // 흐름 배경 위라면 바탕을 칠하지 않는다 — 배경이 비쳐야 색이 번지는 게 보인다.
    final onBackdrop = RoutineFlowBackdrop.isPresent(context);

    return Scaffold(
      backgroundColor: onBackdrop
          ? Colors.transparent
          : context.colors.background,
      // 키보드가 올라와도 배경이 밀려 찌그러지지 않게 한다
      resizeToAvoidBottomInset: false,
      // 빈 곳을 누르면 키보드 내림 (ElumScaffold 와 같음, 칸 자신의 탭은 가로채지 않음, #1567)
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: dismissKeyboard,
        excludeFromSemantics: true,
        child: Stack(
          children: [
            if (!onBackdrop && aurora != AuroraTone.none)
              Positioned.fill(child: AuroraBackground(tone: aurora)),
            // 키보드 비움은 SafeArea 바깥에서 (안쪽은 padding 이 지워져 버튼 띠 몫을 못 읽음)
            _KeyboardAvoidingBody(
              isEnabled: shouldBodyAvoidKeyboard,
              child: SafeArea(
                child: Column(
                  children: [
                    topBar ??
                        RoutineFlowTopBar(
                          showDraft: showDraftAction,
                          onHelp: onHelp,
                          onDraft: () async {
                            final ok = await _mayLeave(
                              context,
                              ref,
                              back: false,
                            );
                            if (ok && context.mounted) {
                              context.go(Routes.guardian);
                            }
                          },
                          onBack: onBack == null
                              ? null
                              : () async {
                                  if (!await _mayLeave(
                                    context,
                                    ref,
                                    back: true,
                                  )) {
                                    return;
                                  }
                                  dismissKeyboard();
                                  onBack!();
                                },
                          onHome: isHomeVisible
                              ? () async {
                                  final ok = await _mayLeave(
                                    context,
                                    ref,
                                    back: false,
                                  );
                                  if (ok && context.mounted) {
                                    context.go(Routes.guardian);
                                  }
                                }
                              : null,
                        ),
                    // 버튼 띠가 있으면 본문이 띠 위 16 그라데이션 밑으로 흐려지며 지나감 (ElumScaffold 와 같은 띠, design-language §4-9)
                    // 키보드가 열리면 띠가 화면 가운데로 올라와 흐림이 오로라 위에 가로 줄로 남아서 흐림만 뺌
                    // 본문은 늘 같은 Stack 안에 둠 (키보드 상태로 위젯 종류가 바뀌면 입력칸이 다시 만들어져 키보드 연결이 끊김)
                    Expanded(
                      child: bottomButton == null
                          ? child
                          : Stack(
                              children: [
                                Positioned.fill(child: child),
                                if (MediaQuery.viewInsetsOf(context).bottom <= 0)
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    height: ElumScaffold.bottomFadeHeight.h,
                                    child: IgnorePointer(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              context.colors.background.withValues(alpha: 0),
                                              context.colors.background,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // 하단 버튼은 Scaffold 아래 칸에: 토스트(떠 있는 SnackBar)가 버튼을 덮지 않고 그 위로 뜸 (#1566)
      // extendBody: 흐름 배경(오로라)은 버튼 뒤까지 그대로, 본문 SafeArea 는 버튼 높이만큼 비움
      extendBody: true,
      bottomNavigationBar: bottomButton == null
          ? null
          : SafeArea(
              top: false,
              // 키보드를 따라가는 화면은 홈 표시줄 몫을 아래 여백에 직접 넣음 (SafeArea 가 키보드 위에도 홈 표시줄 높이를 더해 버튼이 키보드에서 떠 보임)
              bottom: !shouldFollowKeyboard,
              // 세로 크기는 버튼 띠만큼 (아래 칸은 화면 높이까지 늘어날 수 있음)
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      space.buttonMarginH,
                      0,
                      space.buttonMarginH,
                      _bottomGapBelowButton(context, space),
                    ),
                    child: aboveButton == null && belowButton == null
                        ? bottomButton
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 부가 줄은 키보드가 열리면 접힘 (주 버튼은 같은 자리에서 그대로)
                              if (aboveButton != null)
                                CollapseWhileKeyboardOpen(child: aboveButton!),
                              bottomButton!,
                              if (belowButton != null)
                                CollapseWhileKeyboardOpen(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(height: _belowGap.h),
                                      belowButton!,
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// 화면을 닫기 직전에 키보드를 내린다.
///
/// **iOS는 입력칸이 포커스를 쥔 채 라우트가 닫히면 키보드를 그대로 둔다.** 홈으로
/// 돌아왔는데 키보드가 화면 아래를 덮고 있어 빈 곳을 한 번 눌러야 사라진다.
/// 안드로이드는 대개 알아서 내려 주므로 iOS에서만 드러난다.
///
/// 나가는 길마다 흩뿌리지 않고 이 함수를 거치게 한다 — 길이 하나 더 생겨도
/// 빠뜨리지 않는다. `dispose`에 넣는 것으로는 늦다. 그때는 라우트가 이미 닫힌
/// 뒤라 iOS가 키보드를 남긴 채 화면만 바꾼다.
void dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

/// 일과 만들기 흐름을 **통째로** 닫고 흐름에 들어오기 전 화면으로 돌아간다.
///
/// 흐름은 한 장의 ShellRoute 로 루트 네비게이터에 얹혀 있다 — 그 한 장을 내리면 안의
/// 화면(입력·보상·추가 질문·카드 확인)이 함께 내려간다. 그래서 돌아가는 곳은
/// 흐름을 연 화면이다: 홈에서 만들었으면 홈, 임시저장에서 이어서 만들었으면 임시저장.
/// `context.pop()` 은 흐름 안 한 칸만 돌아간다.
///
/// 아래에 아무것도 없으면(흐름으로 곧장 들어온 경우) 보호자 홈으로 간다.
void leaveRoutineFlow(BuildContext context) {
  dismissKeyboard();
  final root = Navigator.of(context, rootNavigator: true);
  if (root.canPop()) {
    root.pop();
  } else {
    context.go(Routes.guardian);
  }
}

/// 일과 만들기에서 나가도 되는지 묻는다 (흐름 화면 전부 같은 문구·같은 무게)
Future<bool> confirmLeaveRoutineFlow(
  BuildContext context, [
  RoutineLeave kind = RoutineLeave.discard,
]) async {
  final (title, message) = RoutineLeave.copyOf(kind);
  // 정말 잃을 때만 경고한다. 임시저장에 남는 나가기는 되돌릴 수 있는 동작이라
  // 경고 아이콘·붉은 버튼을 쓰지 않는다 — 괜히 겁을 주면 저장된 것도 못 믿는다.
  // 경고는 시안 팝업의 느낌표 + 붉은 버튼이다. 노란 변형은 시안에 없다.
  final loses = kind == RoutineLeave.discard;
  if (loses) {
    return confirmDangerousAction(
      context,
      icon: ElumDangerIcon.alert,
      title: title,
      message: message,
      actionLabel: context.l10n.routineFlowLeaveConfirm,
      cancelLabel: context.l10n.routineFlowLeaveStay,
    );
  }
  final leave = await showElumDialog<bool>(
    context: context,
    title: title,
    message: message,
    actions: [
      // 되돌아가는 쪽을 먼저 둔다 — 실수로 누르는 일이 잦다.
      ElumDialogAction(
        label: context.l10n.routineFlowLeaveStay,
        value: false,
        tone: ElumDialogTone.neutral,
      ),
      ElumDialogAction(
        label: context.l10n.routineFlowLeaveConfirm,
        value: true,
      ),
    ],
  );
  // 바깥을 눌러 닫으면 null이다 — 나가지 않는 쪽이 안전하다.
  return leave == true;
}

/// 흐름을 떠날 때 무엇이 남는가. 나가기 팝업의 말이 여기서 갈린다.
enum RoutineLeave {
  /// 카드 만들기 전 (입력·보상·추가 질문·준비 로딩·생성 실패) — 서버에 아무것도 없다.
  discard,

  /// 카드 만드는 중 (생성 로딩) — 나가도 생성은 서버에서 끝까지 가고, 다 되면
  /// 임시저장(`PENDING_REVIEW`)으로 남는다. 실패하면 남지 않으므로 "다 만들어지면".
  draftWhenReady,

  /// 카드 만든 뒤 (카드 확인) — 이미 임시저장에 있다.
  draft,

  /// 이미 저장한 일과를 고치는 중 (홈에서 편집으로 들어온 카드 확인). 문장·보상은
  /// 고칠 때마다 바로 저장되고, 카드 빼기·순서 바꾸기만 `저장하기`를 눌러야 반영된다.
  /// 무엇이 대기 중인지에 따라 넷: 뺀 카드만 · 바꾼 순서만 · 둘 다 · 아무것도 없음 ([ofEditing])
  editRemovedCards,
  editChangedOrder,
  editRemovedCardsAndChangedOrder,

  /// 대기 중인 편집이 없음 — 묻지 않고 나간다. 고친 문장이 목록에 보이게 목록만 다시 받는다
  editNothingPending;

  /// 저장한 일과를 고치다 나갈 때 날아가는 것 > 팝업 종류
  static RoutineLeave ofEditing({
    required bool hasRemovedCard,
    required bool hasChangedOrder,
  }) {
    if (hasRemovedCard && hasChangedOrder) return editRemovedCardsAndChangedOrder;
    if (hasRemovedCard) return editRemovedCards;
    if (hasChangedOrder) return editChangedOrder;
    return editNothingPending;
  }

  /// 제목과 설명. 해요체·능동·긍정형 (CLAUDE.md 말투 규칙 — `사라져요` 대신 무엇이
  /// 남는지·어디서 이어서 하는지를 말한다).
  ///
  /// 문구는 부르는 때의 앱 언어로 읽는다 — 값을 들고 있지 말고 팝업을 띄울 때마다 부른다.
  ///
  /// 설명 줄바꿈은 손으로 둔다 — 팝업 폭(322)에서 저절로 꺾이면 `요` 한 글자만
  /// 다음 줄로 떨어진다(실제로 그랬다).
  static (String, String) copyOf(RoutineLeave kind) => switch (kind) {
    discard => (
      appL10n.routineLeaveDiscardTitle,
      appL10n.routineLeaveDiscardMessage,
    ),
    draftWhenReady => (
      appL10n.routineLeaveDraftWhenReadyTitle,
      appL10n.routineLeaveDraftWhenReadyMessage,
    ),
    draft => (appL10n.routineLeaveDraftTitle, appL10n.routineLeaveDraftMessage),
    editRemovedCards => (
      appL10n.routineLeaveEditTitle,
      appL10n.routineLeaveEditMessage,
    ),
    editChangedOrder => (
      appL10n.routineLeaveEditTitle,
      appL10n.routineLeaveEditOrderMessage,
    ),
    editRemovedCardsAndChangedOrder => (
      appL10n.routineLeaveEditTitle,
      appL10n.routineLeaveEditCardAndOrderMessage,
    ),
    // 팝업을 띄우지 않는 종류 (아래 줄은 쓰이지 않는다)
    editNothingPending => (
      appL10n.routineLeaveEditTitle,
      appL10n.routineLeaveEditMessage,
    ),
  };
}

/// 다음 화면으로 **한 번만** 넘긴다 — 빠르게 두 번 눌러도 화면이 두 장 쌓이지 않는다.
///
/// 일과 만들기에서 다음 화면은 대개 AI 를 부르는 로딩이다(질문 준비·카드 생성).
/// 두 장 쌓이면 요청이 두 번 나가거나 검토 화면이 두 번 열린다 — 한 번이 곧 비용이다.
///
/// 풀어 주는 때는 `push` 가 돌려주는 Future 가 아니라 **이 화면이 다시 맨 위가 된
/// 순간**이다. 로딩이 다음 화면으로 교체(pushReplacement)되면 그 Future 는 끝나지
/// 않아, 돌아왔을 때 버튼이 죽어 있다.
mixin LeaveOnceMixin<T extends StatefulWidget> on State<T> {
  bool _leaving = false;

  /// 직전에 이 화면이 맨 위였는가 — 맨 위로 **돌아온 순간**을 잡는다.
  bool _wasCurrent = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (isCurrent && !_wasCurrent) _leaving = false;
    _wasCurrent = isCurrent;
  }

  /// [go]를 한 번만 부른다. 넘어간 화면이 닫혀 돌아오면 다시 부를 수 있다.
  Future<void> leaveOnce(Future<void> Function() go) async {
    if (_leaving) return;
    _leaving = true;
    await go();
  }
}

/// 본문 아래를 키보드 높이까지 비움 (아래 칸 버튼 띠 높이는 SafeArea 가 이미 비움 > 모자란 만큼만)
class _KeyboardAvoidingBody extends StatelessWidget {
  const _KeyboardAvoidingBody({required this.isEnabled, required this.child});

  final bool isEnabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isEnabled) return child;
    // 본문 padding.bottom: extendBody 라 버튼 띠 높이 (키보드가 뜨면 홈 표시줄 몫은 0)
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final alreadyReservedHeight = MediaQuery.paddingOf(context).bottom;
    final extraBottom = keyboardHeight - alreadyReservedHeight;
    return Padding(
      padding: EdgeInsets.only(bottom: extraBottom > 0 ? extraBottom : 0),
      child: child,
    );
  }
}
