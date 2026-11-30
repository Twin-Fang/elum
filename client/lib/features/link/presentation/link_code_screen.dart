import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/batchim.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/network/app_failure.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_secondary_button.dart';
import '../../../core/widgets/elum_dialog.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../onboarding/application/onboarding_exit_route.dart';
import '../../onboarding/application/onboarding_notifier.dart';
import '../../profile/application/profile_session.dart';
import '../application/issued_code_memory.dart';
import '../application/link_code_controller.dart';
import '../domain/link_code_link.dart';
import '../domain/link_status.dart';
import 'widgets/issued_code_actions.dart';
import 'widgets/issued_code_panel.dart';
import '../../../core/router/pop_or_home.dart';

/// 연결 암호 만들기: 보호자 휴대폰이 이룸이 휴대폰에 알려 줄 6글자 암호를 만든다.
///
/// 진입이 둘이고 시안이 다르다.
///
/// | | 온보딩 (`732:5334`) | 설정 (`1532:6671`) |
/// | --- | --- | --- |
/// | 네비게이션 제목 | 없음 | `이룸이 휴대폰 연결` |
/// | 뒤로가기 y · 제목 y | 79 · 131 | 67 · 147 |
/// | 하단 | `링크로 보내기`(보조) > `시작하기` > `나중에 할게요` | `링크로 보내기` 하나 |
///
/// 코드 아래는 둘 다 `코드 복사하기` > `09:59 뒤에 코드가 바껴요`다.
/// 설정에서는 이미 앱 안이라 `시작하기`가 갈 곳이 없다: 연결하면 팝업으로 알리고 뒤로가기로 돌아간다.
///
/// ## 상태 셋 (Figma 732:5334 · 732:5702 · 732:5850)
///
/// | | 암호 | 복사하기 · 타이머 | CTA |
/// | --- | --- | --- | --- |
/// | 대기 | 보임 | 있음 | 비활성 |
/// | 연결 성공 | 보임 | — | 팝업이 덮는다 |
/// | 연결됨 | 보임 | **없음** | **활성** |
///
/// ## 시간이 다 되면
///
/// `만료`라 말하지 않는다. 아무것도 누르지 않아도 새 코드를 조용히 받아 타이머를 다시 돌린다.
/// 새로 받지 못하면(실패) 복사하기 자리에 `다시 만들기` 칩과 에러 코드가 선다.
///
/// ## 다시 들어오기
///
/// 나갔다 들어와도 서버에 아직 살아 있는 코드면 같은 코드를 보여 준다 ([IssuedCodeMemory]).
/// 새로 만드는 것은 `다시 만들기`를 눌렀을 때와 기억한 코드를 못 쓸 때뿐이다.
class LinkCodeScreen extends ConsumerStatefulWidget {
  const LinkCodeScreen({super.key, this.fromOnboarding = false});

  final bool fromOnboarding;

  @override
  ConsumerState<LinkCodeScreen> createState() => _LinkCodeScreenState();
}

class _LinkCodeScreenState extends ConsumerState<LinkCodeScreen> {
  IssuedLinkCode? _issued;
  bool _loading = true;

  /// 시간이 다 된 코드를 새 코드로 바꾸는 중. 스피너 없이 옛 코드를 그대로 둔다.
  bool _isRenewing = false;

  // 문구가 아니라 실패 자체를 들고 있다가 그릴 때 푼다 — 실패 순간에 문구로 굳히면
  // 언어가 바뀐 뒤에도 옛 언어로 남는다.
  AppFailure? _issueFailure;

  /// 남은 시간을 1초마다 다시 그린다. 시안이 `09:59`를 초까지 보여준다.
  Timer? _ticker;

  /// 연결됐는지 주기적으로 확인한다. 보호자가 이 화면을 보고 있는 동안
  /// 이룸이 휴대폰이 암호를 넣으면 **여기서 바로 알아야** 한다.
  Timer? _poller;

  // 연결 상태를 묻는 중인가 (응답이 3초보다 느리면 다음 박자는 건너뜀, 요청이 쌓이지 않게)
  bool _isPollingStatus = false;

  bool _linked = false;

  /// 성공 팝업을 두 번 띄우지 않는다. 폴링이 한 박자 늦게 또 돌 수 있다.
  bool _celebrated = false;

  /// 설정 진입 시안(`1027:4617`)의 뒤로가기 y와 제목 y.
  /// 설정 묶음은 전부 67/147 이다 — 온보딩 계열(79/131)과 12·16씩 다르다.
  static const _settingsBackTop = ElumScaffold.settingsBackTop;
  static const _settingsTitleY = 147.0;

  /// 온보딩 시안의 `링크로 보내기`(y=593~659)와 `시작하기`(y=675) 사이 (Figma 1532:6801).
  static const _onboardingButtonGap = 16.0;

  @override
  void initState() {
    super.initState();
    _issue();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _poller?.cancel();
    super.dispose();
  }

  /// 이 화면이 열릴 때 이미 붙어 있던 휴대폰들. 새로 붙은 것만 `연결 성공`이다.
  /// 다시 만들기를 눌러도 처음 기준을 유지한다 — 그사이 붙은 것은 새로 붙은 것이다.
  Set<String>? _knownLinkIds;

  /// 기억한 코드의 열쇠. 이룸이마다 따로 둔다.
  late final String _memoryKey = IssuedCodeMemory.linkKey(
    ref.read(profileSessionProvider).selectedId,
  );

  /// [force] 가 true 면 기억한 코드를 쓰지 않고 새로 발급한다 (`코드 다시 만들기`).
  /// [isSilent] 가 true 면 스피너를 띄우지 않는다 (시간이 다 된 코드의 자동 교체 - 화면이 깜빡이지 않게).
  Future<void> _issue({bool force = false, bool isSilent = false}) async {
    setState(() {
      _loading = !isSilent;
      _isRenewing = isSilent;
      _issueFailure = null;
    });
    final memory = ref.read(issuedCodeMemoryProvider);

    if (!force) {
      LinkStatus? status;
      // 서버가 아는 내 미사용 암호의 만료와 같으면 같은 암호다. 이때 받은 목록이 곧 연결 기준이 된다.
      final reused = await memory.recallLive(_memoryKey, () async {
        final r = await ref.read(linkCodeControllerProvider).statusResult();
        if (!r.isOk) throw r.failure!;
        status = r.value;
        return r.value!.pendingExpiresAt;
      });
      if (!mounted) return;
      if (reused != null) {
        _knownLinkIds ??= status?.devices.map((d) => d.linkId).toSet();
        setState(() {
          _issued = reused;
          _loading = false;
          _isRenewing = false;
        });
        _startTimers();
        return;
      }
    }
    // 기준은 암호를 만드는 것과 함께 잡는다 — 새 암호는 아직 쓰이지 않았으니 목록에 끼지 않는다.
    final (attempt, before) = await ref
        .read(linkCodeControllerProvider)
        .issue(withBaseline: _knownLinkIds == null);
    if (before != null && before.isOk) {
      _knownLinkIds ??= before.value!.devices.map((d) => d.linkId).toSet();
    }
    if (!mounted) return;

    if (!attempt.isOk) {
      setState(() {
        _loading = false;
        _isRenewing = false;
        // 서버가 이유를 알려줬으면 그 문구를 그대로 쓴다 — 그릴 때 푼다.
        _issueFailure = attempt.failure;
      });
      return;
    }

    memory.remember(_memoryKey, attempt.value!);
    setState(() {
      _issued = attempt.value;
      _loading = false;
      _isRenewing = false;
    });
    _startTimers();
  }

  void _startTimers() {
    _ticker?.cancel();
    _poller?.cancel();
    // 남은 시간을 초까지 보여주므로 1초마다 다시 그린다. 시간이 다 되면 멈추고 새 코드로 바꾼다.
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      final isExpired = _issued?.isExpired ?? true;
      if (isExpired) t.cancel();
      setState(() {});
      // 새 코드를 조용히 받는다 (실패하면 다시 만들기 칩이 대신 나온다)
      if (isExpired && !_linked) _issue(force: true, isSilent: true);
    });
    // 3초는 서버에 부담이 크지 않으면서 사람이 기다린다고 느끼지 않는 간격이다.
    _poller = Timer.periodic(const Duration(seconds: 3), (t) async {
      if (!mounted) return t.cancel();
      if (_isPollingStatus) return;
      _isPollingStatus = true;
      final attempt = await ref
          .read(linkCodeControllerProvider)
          .statusResult()
          .whenComplete(() => _isPollingStatus = false);
      if (!mounted) return;
      // 못 물었으면 이번 박자는 건너뛴다 — 실패를 `연결 없음`으로 읽으면 안 된다.
      if (!attempt.isOk) return;
      final ids = attempt.value!.devices.map((d) => d.linkId).toSet();
      // **이 화면이 열린 뒤 새로 붙은 휴대폰만** 성공으로 알린다. 이미 연결된 보호자가
      // 새 암호를 만들러 들어오면 기존 연결을 방금 성공한 것처럼 팝업을 띄우게 된다. 열 때 기준을 못
      // 잡았으면(첫 조회 실패) 처음 성공한 응답을 기준으로 삼는다 — 틀리게 알리는 것보다 낫다.
      final known = _knownLinkIds ??= ids;
      if (ids.difference(known).isNotEmpty) {
        t.cancel();
        _ticker?.cancel();
        setState(() => _linked = true);
        _celebrate();
      }
    });
  }

  /// 연결 성공 팝업 > (설정에서 연 화면) 닫으면 이전 화면으로
  ///
  /// 온보딩은 팝업을 닫아도 머문다 — 연결됨 상태를 눈으로 확인하고 `시작하기`를 누르는 것이 시안의 흐름이다.
  /// 설정은 더 할 일이 없어 초대 코드처럼 닫는다 (코드는 이미 쓰여 공유도 꺼짐)
  Future<void> _celebrate() async {
    if (_celebrated) return;
    _celebrated = true;
    // 암호가 쓰였다 — 기억해 둔 암호는 더 보여 줄 수 없다.
    ref.read(issuedCodeMemoryProvider).forget(_memoryKey);
    await showElumDialog<void>(
      context: context,
      icon: ElumDialogIcon.success,
      title: context.l10n.linkCodeSuccessTitle,
    );
    if (!mounted || widget.fromOnboarding) return;
    context.popOrHome();
  }

  /// 연결되면 코드는 이미 쓰였다. 만드는 중이거나 실패한 때도 보낼 코드가 없다.
  bool get _isShareable => !_linked && !_loading && _issueFailure == null;

  String _shareMessage(IssuedLinkCode issued) =>
      LinkCodeLink.shareMessage(issued.code, validFor: issued.remaining());

  /// 온보딩에서 연 화면의 `시작하기` · `나중에 할게요`: 알림 켜기 안내 차례면 안내, 아니면 홈
  Future<void> _continueOnboarding() async {
    final nextRoute = await ref.read(onboardingExitRouteProvider).resolveAfterLinkStep();
    if (!mounted) return;
    context.go(nextRoute);
  }

  /// 이룸이 이름. 비어 있으면 `이룸이`로 대신한다 — 온보딩을 건너뛰고 설정에서
  /// 바로 들어오면 이름이 없을 수 있다. `의`는 받침과 무관해 그냥 붙는다.
  String get _elumiName {
    final name = ref.watch(onboardingProvider).childNickname.trim();
    return name.isEmpty ? context.l10n.commonElumiName : name;
  }

  @override
  Widget build(BuildContext context) {
    final issued = _issued;
    // 설정에서 들어온 화면은 머리와 하단이 통째로 다르다 (클래스 주석의 표).
    final fromSettings = !widget.fromOnboarding;

    return ElumScaffold(
      onBack: context.popOrHome,
      title: fromSettings ? context.l10n.linkCodeSettingsTitle : null,
      backTop: fromSettings ? _settingsBackTop : null,
      // 온보딩 시안은 연결되기 전에도 버튼을 **보여주되 누를 수 없게** 둔다
      // (732:5334): 다음 할 일을 알려주는 이정표라 자리를 비우지 않는다.
      // 설정 시안(`1532:6671`)은 `링크로 보내기` 하나가 하단 버튼이다.
      bottomButton: fromSettings
          ? IssuedCodeShareButton(
              issued: _isShareable ? issued : null,
              shareMessage: _shareMessage,
              shareFailCode: 'E-LINK-SHARE',
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IssuedCodeShareButton(
                  issued: _isShareable ? issued : null,
                  shareMessage: _shareMessage,
                  shareFailCode: 'E-LINK-SHARE',
                  isSecondary: true,
                ),
                SizedBox(height: _onboardingButtonGap.h),
                ElumButton(
                  label: context.l10n.linkCodeStartButton,
                  onPressed: _linked ? _continueOnboarding : null,
                ),
              ],
            ),
      // `나중에 할게요`는 CTA 아래 보조 버튼으로 붙는다.
      //
      // **연결된 뒤에도 남는다** — 시안 `732:5850`이 그렇게 그려져 있다.
      // 누르면 `시작하기`와 같은 곳으로 가므로 숨겨 봐야 얻는 것이 없다.
      belowButton: widget.fromOnboarding
          ? ElumSecondaryButton(label: context.l10n.linkCodeLater, onTap: _continueOnboarding)
          : null,
      // 글꼴을 키우면(2.0) 제목 두 줄·설명·암호·타이머·칩이 한 화면을 넘는다.
      // 고정 높이 칸에 두면 아래가 넘쳐 잘리므로 스크롤로 끝까지 볼 수 있게 한다
      // 글꼴 1.0 에서는 다 들어와 움직이지 않는다.
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElumHeader(
              hasBackButton: true,
              // 설정 시안은 제목이 147에서 시작한다 — 뒤로가기 줄에 제목이 함께
              // 서면서 머리가 107에서 끝나기 때문이다.
              titleY: fromSettings ? _settingsTitleY : null,
              title: context.l10n.linkCodeAskTitle(_elumiName, batchimOf(_elumiName)),
              // 코드를 한 번도 못 받았으면 설명은 그대로 두고 아래 코드 자리에 실패 + 다시 시도 (막다른 길 없게)
              // 받아 둔 코드가 있는데 새로 받기만 실패했으면 설명 자리에 이유 (서버 문구가 기본 문구를 이김)
              description:
                  (issued == null
                      ? null
                      : _issueFailure?.describe(
                          context.l10n.linkCodeIssueFailedFallback,
                          'E-LINK-NEW',
                        )) ??
                  context.l10n.linkCodeEnterHint(_elumiName, batchimOf(_elumiName)),
            ),
            IssuedCodePanel(
              loading: _loading,
              issued: issued,
              replacement: issued == null && _issueFailure != null
                  ? ElumErrorView.failure(
                      _issueFailure,
                      fallback: context.l10n.linkCodeIssueFailedFallback,
                      fallbackCode: 'E-LINK-NEW',
                      onRetry: () => _issue(force: true),
                      compact: true,
                    )
                  : null,
              isRenewing: _isRenewing,
              // 연결되면 복사하기도 타이머도 사라진다: 더 기다릴 이유가 없다.
              showStatus: !_linked,
              onRetry: () => _issue(force: true),
              onCopy: () => copyIssuedCode(context, issued),
            ),
          ],
        ),
      ),
    );
  }
}
