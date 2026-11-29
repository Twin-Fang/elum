import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../core/widgets/app_shake.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../profile/application/profile_session.dart';
import '../application/onboarding_exit_route.dart';
import '../application/onboarding_notifier.dart';
import '../domain/onboarding_profile.dart';
import '../domain/onboarding_step.dart';
import 'widgets/onboarding_step_dots.dart';
import 'widgets/pin_keypad.dart';
import '../../../core/router/pop_or_home.dart';
import '../../member/application/member_providers.dart';

/// Figma `온보딩_비밀번호` — 보호자 모드 전환용 PIN을 만든다.
///
/// 입력 → 재입력 확인 2단계. 별도 라우트가 아니라 한 화면의 상태로 다룬다.
class PinScreen extends ConsumerStatefulWidget {
  const PinScreen({super.key});

  @override
  ConsumerState<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends ConsumerState<PinScreen>
    with BusyStateMixin<PinScreen> {
  /// 1단계에서 입력한 PIN. null이면 아직 1단계다.
  String? _firstEntry;
  bool _showMismatch = false;

  /// 재입력이 틀린 횟수. 값이 바뀔 때마다 점이 한 번 흔들린다.
  int _mismatchCount = 0;

  /// OS 키패드와 연결되는 실제 입력값.
  /// 자체 키패드를 두면 iOS·Android 각각의 입력 관습(햅틱·접근성·외부 키보드)을
  /// 다시 구현해야 한다. 시스템 키패드를 쓰고 화면에는 점만 그린다.
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  String get _current => _controller.text;

  bool get _isConfirmStep => _firstEntry != null;

  /// 저장을 확정할 수 있는 상태 — 재입력 단계에서 4자리가 첫 입력과 일치할 때만.
  /// 불일치는 자동 리셋되지만, post-frame 사이 순간에 버튼이 열리지 않도록 값까지 본다.
  bool get _canConfirm =>
      _isConfirmStep &&
      _current.length == OnboardingProfile.pinLength &&
      _current == _firstEntry;

  @override
  void initState() {
    super.initState();
    // 화면에 들어오면 바로 키패드가 올라오게 한다
    _controller.addListener(_onChanged);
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
    // 다시 입력하기 시작하면 이전 안내 문구를 지운다.
    // _clearInput()이 만드는 빈 값에는 반응하지 않는다 — 방금 띄운 안내가
    // 곧바로 사라져 무엇이 잘못됐는지 읽을 틈이 없어진다.
    if (_showMismatch && _current.isNotEmpty) {
      setState(() => _showMismatch = false);
    } else {
      setState(() {});
    }

    // 4자리를 채우면 자동으로 다음으로 넘긴다.
    // 1단계는 재입력 단계로 자동 전환, 2단계는 자동 검증한다.
    // 단, 2단계 일치 시엔 자동 저장하지 않고 CTA만 활성화해 확정할 틈을 남긴다.
    if (_current.length == OnboardingProfile.pinLength) {
      if (!_isConfirmStep) {
        _advanceToConfirm();
      } else if (_current != _firstEntry) {
        _resetOnMismatch();
      } else {
        _revealConfirmCta();
      }
    }
  }

  /// 1단계 완료 → 재입력 단계로 자동 전환.
  /// clear()가 _onChanged를 재진입시키므로 프레임 이후로 미룬다.
  void _advanceToConfirm() {
    final entered = _current;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _firstEntry = entered);
      _clearInput();
    });
  }

  /// 재입력 일치 → 키패드를 내려 CTA를 드러낸다.
  ///
  /// 저장은 여기서 하지 않는다(확정할 틈을 남긴다). 다만 키패드를 띄워두면
  /// 화면 하단의 `다음`이 그 뒤에 숨어, 4자리를 두 번 다 넣고도
  /// 다음에 뭘 해야 할지 알 수 없다 — 실기기 테스트에서 실제로 막혔다.
  /// 점을 누르면 키패드가 다시 올라오므로 되돌릴 길은 남아 있다.
  void _revealConfirmCta() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.unfocus();
    });
  }

  /// 재입력 불일치 → 재입력만 비운다. 경고색·에러 아이콘은 쓰지 않는다.
  ///
  /// 사용자가 정한 암호(1단계 입력)는 그대로 둔다. 확인 한 번 잘못 눌렀다고
  /// 암호까지 없애면 네 자리를 두 번 더 쳐야 한다. 처음부터 다시 만들고 싶으면
  /// 뒤로가기로 돌아갈 수 있다.
  ///
  /// 색 대신 [AppShake]로 알린다 — 이 서비스는 실패에 경고색을 쓰지 않는다.
  void _resetOnMismatch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _clearInput();
      setState(() {
        _showMismatch = true;
        _mismatchCount++;
      });
    });
  }

  /// 최종 확정 — 2단계 일치 상태에서 CTA를 눌렀을 때만 호출된다.
  ///
  /// 서버 요청 동안만 잠근다(버튼 스피너). 실패 팝업은 잠금을 푼 뒤에 띄운다 —
  /// 팝업 뒤에서 스피너가 돌면 아직 저장 중인 것처럼 보인다.
  Future<void> _onComplete() async {
    // await 뒤에서 context 를 읽지 않도록 문구를 먼저 잡는다
    final l10n = context.l10n;

    final result = await runBusy(_save);
    // 이미 진행 중이라 실행하지 않았다.
    if (result == null || !mounted) return;

    final createFailure = result.createFailure;
    if (createFailure != null) {
      await showFailure(
        context,
        createFailure,
        title: l10n.pinProfileCreateFailedTitle,
        fallback: l10n.pinProfileCreateFailedFallback,
        fallbackCode: 'E-PROFILE-NEW',
      );
      return;
    }

    // 서버 저장 실패 > 이 화면에 남음 (입력·PIN 유지, `다음`을 다시 누르면 다시 보냄).
    // 홈으로 넘기면 다시 보낼 길이 없어 서버에 빈 이름·기본 그림 방식이 남는다.
    // 서버가 왜 거절했는지 말해줬으면 그 문구를 그대로 쓴다.
    final failure = result.saveFailure;
    if (failure != null) {
      await showFailure(
        context,
        failure,
        title: l10n.pinSaveFailedTitle,
        fallback: l10n.pinSaveFailedFallback,
        fallbackCode: 'E-PROFILE',
      );
      return;
    }
    // 이룸이 기기 연결 단계 > 알림 켜기 안내 > 홈 (붙어 있으면 연결 단계 건너뜀)
    final nextRoute = await ref.read(onboardingExitRouteProvider).resolveAfterProfileReady();
    if (!mounted) return;
    context.go(nextRoute);
  }

  /// 이룸이를 (없으면) 만들고 온보딩을 서버에 저장한다.
  Future<({AppFailure? createFailure, AppFailure? saveFailure})> _save() async {
    // 이룸이가 없는 보호자(마지막 이룸이에서 나간 뒤)는 서버가 저장을 막으므로 이룸이부터 만든다.
    // 못 만들었으면 저장을 이어 가지 않고 이 화면에 남는다 — 다시 누르면 다시 시도한다.
    final ensured = await ref
        .read(profileSessionProvider.notifier)
        .ensureProfile();
    final createFailure = ensured.failure;
    if (createFailure != null || !mounted) {
      return (createFailure: createFailure, saveFailure: null);
    }

    ref.read(onboardingProvider.notifier).setPin(_current);
    final failure = await ref.read(onboardingProvider.notifier).complete();
    if (failure == null) {
      // 서버가 저장한 이룸이로 다시 맞춘다 (메모리의 옛 선택값·회원 정보 버림).
      // 저장이 실패했으면 받지 않는다: 서버의 빈 값이 다시 보낼 입력을 덮는다.
      ref.invalidate(profileSessionProvider);
      ref.invalidate(memberProvider);
    }
    return (createFailure: null, saveFailure: failure);
  }

  /// 입력을 비우고 키패드는 계속 올라와 있게 둔다
  void _clearInput() {
    _controller.clear();
    _focusNode.requestFocus();
  }

  /// 설명 하단(227) → 점(299). 시안 `238:1996` 실측.
  /// `space.xl`(32)을 쓰면 점이 40 위로 뜬다.
  static const _descriptionToDots = 72.0;

  @override
  Widget build(BuildContext context) {
    // 저장 중에는 뒤로가기 버튼·시스템 뒤로가기 모두 막음 (저장이 끝난 뒤 엉뚱한 화면에 남지 않게, #1535)
    return PopScope(
      canPop: !busy,
      child: ElumScaffold(
        onBack: context.popOrHome,
        isBackEnabled: !busy,
        headerCenter: const OnboardingStepDots(step: OnboardingStep.pin),
        // 시안(238:2924)에는 **입력 중에 버튼이 아예 없다**.
        //
        // 비활성 버튼을 깔면 네 자리를 넣고도 "이걸 눌러야 하나" 하고 멈춘다.
        // 두 번 맞춰 넣으면 그때 나타나므로, **나타나는 것 자체가 다 됐다는 신호**가 된다.
        bottomButton: _canConfirm
            ? ElumButton(
                // 뒤에 기기 고르기 단계가 남아 `시작하기` 대신 `다음` (#1535)
                label: context.l10n.commonNext,
                onPressed: _onComplete,
                loading: busy,
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 만들기 > 한 번 더: 머리를 바꿔 끼우며 흐려지고 새 제목이 떠오름 (동작 줄이기면 바로 바뀜)
            AnimatedSwitcher(
              duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.fast,
              // 두 머리를 같은 폭·왼쪽 위에 겹침 (기본은 가운데 정렬이라 제목이 흔들림)
              layoutBuilder: (currentChild, previousChildren) => Stack(
                fit: StackFit.passthrough,
                alignment: AlignmentDirectional.topStart,
                children: [...previousChildren, ?currentChild],
              ),
              child: ElumHeader(
                key: ValueKey(_isConfirmStep),
                // 단계 그림: 자물쇠 3D (보호자 화면 잠금)
                illustrationAsset: AppAssets.featureIconLockScreen,
                shouldRevealOnEnter: true,
                // Figma 238:2767 — 재입력 단계의 제목
                // 시안 문구 그대로 쓴다 (238:2767 · 238:2924).
                // `보호자모드`·코드는 **시안 문구를 따른다** (기기만 휴대폰으로 바꾼다).
                // 근거는 루트 CLAUDE.md 용어 규칙.
                title: _isConfirmStep
                    ? context.l10n.pinConfirmTitle
                    : context.l10n.pinCreateTitle,
                description: context.l10n.pinDescription,
              ),
            ),
            SizedBox(height: _descriptionToDots.h),
            // 점을 누르면 키패드가 다시 올라온다 (내려버렸을 때의 탈출구)
            // 실제 입력칸은 투명(Opacity 0)이라 화면 낭독기에서 빠진다. 키보드를 여는
            // 길은 이 점 자리뿐이라 이름을 준다. 넣은 숫자는 암호라 읽지 않는다.
            Semantics(
              container: true,
              button: true,
              label: context.l10n.pinInputSemanticLabel,
              child: GestureDetector(
                onTap: _focusNode.requestFocus,
                behavior: HitTestBehavior.opaque,
                child: AppShake(
                  trigger: _mismatchCount,
                  child: PinDots(
                    length: OnboardingProfile.pinLength,
                    filled: _current.length,
                  ),
                ),
              ),
            ),
            // 불일치 안내는 점 아래 줄. 플래그로 들고 있다가 그릴 때 문구를 읽는다(언어가 바뀌어도 맞는다)
            PinErrorMessage(
              message: _showMismatch ? context.l10n.pinMismatch : null,
            ),
            PinInputField(
              controller: _controller,
              focusNode: _focusNode,
              maxLength: OnboardingProfile.pinLength,
            ),
          ],
        ),
      ),
    );
  }
}
