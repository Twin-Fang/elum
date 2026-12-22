import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/elumi_care_path.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../auth/application/auth_session_controller.dart';
import '../../profile/application/invite_inbox.dart';
import '../application/link_code_intake.dart';
import '../application/link_enter_controller.dart';
import '../data/device_link_repository.dart';
import '../domain/link_code.dart';
import 'widgets/code_entry_field.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';

/// 연결 실패의 종류. 문구가 아니라 종류를 들고 있다가 그릴 때 푼다 — 실패 순간에 문구로
/// 굳히면 언어가 바뀐 뒤에도 옛 언어로 남는다.
enum _EnterFault { formInvalid, wrongCode, expired, tooManyAttempts, offline, failed }

class _EnterError {
  const _EnterError(this.fault, [this.failure]);

  final _EnterFault fault;

  /// 서버가 준 실패. 이유를 말해 줬으면 그 문구가 기본 문구를 이긴다.
  final AppFailure? failure;

  String message(AppLocalizations l10n) {
    // 서버가 이유를 알려줬으면 그 문구가 기본 문구를 이긴다.
    String say(String fallback, String code) =>
        failure?.describe(fallback, code) ?? '$fallback ($code)';

    return switch (fault) {
      // 서버를 거치지 않은 모양 오류는 서버 404 와 코드를 나눠 제보에서 갈래를 안다
      _EnterFault.formInvalid => '${l10n.linkEnterWrongCode} (E-LINK-FORM)',
      _EnterFault.wrongCode => say(l10n.linkEnterWrongCode, 'E-LINK-404'),
      _EnterFault.expired => say(l10n.linkEnterExpired, 'E-LINK-410'),
      _EnterFault.tooManyAttempts => say(l10n.commonRetryLater, 'E-LINK-429'),
      _EnterFault.offline => say(l10n.linkEnterOffline, 'E-NET'),
      _EnterFault.failed => say(l10n.linkEnterFailed, 'E-LINK'),
    };
  }
}

/// 연결 암호 넣기 — **이룸이 휴대폰** (명세 §5-2).
///
/// 로그인 전에 서는 화면이다. 여섯 칸을 채우면 `시작하기`가 켜지고, 누르면 계정에 붙어
/// 이룸이 홈으로 간다 (Figma `코드연결` 1274:7909 · `코드연결_입력` 1274:7988).
///
/// 시안이 버튼을 그려서 **다 채워도 자동으로 보내지 않고 버튼으로 보낸다.** 여섯 자를 채우면
/// 키보드를 내려 시작하기가 가려지지 않게 한다.
///
/// PIN 화면과 달리 **시스템 키보드**를 쓴다 — 암호에 영문이 섞여 숫자패드로는 칠 수 없다.
/// 6칸 모양은 PIN과 맞추되 글자를 드러낸다(가리면 받아적을 수 없다).
///
/// ## 링크로 열렸을 때
///
/// 보호자가 보낸 연결 링크를 누르면 [linkCodeInboxProvider] 에 코드가 맡겨지고, 이 화면이 열리면서 꺼내
/// **칸에 채운다.** 자동으로 보내지 않는다 — `시작하기`는 사람이 누른다. 링크는 맞는데 코드를 못 쓰는 모양이면
/// 빈 칸으로 열고 안내만 띄운다. 이 화면이 이미 열려 있을 때 새 링크가 오면 우편함을 듣고 있다가 바로 채운다.
class LinkEnterScreen extends ConsumerStatefulWidget {
  const LinkEnterScreen({super.key});

  @override
  ConsumerState<LinkEnterScreen> createState() => _LinkEnterScreenState();
}

class _LinkEnterScreenState extends ConsumerState<LinkEnterScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  _EnterError? _error;

  /// 연결이 밖에서 끊겨 이 화면에 왔다. 보호자가 끊었거나 세션이 끝났다.
  ///
  /// 시안 §8-5 는 `다음에 열 때 연결이 끊어졌어요`를 말한다. 앱이 꺼져 있는 사이에 끊겨도 알 수 있게
  /// 저장된 표식을 읽는다 — 스스로 로그아웃한 사람에게는 서 있지 않다.
  late final bool _linkLost = ref.read(linkEnterControllerProvider).linkWasLost;

  /// 링크로 받은 연결 코드를 맡겨 두는 곳.
  late final InviteInbox _inbox = ref.read(linkCodeInboxProvider);

  /// 링크로 받은 코드가 채워져 있다 — 키보드를 올리지 않는다.
  bool _fromLink = false;

  /// 프로그램이 칸을 채우는 중. 사용자가 친 것이 아니다.
  bool _filling = false;

  /// 틀린 횟수. 값이 바뀔 때마다 칸이 한 번 흔들린다.
  int _failCount = 0;

  /// 서버에 보내는 중. 같은 암호를 두 번 보내지 않는다 — 1회용이라 두 번째는 반드시 실패한다.
  bool _sending = false;

  /// 시도 한도(429)에 걸렸다. 더 쳐도 시도만 늘고 막히므로 입력을 잠근다.
  bool _locked = false;

  String get _typed => LinkCode.normalize(_controller.text);

  @override
  void initState() {
    super.initState();
    // 링크로 열렸다면 맡겨 둔 코드를 먼저 채운다 (첫 프레임 전이라 값만 정한다).
    final pending = _inbox.take();
    if (pending != null) _apply(pending);
    _controller.addListener(_onChanged);
    _inbox.addListener(_onInbox);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_fromLink) _focusNode.requestFocus();
    });
  }

  /// 이 화면이 열려 있는 동안 새 링크가 왔다. 보내는 중이거나 잠겼으면 우편함에 그대로 둔다.
  void _onInbox() {
    if (!mounted || _sending || _locked) return;
    final pending = _inbox.take();
    if (pending == null) return;
    setState(() => _apply(pending));
  }

  /// 링크로 받은 코드를 칸에 채운다. 못 쓰는 모양이면 칸을 비우고 안내만 띄운다.
  void _apply(PendingInvite pending) {
    final code = pending.code;
    _filling = true;
    _controller.text = code ?? '';
    _filling = false;
    _fromLink = code != null;
    _error = code == null ? const _EnterError(_EnterFault.formInvalid) : null;
    // 채워진 칸을 키보드가 가리지 않게 한다
    if (code != null && mounted) _focusNode.unfocus();
  }

  @override
  void dispose() {
    _inbox.removeListener(_onInbox);
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (_sending || _locked || _filling) return;
    // 사용자가 손대면 링크로 채운 상태가 아니다
    _fromLink = false;
    // 칸과 시작하기(여섯 자일 때만 켜짐)를 다시 그린다
    setState(() {});
    // 다 채우면 키보드를 내린다 — 시작하기가 키보드에 가려져 있으면 누를 곳을 찾지 못한다.
    // 보내는 것은 사람이 누를 때다(시안이 버튼을 그렸다).
    if (_typed.length == LinkCode.length) _focusNode.unfocus();
  }

  Future<void> _submit() async {
    if (_sending || _locked) return;
    final code = _typed;
    if (!LinkCode.hasValidShape(code)) {
      // 우리가 만들 수 없는 모양은 서버에 보내지 않는다 — 시도 횟수만 축낸다.
      _fail(const _EnterError(_EnterFault.formInvalid));
      return;
    }

    setState(() => _sending = true);
    _focusNode.unfocus();
    final result = await ref.read(linkEnterControllerProvider).redeem(code);
    if (!mounted) return;
    setState(() => _sending = false);

    switch (result.outcome) {
      case RedeemOutcome.linked:
        context.go(Routes.child);
      case RedeemOutcome.notFound:
        _fail(const _EnterError(_EnterFault.wrongCode));
      case RedeemOutcome.expired:
        _fail(const _EnterError(_EnterFault.expired));
      case RedeemOutcome.tooManyAttempts:
        _fail(_EnterError(_EnterFault.tooManyAttempts, result.failure), lock: true);
      case RedeemOutcome.offline:
        // 입력을 남긴다 — 인터넷이 돌아오면 다시 칠 필요 없이 시작하기만 누르면 된다
        setState(() => _error = _EnterError(_EnterFault.offline, result.failure));
      case RedeemOutcome.failed:
        _fail(_EnterError(_EnterFault.failed, result.failure));
    }
  }

  /// 실패 — 입력을 비우고 흔들어 알린다. 붉은 경고를 크게 쓰지 않는다 (§5-2).
  void _fail(_EnterError error, {bool lock = false}) {
    _controller.clear();
    setState(() {
      _error = error;
      _failCount++;
      _locked = lock;
    });
    if (lock) return;
    // 다음 프레임에 연다 — 화면에 처음 들어올 때와 같은 방식이다. 같은 프레임에서
    // 포커스를 잡으면 Android 가 키보드를 올리지 않았다 (실측).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openKeyboard();
    });
  }

  /// 키보드를 연다 — **포커스가 이미 있어도** 입력 연결을 새로 잡는다.
  ///
  /// 보낼 때 키보드를 내린 뒤 실패하면 포커스만 남는다. 이때 `requestFocus` 는
  /// 이미 포커스가 있어 아무 일도 하지 않는다.
  ///
  /// 키보드만 다시 띄우면(`TextInput.show`) **친 글자가 칸에 들어가지 않는다** —
  /// 입력 연결은 끊긴 채다 (Android). 그래서 포커스를
  /// 한 번 풀고 다음 프레임에 다시 잡아 연결부터 새로 만든다.
  void _openKeyboard() {
    if (_locked) return;
    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
      return;
    }
    _focusNode.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  /// 시안 `1274:7909` — 뒤로가기 하단(119)에서 코드 칸 윗변(339)까지.
  /// 머리 글(제목 + 설명)이 한 줄이든 두 줄이든 칸이 이 자리에 선다.
  static const _headerRegionHeight = 220.0;


  /// 뒤로가기. **어떤 길로 들어왔든 막다른 화면이 되지 않게 한다**.
  ///
  /// 이 화면은 여러 곳에서 온다 — 역할 선택, 앱 시작, 세션 종료. 아래에 돌아갈 화면이 없으면 pop 이 아무 일도
  /// 하지 않아 사용자가 갇혔다. 그때는 [linkEnterBackTarget] 과 같은 규칙으로 갈 곳을 정해 직접 옮긴다.
  void _back() {
    if (context.canPop()) {
      context.popOrHome();
      return;
    }
    context.go(
      linkEnterBackTarget(
        hasSession: ref.read(authSessionControllerProvider).hasSession,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;
    // 보호자 휴대폰에서 코드를 찾는 길
    final guidePath = elumiCarePath(l10n, l10n.guardianSettingsLinkConnect);

    return ElumScaffold(
      onBack: _back,
      isBackEnabled: !_sending,
      // 여섯 칸을 다 채워야 켜진다. 보내는 중에는 다시 누를 수 없다 — 1회용 암호다.
      bottomButton: ElumButton(
        label: l10n.linkEnterStartButton,
        loading: _sending,
        onPressed: _typed.length == LinkCode.length && !_sending && !_locked
            ? _submit
            : null,
        // 여섯 칸을 다 채우기 전에 누름: 칸으로 커서 (빈 칸이 어디인지 보이게)
        onPressedWhileDisabled: _sending || _locked ? null : _openKeyboard,
      ),
      // 큰 글자에서 안내가 길어지면 스크롤 (머리 영역은 최소 높이로 두어 기본 크기 자리는 그대로)
      child: SingleChildScrollView(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: _headerRegionHeight.h),
            child: ElumHeader(
              title: l10n.linkEnterTitle,
              // 틀린 암호 안내가 있으면 그것이 먼저다 — 지금 일어난 일이다.
              // 안내(시안 문구)의 밑줄 친 부분이 보호자 휴대폰에서 코드를 찾는 길이다.
              description:
                  error?.message(l10n) ??
                  (_linkLost ? l10n.linkEnterLinkLost : l10n.linkEnterGuide(guidePath)),
              underlinedInDescription: error == null && !_linkLost
                  ? guidePath
                  : null,
            ),
          ),
          CodeEntryField(
            controller: _controller,
            focusNode: _focusNode,
            value: _typed,
            semanticsLabel: l10n.linkEnterInputLabel,
            onTap: _openKeyboard,
            failCount: _failCount,
            hasError: error != null,
            sending: _sending,
            enabled: !_locked,
            figma: true,
            // 키보드 완료도 시작하기와 같다 — 여섯 글자일 때만
            onSubmitted: () {
              if (_typed.length == LinkCode.length) _submit();
            },
          ),
        ],
        ),
      ),
    );
  }
}
