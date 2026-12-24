import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_check_row.dart';
import '../../../core/widgets/elum_danger_confirm_dialog.dart';
import '../../../core/widgets/elum_multiline_text_field.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/faded_scroll_view.dart';
import '../../../core/widgets/show_failure.dart';
import '../application/feedback_sender.dart';
import 'feedback_log_sheet.dart';
import '../../../core/widgets/elum_secondary_button.dart';
import '../data/feedback_repository.dart';
import '../../../core/theme/theme_context_ext.dart';

/// 의견 보내기 화면. 글과 (선택) 앱 상태 기록을 보낸다.
///
/// 실패해도 적은 글과 체크 상태는 그대로 두고 다시 보낼 수 있게 한다.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _controller = TextEditingController();
  final _messageFocusNode = FocusNode();
  bool _includeLog = true;
  bool _sending = false;

  /// 공백만 있는 글은 보내지 않는다.
  bool get _canSend => !_sending && _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_canSend) return;
    FocusScope.of(context).unfocus();
    // 화면을 닫은 뒤에는 이 context 가 없다 — 토스트에 쓸 messenger 를 미리 잡는다
    final messenger = ScaffoldMessenger.maybeOf(context);
    final sentText = context.l10n.feedbackSent;
    setState(() => _sending = true);

    final result = await ref
        .read(feedbackSenderProvider)
        .send(message: _controller.text, includeLog: _includeLog);

    if (!mounted) return;
    setState(() => _sending = false);

    if (result.isOk) {
      showElumToastOn(messenger, sentText, state: ElumStateKind.success);
      context.popOrHome();
      return;
    }
    await showFailure(
      context,
      result.failure,
      title: context.l10n.feedbackFailedTitle,
      fallback: context.l10n.feedbackFailedFallback,
      fallbackCode: FeedbackRepository.failureCode,
    );
  }

  /// 쓴 글이 있는가 (나가면 사라지므로 확인을 받음)
  bool get _hasUnsentText => _controller.text.trim().isNotEmpty;

  /// 뒤로가기 (화면 버튼 · 기기 뒤로가기 공통): 쓴 글이 있으면 확인 > 나가기
  Future<void> _leave() async {
    if (_sending) return;
    if (_hasUnsentText) {
      final isLeaveConfirmed = await confirmDangerousAction(
        context,
        icon: ElumDangerIcon.alert,
        title: context.l10n.feedbackLeaveTitle,
        message: context.l10n.feedbackLeaveMessage,
        actionLabel: context.l10n.feedbackLeaveConfirm,
        cancelLabel: context.l10n.feedbackLeaveStay,
      );
      if (!isLeaveConfirmed || !mounted) return;
    }
    FocusScope.of(context).unfocus();
    context.popOrHome();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_sending && !_hasUnsentText,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: ElumScaffold(
        onBack: _leave,
        isBackEnabled: !_sending,
        title: l10n.feedbackTitle,
        horizontalPadding: 16,
        // 키보드가 올라와도 보내기 버튼이 키보드 위에 보임
        isBottomButtonAboveKeyboard: true,
        bottomButton: ElumButton(
          label: l10n.feedbackSend,
          loading: _sending,
          onPressed: _canSend ? _send : null,
          // 빈 글로 누름: 글 칸으로 커서 + 한 줄
          onPressedWhileDisabled: _sending
              ? null
              : () {
                  _messageFocusNode.requestFocus();
                  showElumToast(context, l10n.feedbackEmptyToast, state: ElumStateKind.info);
                },
        ),
        // 글자를 키우거나 키보드가 올라와 좁아져도 넘치지 않게 스크롤로 둔다
        child: FadedScrollView(
          shouldFadeTop: true,
          hasBottomPadding: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: ElumScaffold.topBarToContent.h),
              ElumMultilineTextField(
                controller: _controller,
                focusNode: _messageFocusNode,
                hintText: l10n.feedbackHint,
                textStyle: context.typo.body,
                maxLength: FeedbackSender.maxMessageLength,
                enabled: !_sending,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 8.h),
              // 판 아래 꼬리 줄은 글선
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.space.cardInset.w),
                child: ElumCheckRow(
                  label: l10n.feedbackIncludeLog,
                  labelStyle: context.typo.body,
                  checked: _includeLog,
                  onChanged: _sending
                      ? null
                      : (v) => setState(() => _includeLog = v),
                ),
              ),
              if (_includeLog)
                Center(
                  child: ElumSecondaryButton(
                    label: l10n.feedbackViewLog,
                    onTap: _sending ? null : () => showFeedbackLogSheet(context, ref),
                    isCompact: true,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
