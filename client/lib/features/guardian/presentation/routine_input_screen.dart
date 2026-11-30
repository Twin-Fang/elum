import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/elum_dialog.dart';
import '../../../core/widgets/faded_scroll_view.dart';
import '../../../core/widgets/keep_visible_while_typing.dart';
import '../../../core/widgets/min_tap_target.dart';
import '../application/routine_notifier.dart';
import 'routine_input_field.dart';
import 'routine_template_sheet.dart';
import 'widgets/aurora_background.dart';
import 'widgets/routine_flow_next_button.dart';
import 'widgets/routine_flow_scaffold.dart';
import 'widgets/routine_flow_step_icon.dart';
import 'widgets/routine_image_style_pill.dart';
import 'widgets/routine_input_guide_sheet.dart';

/// Figma `보호자_새로운 일과 만들기`(238:1643) — 자연어로 일과를 받는다.
///
/// 흐름 공통 뼈대 > 루미 얼굴 > 제목 > 입력칸(안에 예시 보기) > 개인정보 안내, 버튼 줄: 그림 방식 > `다음` (#1456)
/// 쓰는 요령 두 편은 머리 `?` 시트. 글이 비면 `다음`은 꺼진 모양, 누르면 입력칸에 커서. 이 화면군만 Pretendard를 쓴다.
class RoutineInputScreen extends ConsumerStatefulWidget {
  const RoutineInputScreen({super.key});

  /// 이 화면의 배경 색 — 민트·보라·노랑 (시안 `238:1728`).
  static const aurora = AuroraTone.input;

  /// 하단 `다음` 버튼
  static const sendButtonKey = Key('routineInputSend');

  @override
  ConsumerState<RoutineInputScreen> createState() => _RoutineInputScreenState();
}

class _RoutineInputScreenState extends ConsumerState<RoutineInputScreen>
    with LeaveOnceMixin {
  late final TextEditingController _controller;
  final _inputFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // 뒤로 갔다 와도 입력이 남아있어야 한다
    _controller = TextEditingController(
      text: ref.read(routineFlowProvider).rawInput,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  /// 보상 설정으로 넘긴다 (Figma 1082:4709 — 입력 바로 다음).
  ///
  /// **여기서 DLP·질문 생성을 시작하지 않는다.** 보상 다음의 로딩 화면이 직접
  /// 부른다 — 시작 지점이 둘이면 화면이 재생성될 때 요청이 겹쳐 나간다.
  /// 두 번 눌러도 보상 화면이 두 장 쌓이지 않게 한 번만 넘긴다.
  Future<void> _next() => leaveOnce(() async {
    dismissKeyboard();
    unawaited(context.push(Routes.routineReward));
  });

  /// 꺼진 `다음`을 누름 > 빠진 입력칸에 커서
  void _focusInput() => _inputFocusNode.requestFocus();

  void _setInput(String text) {
    _controller
      ..text = text
      // 커서를 끝으로 보내야 이어서 고칠 수 있다
      ..selection = TextSelection.collapsed(offset: text.length);
    ref.read(routineFlowProvider.notifier).setRawInput(text);
  }

  /// 예시 일과 시트 > 고른 문장으로 입력칸 채우기
  /// 직접 적은 글이 있으면 바꿀지 한 번 묻기 (비었거나 고른 예시 그대로면 묻지 않음)
  Future<void> _openTemplates() async {
    dismissKeyboard();
    final template = await RoutineTemplateSheet.show(context);
    if (template == null || !mounted) return;
    if (_hasOwnInput && !await _confirmReplaceWithExample()) return;
    if (!mounted) return;
    final examplePrompt = template.promptOf(context.l10n);
    _setInput(examplePrompt);
    _lastFilledExample = examplePrompt;
  }

  /// 마지막으로 채운 예시 문장 (그대로면 다시 골라도 묻지 않음)
  String? _lastFilledExample;

  /// 보호자가 직접 적은 글이 칸에 있는가
  bool get _hasOwnInput {
    final current = _controller.text.trim();
    return current.isNotEmpty && current != _lastFilledExample?.trim();
  }

  /// `적어 둔 글을 예시로 바꿀까요?` [취소 / 바꾸기] > 바꾸기면 true
  Future<bool> _confirmReplaceWithExample() async {
    final l10n = context.l10n;
    final isConfirmed = await showElumDialog<bool>(
      context: context,
      title: l10n.routineInputReplaceWithExampleTitle,
      actions: [
        ElumDialogAction(label: l10n.commonCancel, value: false, tone: ElumDialogTone.neutral),
        ElumDialogAction(label: l10n.routineInputReplaceWithExampleAction, value: true),
      ],
    );
    return isConfirmed == true;
  }

  @override
  Widget build(BuildContext context) {
    final rawInput = ref.watch(routineFlowProvider).rawInput;
    final canSubmit = rawInput.trim().isNotEmpty;
    final space = context.space;

    return RoutineFlowScaffold(
      aurora: RoutineInputScreen.aurora,
      // 흐름 첫 단계라 뒤로도 흐름을 떠남 > 쓴 글이 있을 때만 묻기 (홈도 같음)
      leave: canSubmit ? RoutineLeave.discard : null,
      backLeavesFlow: true,
      onBack: context.popOrHome,
      onHelp: () {
        dismissKeyboard();
        RoutineInputGuideSheet.show(context);
      },
      // 다른 단계와 같은 CTA 자리 (y=675), 키보드가 올라오면 바로 위로
      shouldFollowKeyboard: true,
      bottomButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 이번 일과의 그림 방식: 만들 때 쓰는 값이라 주 버튼 바로 위 (#1287, #1456)
          const Center(child: RoutineImageStylePill()),
          SizedBox(height: space.sm),
          RoutineFlowNextButton(
            key: RoutineInputScreen.sendButtonKey,
            label: context.l10n.commonNext,
            onPressed: canSubmit ? _next : null,
            onPressedWhileDisabled: _focusInput,
          ),
        ],
      ),
      // 내용은 스크롤 칸 안, 버튼 줄은 그 아래 따로 (버튼이 내용을 덮지 않음)
      // 키보드로 본문이 줄어 올라간 글이 상단바 밑에서 싹둑 잘려 보이지 않게 윗변을 흐림
      child: FadedScrollView(
        shouldFadeTop: true,
        child: Column(
          children: [
            // 단계 그림 자리: 보상·추가 질문과 같은 높이 (상단바 111 아래)
            SizedBox(
              height:
                  _RoutineInputLayout.topBarToLumiFace -
                  RoutineFlowStepIcon.extraHeightOverLumiFace.h,
            ),
            const RoutineFlowStepIcon(
              illustrationAsset: AppAssets.guardianProfileLumi,
            ),
            SizedBox(height: _RoutineInputLayout.lumiFaceToTitle),
            Text(
              // 줄바꿈 위치는 디자인이 정한 대로다
              context.l10n.routineInputTitle,
              textAlign: TextAlign.center,
              style: context.typo.promptTitle.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: _RoutineInputLayout.titleToInput),
            // 입력칸 + 칸 안 알약 + 아래 안내를 한 묶음으로 키보드 위에 (#1567)
            KeepVisibleWhileTyping(
              child: Column(
                children: [
                  RoutineInputField(
                    controller: _controller,
                    focusNode: _inputFocusNode,
                    onChanged: ref
                        .read(routineFlowProvider.notifier)
                        .setRawInput,
                    // 카테고리별 예시 일과 (#777): 칸 안 오른쪽 아래 작은 알약
                    trailingAction: _ExamplePill(onTap: _openTemplates),
                  ),
                  SizedBox(height: space.sm),
                  // 개인정보 안내 (서비스 원칙 2: 적은 글은 그대로 AI 로 감, #377·#1297)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: space.buttonMarginH,
                    ),
                    child: Text(
                      context.l10n.routineInputPrivacyNotice,
                      textAlign: TextAlign.center,
                      style: context.typo.promptCaption.copyWith(
                        color: context.colors.promptNotice,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: space.lg),
          ],
        ),
      ),
    );
  }
}

/// 입력칸 안 `예시 보기` 알약 > 예시 일과 시트 (누름 영역 최소 44)
class _ExamplePill extends StatelessWidget {
  const _ExamplePill({required this.onTap});

  final VoidCallback onTap;

  static const buttonKey = Key('routineInputTemplates');

  /// 겹친 그림 카드 18 · 안쪽 여백 가로 12 세로 6 · 그림과 글 사이 6
  static const _iconSize = 18.0;
  static const _padH = 12.0;
  static const _padV = 6.0;
  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppPressable(
      key: buttonKey,
      onTap: onTap,
      semanticLabel: context.l10n.routineTemplateOpen,
      child: MinTapTarget(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: _padH.w, vertical: _padV.h),
          decoration: BoxDecoration(
            color: colors.glassChip,
            borderRadius: BorderRadius.circular(context.space.pillRadius.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 겹친 그림 카드 (네모·동그라미 격자 아이콘 대신, #1287)
              Image.asset(
                AppAssets.routineTemplateCards,
                width: _iconSize.w,
                height: _iconSize.w,
                excludeFromSemantics: true,
              ),
              SizedBox(width: _gap.w),
              Text(
                context.l10n.routineTemplateOpen,
                style: context.typo.chipLabel.copyWith(color: colors.chipLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 시안(238:1643)에서 뽑은 세로 간격 (흐름 상단바 아래 기준)
class _RoutineInputLayout {
  /// 상단바(약 111) 아래 > 루미 얼굴: 보상(1082:4709)과 같은 제목 높이 (#1297)
  /// 뒤로가기 줄(8 + 40) 아래 66 이던 값을 흐름 상단바(16 + 24 + 12) 기준으로 옮김
  static double get topBarToLumiFace => 62.h;

  /// 루미 얼굴 → 제목 — 시안 간격 24.
  static double get lumiFaceToTitle => 24.h;

  /// 제목 끝 > 입력칸 (부제를 뺀 자리, #1456)
  static double get titleToInput => 32.h;
}
