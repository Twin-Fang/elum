import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/storage/guardian_lock_store.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_shake.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_secondary_button.dart';
import '../../../core/widgets/pin_forgot_dialog.dart';
import '../../../core/widgets/show_failure.dart';
import '../../auth/application/auth_session_controller.dart';
import '../application/pin_change_controller.dart';
import '../../onboarding/domain/onboarding_profile.dart';
import '../../onboarding/presentation/widgets/pin_keypad.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/router/routes.dart';

/// 설정 → 비밀암호 변경하기.
///
/// **시안이 없다.** 설정 시안(`1022:4467`)에는 줄만 있어, 온보딩 비밀번호 화면
/// (`238:1909` · `238:2767`)의 점·키패드·간격을 그대로 쓴다.
///
/// 지금 암호를 **먼저 묻는다.** 보호자 화면이 열린 휴대폰을 이룸이가 들고 있을 때
/// 바로 바꿀 수 있으면 보호자 화면을 지키는 암호가 의미를 잃는다.
class PinChangeScreen extends ConsumerStatefulWidget {
  const PinChangeScreen({super.key, this.createOnly = false});

  /// 암호가 없는 휴대폰이 보호자 화면에 들어오려고 처음 만드는 경우.
  ///
  /// 문구가 "바꾸기"가 아니라 "만들기"가 되고, 저장하면 설정으로 돌아가는 대신
  /// 보호자 홈으로 들어간다. 입력 단계는 설정과 같다.
  final bool createOnly;

  @override
  ConsumerState<PinChangeScreen> createState() => _PinChangeScreenState();
}

enum _Step { verify, enter, confirm }

// 현재 암호 확인(verify 단계)과 저장(confirm 단계)은 단계가 달라 동시에 일어날 수 없다 —
// 잠금 하나를 같이 쓴다.
class _PinChangeScreenState extends ConsumerState<PinChangeScreen>
    with BusyStateMixin<PinChangeScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  /// 저장된 암호. 읽기 전에는 null — 그동안 점만 보여준다.
  bool _loaded = false;

  _Step _step = _Step.verify;

  /// 새 암호(2단계 입력). 한번 더가 틀려도 살린다 — 온보딩과 같다.
  String? _newPin;

  /// 틀림 안내를 띄우는 중인가. 문구는 글자가 아니라 이 표시로 들고 있다가 `build` 에서 푼다.
  bool _mismatched = false;

  /// 틀린 횟수. 값이 바뀔 때마다 점이 한 번 흔들린다.
  int _mismatchCount = 0;

  String get _current => _controller.text;
  static const _len = OnboardingProfile.pinLength;

  bool get _canSave =>
      _step == _Step.confirm && _current.length == _len && _current == _newPin;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final hasPin = await ref.read(pinChangeControllerProvider).hasPin();
      if (!mounted) return;
      if (widget.createOnly || !hasPin) {
        // URL·로컬 역할은 권한 증거가 아니다. 보호자 인증의 일회 허가만 소비한다.
        if (hasPin || !ref.read(authSessionControllerProvider).consumeGuardianPinSetupPermit()) {
          context.go(Routes.login);
          return;
        }
      }
      setState(() {
        _loaded = true;
        _step = hasPin ? _Step.verify : _Step.enter;
      });
    } catch (e) {
      if (!mounted) return;
      await _showPinFailure(e);
      if (mounted) context.go(Routes.login);
    }
  }

  /// 실패 팝업: 받은 오류를 그대로 넘겨 서버·저장소 문구와 코드를 살림 (잠김은 앱이 정한 상태라 코드만)
  Future<void> _showPinFailure(Object error) {
    final isLocked = error is GuardianPinLocked;
    return showFailure(
      context,
      isLocked ? null : error,
      title: widget.createOnly ? context.l10n.pinChangeCreateFailedTitle : context.l10n.pinChangeFailedTitle,
      fallback: context.l10n.commonRetryLater,
      fallbackCode: isLocked ? 'E-PIN-LOCKED' : 'E-PIN',
    );
  }

  Future<void> _verifyCurrent() async {
    final pin = _current;
    try {
      // null 이면 이미 확인 중이라 실행하지 않은 것.
      // 확인 중 점 깜박임을 한 프레임 먼저 그린 뒤 확인한다 (확인 계산이 화면을 잠시 붙잡는다)
      final valid = await runBusy(() async {
        await WidgetsBinding.instance.endOfFrame;
        return ref.read(pinChangeControllerProvider).verifyPin(pin);
      });
      if (valid == null || !mounted) return;
      valid ? _next(_Step.enter) : _mismatch();
    } catch (e) {
      if (mounted) {
        _mismatch();
        await _showPinFailure(e);
      }
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged() {
    // 다시 누르기 시작하면 실패 안내를 거둔다. 비우는 순간(빈 값)에는 남겨 둔다 —
    // 방금 띄운 안내가 곧바로 사라져 무엇이 틀렸는지 읽을 틈이 없어진다.
    setState(() {
      if (_mismatched && _current.isNotEmpty) _mismatched = false;
    });
    if (!_loaded || _current.length != _len) return;

    switch (_step) {
      case _Step.verify:
        _verifyCurrent();
      case _Step.enter:
        final entered = _current;
        _next(_Step.confirm, keep: entered);
      case _Step.confirm:
        // 맞으면 키패드를 내려 `저장하기`를 드러낸다. 가려 두면 다 넣고도 다음에
        // 뭘 할지 모른다 — 온보딩에서 실제로 막혔다.
        _current == _newPin ? _revealSave() : _mismatch();
    }
  }

  /// 다음 단계로. clear()가 _onChanged 를 다시 부르므로 프레임 이후로 미룬다.
  void _next(_Step step, {String? keep}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _step = step;
        if (keep != null) _newPin = keep;
      });
      _clearInput();
    });
  }

  /// 틀렸다 — 입력만 비우고 흔든다. 경고색·아이콘은 쓰지 않는다 (입력 오류 규칙).
  void _mismatch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _clearInput();
      setState(() {
        // 시안(`1274:9466`)은 `다시 입력해주세요` 다. 만들기(createOnly)는 온보딩 문구를 따른다.
        _mismatched = true;
        _mismatchCount++;
      });
    });
  }

  /// 한번 더 단계 뒤로가기 > 새 암호 넣기 단계 (흐름 전체를 나가지 않음)
  void _backToEnter() {
    setState(() {
      _step = _Step.enter;
      _newPin = null;
      _mismatched = false;
    });
    _clearInput();
  }

  /// 뒤로가기 (화면 버튼 · 기기 뒤로가기 공통): 한번 더 > 넣기, 만들기 > 로그아웃, 바꾸기 > 이전 화면
  void _onBack() {
    if (_step == _Step.confirm) {
      _backToEnter();
    } else if (widget.createOnly) {
      _logoutToLogin();
    } else {
      context.popOrHome();
    }
  }

  void _revealSave() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.unfocus();
    });
  }

  void _clearInput() {
    _controller.clear();
    _focusNode.requestFocus();
  }

  /// 로그아웃 > 로그인 화면 (만들기 그만두기 · 암호 잊음 공통)
  ///
  /// 화면만 로그인으로 가고 세션이 남으면 앱을 다시 켤 때 잠금 없이 보호자 홈이 열린다.
  Future<void> _logoutToLogin() async {
    final auth = ref.read(authSessionControllerProvider);
    try {
      await auth.logout();
    } catch (e) {
      // 정리에 실패해도 로그인으로는 나간다. 남은 세션은 다음 시작에 암호 만들기로 돌아온다.
      AppLogger.error('암호 만들기 이탈 로그아웃', e);
    }
    if (mounted) context.go(Routes.login);
  }

  /// 지금 암호를 잊었을 때: 안내 팝업 > 다시 로그인 고르면 로그아웃(잠금도 지움) > 로그인 화면
  Future<void> _onForgotPin() async {
    final isReloginChosen = await confirmPinForgotRelogin(context);
    if (!isReloginChosen || !mounted) return;
    await _logoutToLogin();
  }

  Future<void> _save() async {
    final pin = _current;
    try {
      // null 이면 이미 저장 중이라 실행하지 않은 것.
      final saved = await runBusy(() async {
        await ref.read(pinChangeControllerProvider).setPin(pin);
        return true;
      });
      if (saved == null) return;
    } catch (e) {
      if (!mounted) return;
      await _showPinFailure(e);
      return;
    }
    if (!mounted) return;
    // 성공 알림은 스낵바다 — 실패만 팝업으로 막는다.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l10n = context.l10n;
    if (widget.createOnly) {
      // 방금 만든 암호가 곧 통과의 증거다. 암호 만들기 대기를 끄지 않으면
      // 경로 가드가 보호자 홈 진입을 다시 이 화면으로 돌려보낸다.
      ref.read(authSessionControllerProvider).finishGuardianPinSetup();
      context.go(Routes.guardian);
    } else {
      context.popOrHome();
    }
    showElumToastOn(
      messenger,
      widget.createOnly
          ? l10n.pinChangeCreatedSnack
          : l10n.pinChangeChangedSnack,
    );
  }

  (String, String?) get _copy => switch (_step) {
    // 시안(`1027:4683`)은 설명이 없다
    _Step.verify => (context.l10n.pinChangeVerifyTitle, null),
    // 다시 로그인한 기기: 왜 또 만드는지 (잠금은 기기마다 따로)
    _Step.enter when widget.createOnly => (
      context.l10n.pinChangeCreateTitle,
      context.l10n.pinChangeCreateDescription,
    ),
    _Step.enter => (context.l10n.pinChangeEnterTitle, context.l10n.pinModeHint),
    // 만들기는 온보딩 재입력(238:2767)과 같은 문구다
    _Step.confirm when widget.createOnly => (
      context.l10n.pinChangeCreateConfirmTitle,
      context.l10n.pinModeHint,
    ),
    // 바꾸기는 시안 `1274:9661` — 제목이 `비밀암호를`, 설명은 끝이 가까웠다는 말이다
    _Step.confirm => (
      context.l10n.pinChangeConfirmTitle,
      context.l10n.pinChangeConfirmHint,
    ),
  };

  /// 설명 하단 → 점. 온보딩 비밀번호 화면(`238:1996`)과 같은 값이다.
  static const _descriptionToDots = 72.0;

  /// 바꾸기(설정에서 들어옴)는 시안(`1027:4683` 외)이 설정 계열 머리를 쓴다 — 뒤로가기 줄(y=67)에
  /// `비밀암호 변경하기` 제목이 서고 큰 제목은 y=148 에서 시작한다. 점 자리(y≈299)는 그대로라
  /// 설명과 점 사이가 그만큼(17) 줄어든다.
  static const _changeBackTop = ElumScaffold.settingsBackTop;
  static const _changeTitleY = 148.0;
  static const _changeDescriptionToDots = 55.0;

  @override
  Widget build(BuildContext context) {
    final (title, description) = _copy;
    // 틀림 문구는 상태에 글자로 두지 않는다 — 언어가 바뀌면 이전 언어로 남는다.
    final errorMessage = !_mismatched
        ? null
        : widget.createOnly
        ? context.l10n.pinChangeMismatchCreate
        : context.l10n.pinChangeMismatch;
    // 만들기(createOnly)는 온보딩 머리 그대로다. 바꾸기만 설정 계열 머리다.
    final change = !widget.createOnly;
    // 단계 제목 바뀜: 짧게 겹쳐 바뀜 (동작 줄이기면 바로)
    final stepSwitchDuration = AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.fast;
    return PopScope(
      // 한번 더 단계의 기기 뒤로가기도 앞 단계로
      canPop: _step != _Step.confirm,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToEnter();
      },
      child: ElumScaffold(
        // 저장 전 나가기는 잠금 없이 보호자 홈을 여는 통로가 될 수 없다.
        onBack: _onBack,
        title: change ? context.l10n.pinChangeHeaderTitle : null,
        backTop: change ? _changeBackTop : null,
        // 온보딩처럼 **다 맞았을 때만** 버튼이 나타난다. 나타나는 것이 신호다.
        bottomButton: _canSave
            ? ElumButton(
                label: context.l10n.pinChangeSave,
                loading: busy,
                onPressed: busy ? null : _save,
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedSwitcher(
              duration: stepSwitchDuration,
              switchInCurve: AppMotion.entry,
              switchOutCurve: AppMotion.entry,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topLeft,
                children: [...previous, ?current],
              ),
              child: ElumHeader(
                key: ValueKey(_step),
                title: title,
                titleY: change ? _changeTitleY : null,
                // 바꾸기의 틀림 안내는 설명 자리에 붉게 (시안 `1274:9466` — #DA5050).
                // 만들기는 온보딩처럼 점 아래 줄(PinErrorMessage)
                // 설명이 없는 단계도 한 줄 자리를 잡아 둠 (틀림 안내가 끼어들 때 점이 밀리지 않게)
                description: change ? (errorMessage ?? description ?? ' ') : description,
                descriptionColor: errorMessage != null && change
                    ? context.colors.settingsDestructive
                    : null,
              ),
            ),
            SizedBox(
              height: (change ? _changeDescriptionToDots : _descriptionToDots).h,
            ),
            // 실제 입력칸은 투명이라 낭독기에서 빠진다. 키패드를 여는 길은 이 점
            // 자리뿐이라 이름을 준다. 넣은 숫자는 암호라 읽지 않는다.
            Semantics(
              container: true,
              button: true,
              label: context.l10n.pinChangeInputLabel,
              child: GestureDetector(
                onTap: _focusNode.requestFocus,
                behavior: HitTestBehavior.opaque,
                child: AppShake(
                  trigger: _mismatchCount,
                  child: PinVerifyingPulse(
                    isVerifying: busy && _step == _Step.verify,
                    child: PinDots(length: _len, filled: _current.length),
                  ),
                ),
              ),
            ),
            if (!change) PinErrorMessage(message: errorMessage),
            // 지금 암호를 묻는 단계에만 (잊었으면 다시 로그인해 새로 정한다)
            if (_step == _Step.verify && _loaded) ...[
              SizedBox(height: context.space.md.h),
              Center(
                child: ElumSecondaryButton(
                  label: context.l10n.pinForgotLink,
                  onTap: busy ? null : _onForgotPin,
                  isCompact: true,
                ),
              ),
            ],
            PinInputField(
              controller: _controller,
              focusNode: _focusNode,
              maxLength: _len,
            ),
          ],
        ),
      ),
    );
  }
}
