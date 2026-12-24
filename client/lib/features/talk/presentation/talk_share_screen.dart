import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_danger_confirm_dialog.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/elum_state_body.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../shared/models/action_card.dart';
import '../application/talk_rules_provider.dart';
import '../application/talk_share_controller.dart';
import '../application/talk_shareable_routines_provider.dart';
import '../domain/talk_preview.dart';
import '../domain/talk_screen_codes.dart';
import 'widgets/talk_page_heading.dart';
import 'widgets/talk_photo_blur_picker.dart';
import 'widgets/talk_routine_picker.dart';
import 'widgets/talk_rules_sheet.dart';
import 'widgets/talk_share_bottom_button.dart';
import 'widgets/talk_share_details_form.dart';
import 'widgets/talk_top_bar.dart';

/// 올리기 화면의 단계: 이용 규칙 확인 중 > 일과 고르기 > 미리보기 받기 > 사진 고르기 > 한마디·분류
enum _ShareStage {
  checkingRules,
  pickRoutine,
  loadingPreview,
  pickPhotos,
  writeDetails,
}

/// 이야기 올리기: 규칙 동의 > 일과 고르기(입구가 일과를 주면 건너뜀) > 사진 흐리게(사진 카드가 있을 때만) > 한마디·분류·미리보기 > 올리기
class TalkShareScreen extends ConsumerStatefulWidget {
  const TalkShareScreen({super.key, this.initialRoutineId});

  /// 홈·상세 입구에서 들어오면 그 일과 (일과 고르기를 건너뛴다)
  final String? initialRoutineId;

  @override
  ConsumerState<TalkShareScreen> createState() => _TalkShareScreenState();
}

class _TalkShareScreenState extends ConsumerState<TalkShareScreen> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  bool _isRulesAgreed = false;

  /// 사진 고르기를 마치고 다음 단계로 넘어갔는가
  bool _isPhotoStepDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// 일과 목록 새로 받기 > 이용 규칙 동의 확인 > (안 하면 닫기) > 입구가 준 일과가 있으면 미리보기 받기
  Future<void> _begin() async {
    refreshShareableRoutineSources(ref);
    final isAgreed = await ensureTalkRulesAgreed(
      context,
      ref,
      fallbackCode: TalkScreenCodes.share,
    );
    if (!mounted) return;
    if (!isAgreed) {
      context.popOrHome();
      return;
    }
    setState(() => _isRulesAgreed = true);
    final routineId = widget.initialRoutineId;
    if (routineId != null) await _selectRoutine(routineId);
  }

  Future<void> _selectRoutine(String routineId) {
    setState(() => _isPhotoStepDone = false);
    _noteController.clear();
    _titleController.clear();
    return ref
        .read(talkShareControllerProvider.notifier)
        .selectRoutine(routineId, context.l10n)
        // 미리보기를 받은 뒤 정해진 제목으로 칸을 채운다 (받는 사이 칸을 건드리지 않았을 때만)
        .then((_) {
          final title = ref.read(talkShareControllerProvider).title;
          if (mounted && _titleController.text.isEmpty) {
            _titleController.text = title;
          }
        });
  }

  _ShareStage _stageOf(TalkShareState state) {
    if (!_isRulesAgreed) return _ShareStage.checkingRules;
    if (state.routineId == null) return _ShareStage.pickRoutine;
    if (state.preview == null) return _ShareStage.loadingPreview;
    if (state.hasGuardianPhoto && !_isPhotoStepDone) {
      return _ShareStage.pickPhotos;
    }
    return _ShareStage.writeDetails;
  }

  /// 한 단계 뒤로: 한마디 > 사진 > 일과 고르기 > 닫기 (입구가 일과를 줬으면 일과 고르기는 없다)
  /// 적은 제목·내용이 사라지는 뒤로가기(일과 고르기로, 닫기)는 한 번 묻는다. 사진으로 돌아가면 입력이 남아 묻지 않음
  Future<void> _goBack() async {
    final state = ref.read(talkShareControllerProvider);
    if (state.isSubmitting) return;
    final stage = _stageOf(state);
    if (stage == _ShareStage.writeDetails && state.hasGuardianPhoto) {
      setState(() => _isPhotoStepDone = false);
      return;
    }
    if (stage == _ShareStage.writeDetails && _hasWrittenText(state)) {
      final isDiscardConfirmed = await _confirmDiscardWrittenText();
      if (!isDiscardConfirmed || !mounted) return;
    }
    final isRoutineChosenHere =
        widget.initialRoutineId == null && state.routineId != null;
    if (isRoutineChosenHere) {
      ref.read(talkShareControllerProvider.notifier).clearRoutine();
      setState(() => _isPhotoStepDone = false);
      return;
    }
    context.popOrHome();
  }

  /// 보호자가 직접 적은 것이 있는가 (제목을 고쳤거나 내용을 적음)
  bool _hasWrittenText(TalkShareState state) =>
      state.isTitleChanged || state.note.trim().isNotEmpty;

  /// "적은 내용을 지울까요?" 확인: 지우기를 누르면 true
  Future<bool> _confirmDiscardWrittenText() {
    final l10n = context.l10n;
    return confirmDangerousAction(
      context,
      icon: ElumDangerIcon.alert,
      title: l10n.talkShareDiscardTitle,
      message: l10n.talkShareDiscardMessage,
      actionLabel: l10n.talkShareDiscardAction,
    );
  }

  /// 사진 > 한마디 단계 (단계마다 새 스크롤이라 맨 위부터 보인다)
  void _goToDetails() => setState(() => _isPhotoStepDone = true);

  /// 올리기: 서버가 동의 안 함으로 거절하면 규칙 시트를 다시 띄우고 한 번만 다시 시도
  Future<void> _submit({bool canRetryAfterRules = true}) async {
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    // 화면을 옮긴 뒤에도 토스트를 띄우려고 미리 잡아 둔다
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final postId = await ref
          .read(talkShareControllerProvider.notifier)
          .submit();
      if (!mounted) return;
      router.pushReplacement(Routes.guardianTalkPostOf(postId));
      showElumToastOn(
        messenger,
        l10n.talkShareDone,
        state: ElumStateKind.success,
      );
    } catch (e) {
      // 입력은 그대로 두고 안내만 띄운다
      if (!mounted) return;
      final isRulesRejected =
          canRetryAfterRules &&
          ref.read(talkRulesAgreementProvider.notifier).forgetIfRejected(e);
      if (isRulesRejected) {
        final isAgreed = await ensureTalkRulesAgreed(
          context,
          ref,
          fallbackCode: TalkScreenCodes.share,
        );
        if (isAgreed && mounted) await _submit(canRetryAfterRules: false);
        return;
      }
      await showFailure(
        context,
        e,
        title: l10n.talkShareFailedTitle,
        fallback: l10n.talkFailedFallback,
        fallbackCode: TalkScreenCodes.share,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(talkShareControllerProvider);
    final stage = _stageOf(state);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: context.colors.background,
        // 위 안전영역은 머리 줄이 시안 y 로 직접 맞추고, 아래는 버튼 띠가 홈 표시줄까지 덮는다
        body: Column(
          children: [
            TalkTopBar(
              title: context.l10n.talkShareTitle,
              onBackPressed: _goBack,
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SafeArea(
                      top: false,
                      bottom: !_hasBottomButton(stage),
                      // 단계가 바뀔 때 툭 바뀌지 않게 서서히 (동작 줄이기면 바로)
                      child: AnimatedSwitcher(
                        duration: AppMotion.isReducedMotionOf(context)
                            ? Duration.zero
                            : AppMotion.fast,
                        child: KeyedSubtree(
                          key: ValueKey(stage),
                          child: _body(stage, state),
                        ),
                      ),
                    ),
                  ),
                  if (_hasBottomButton(stage))
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: TalkShareBottomButton(
                        label: stage == _ShareStage.pickPhotos
                            ? context.l10n.talkSharePhotoNext
                            : context.l10n.talkShareSubmit,
                        isLoading: state.isSubmitting,
                        onPressed: stage == _ShareStage.pickPhotos
                            ? (state.hasChosenAllPhotos ? _goToDetails : null)
                            : (state.canSubmit ? _submit : null),
                        onPressedWhileDisabled: () => _explainMissing(state, stage),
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

  /// 꺼진 버튼을 누르면 빠진 것 한 줄 (사진 고르기 > 제목 > 분류 순)
  void _explainMissing(TalkShareState state, _ShareStage stage) {
    if (state.isSubmitting) return;
    final l10n = context.l10n;
    final String message;
    if (!state.hasChosenAllPhotos) {
      message = l10n.talkShareMissingPhotoChoice;
    } else if (stage == _ShareStage.pickPhotos) {
      return;
    } else if (state.title.trim().isEmpty) {
      message = l10n.talkShareMissingTitle;
    } else if (state.category == null) {
      message = l10n.talkShareMissingCategory;
    } else {
      return;
    }
    showElumToast(context, message, state: ElumStateKind.info);
  }

  bool _hasBottomButton(_ShareStage stage) =>
      stage == _ShareStage.pickPhotos || stage == _ShareStage.writeDetails;

  Widget _body(_ShareStage stage, TalkShareState state) {
    final routineId = state.routineId;
    final preview = state.preview;
    return switch (stage) {
      _ShareStage.checkingRules => const ElumStateBody.loading(),
      _ShareStage.pickRoutine => TalkRoutinePicker(onSelected: _selectRoutine),
      _ShareStage.loadingPreview => _previewBody(state),
      _ShareStage.pickPhotos || _ShareStage.writeDetails =>
        routineId == null || preview == null
            ? const ElumStateBody.loading()
            : _scrollBody(routineId, preview, state, stage),
    };
  }

  /// 미리보기 받는 중 / 실패(다시 하기 + 에러 코드)
  Widget _previewBody(TalkShareState state) {
    final failure = state.previewFailure;
    final routineId = state.routineId;
    if (failure == null || routineId == null) {
      return const ElumStateBody.loading();
    }
    return ElumStateBody(
      child: ElumErrorView.failure(
        failure,
        fallback: context.l10n.talkSharePreviewFailed,
        fallbackCode: TalkScreenCodes.share,
        onRetry: () => _selectRoutine(routineId),
      ),
    );
  }

  Widget _scrollBody(
    String routineId,
    TalkPreview preview,
    TalkShareState state,
    _ShareStage stage,
  ) {
    final space = context.space;
    final controller = ref.read(talkShareControllerProvider.notifier);
    final sourceRoutine = ref.watch(talkShareSourceRoutineProvider(routineId));
    final cardByStepId = <String, ActionCard>{
      for (final card in sourceRoutine?.steps ?? const <ActionCard>[])
        card.id: card,
    };

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      // 마지막 줄이 버튼 띠 위까지 올라오게 띠 높이만큼 비운다
      padding: EdgeInsets.fromLTRB(
        space.md.w,
        (stage == _ShareStage.pickPhotos
                ? TalkPageHeading.topSpacing
                : TalkShareDetailsForm.topSpacing)
            .h,
        space.md.w,
        TalkShareBottomButton.heightOf(context) + space.lg.h,
      ),
      child: stage == _ShareStage.pickPhotos
          ? TalkPhotoBlurPicker(
              routineId: routineId,
              photoSteps: [
                for (final step in preview.steps)
                  if (step.isGuardianPhoto) step,
              ],
              cardByStepId: cardByStepId,
              blurChoiceByStepId: state.blurChoiceByStepId,
              onChoose: controller.chooseBlur,
            )
          : TalkShareDetailsForm(
              routineId: routineId,
              preview: preview,
              cardByStepId: cardByStepId,
              blurChoiceByStepId: state.blurChoiceByStepId,
              titleController: _titleController,
              noteController: _noteController,
              category: state.category,
              isEnabled: !state.isSubmitting,
              onTitleChanged: controller.setTitle,
              onNoteChanged: controller.setNote,
              onCategorySelected: controller.setCategory,
            ),
    );
  }
}
