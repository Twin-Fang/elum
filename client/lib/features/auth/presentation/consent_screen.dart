import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/state/busy_state_mixin.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/elum_dialog.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_spinner.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/show_failure.dart';
import '../application/consent_controller.dart';
import '../data/consent_document_repository.dart';
import '../domain/consent_bundle.dart';
import 'consent_document_screen.dart';
import 'widgets/consent_all_agree_button.dart';
import 'widgets/consent_row.dart';
import '../../../core/router/routes.dart';
import '../../../core/router/app_transitions.dart';

/// 약관 동의 화면. 로그인 직후, 이룸이 정보를 받기 전에 선다.
///
/// Figma `739:3747`(미동의) · `726:5056`(전체 동의) — 같은 화면의 두 상태다.
/// 전체 동의 버튼 344×68 y=223, 항목 344×50 y=308부터 58 간격, CTA y=675.
///
/// **항목을 하나로 뭉치지 않는다.** 개인정보보호법은 필수와 선택을 나누어 받도록
/// 하며, 뭉쳐 받은 동의는 무효가 될 수 있다.
///
/// 문구는 서버에서 온다. 서버를 못 보면 캐시, 그것도 없으면 앱에 담긴
/// 기본값으로 떨어지므로 **이 화면이 비는 경우는 없다.**
class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen>
    with BusyStateMixin<ConsentScreen> {
  /// 부제 하단(193) → 전체 동의 버튼(223). ElumHeader가 제목·부제를 y=131·177에
  /// 세우므로 여기서 남은 30만 띄운다. `headerToContent`(52)를 쓰면 22가 밀린다.
  static const _headerToAllAgree = 30.0;

  /// 전체 동의 버튼 하단(291) → 첫 항목(307, 시안 726:5056 체크 원 가운데 332 - 줄 절반 25)
  static const _allAgreeToItems = 16.0;

  final _checked = <String>{};

  bool _isSubmitting = false;

  bool _allRequiredChecked(ConsentBundle bundle) =>
      bundle.requiredItems.every((item) => _checked.contains(item.key));

  /// 모두 켜져 있는가. 버튼이 `전체 동의`이므로 **선택 항목까지** 본다.
  bool _allChecked(ConsentBundle bundle) =>
      bundle.items.every((item) => _checked.contains(item.key));

  /// 일괄 동의는 **이름 그대로 전부** 켠다.
  ///
  /// 필수만 켜면 `전체 동의`라는 이름과 동작이 어긋나 사용자가 다 켜진 줄 알고 넘어간다.
  /// 항목마다 체크가 보이고 선택 항목만 따로 끌 수도 있으므로 모르고 동의하는 일은 없다.
  void _toggleAll(ConsentBundle bundle) {
    setState(() {
      if (_allChecked(bundle)) {
        _checked.clear();
      } else {
        _checked.addAll(bundle.items.map((item) => item.key));
      }
    });
  }

  Future<void> _submit(ConsentBundle bundle) async {
    // 나가는 중(로그아웃)이거나 이미 제출 중이면 새로 보내지 않는다.
    if (busy || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    final failure = await ref
        .read(consentControllerProvider)
        .agree(
          // 켠 것만 동의로 보낸다. 고정값을 보내면 켜지 않은 항목이 동의로 남는다.
          agreedKeys: Set.of(_checked),
          // **화면에 보여준 것**의 버전이다. 캐시나 기본값을 보여줬다면 그 버전으로
          // 남아야 한다 — 보지 않은 문서에 동의한 것으로 기록하면 안 된다.
          version: bundle.version,
        );

    if (!mounted) return;

    // 실패 > 앱 공통 실패 팝업 (서버 문구 우선, 에러 코드 줄). 체크 상태는 그대로 두고 다시 누르면 다시 보냄
    if (failure != null) {
      setState(() => _isSubmitting = false);
      await showFailure(
        context,
        failure,
        fallback: context.l10n.consentSaveFailed,
        fallbackCode: 'E-CONSENT',
      );
      return;
    }

    // 동의를 마쳤으니 이제 누가 쓰는 휴대폰인지 묻는다.
    // 보호자인지 이룸이인지에 따라 다음 화면이 갈린다 — 여기서 바로 이름을
    // 물으면 이룸이 휴대폰이 보호자 온보딩으로 빨려 들어간다.
    context.go(Routes.roleSelect);
  }

  /// 동의 없이 나가기 (뒤로가기 버튼·시스템 뒤로가기 공통): 확인 창 > 로그아웃 > 로그인 (#1535)
  ///
  /// 토큰만 남겨두면 다음 실행에서 동의 화면을 건너뛰고 들어올 수 있어 로그아웃까지 한다.
  /// 잃는 것이 없어 아이콘 없는 일반 확인
  Future<void> _leave() async {
    // 제출 중에는 나가지 않는다 — 동의 저장과 로그아웃이 엇갈린다.
    if (_isSubmitting || busy) return;
    final l10n = context.l10n;
    final isConfirmed = await showElumDialog<bool>(
      context: context,
      title: l10n.consentLeaveTitle,
      message: l10n.consentLeaveMessage,
      keepWordsInMessage: true,
      actions: [
        ElumDialogAction(
          label: l10n.commonCancel,
          value: false,
          tone: ElumDialogTone.neutral,
        ),
        ElumDialogAction(label: l10n.consentLeaveAction, value: true),
      ],
    );
    if (isConfirmed != true || !mounted) return;
    // null 이면 이미 나가는 중이라 실행하지 않은 것.
    final done = await runBusy(() async {
      await ref.read(consentControllerProvider).logout();
      return true;
    });
    if (done == null || !mounted) return;
    context.go(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    final bundle = ref.watch(consentBundleProvider);

    return PopScope(
      // 뒤로가기로 빠져나가면 동의 없이 화면이 열린다. 나가려면 로그아웃이어야 한다.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      // 읽어 오는 동안에도 **헤더는 그대로 선다.** 흰 화면을 띄우면 로그인이
      // 실패한 것처럼 보인다. 이 대기는 첫 실행에만 있고 3초를 넘지 않는다.
      //
      // `orElse`로 묶은 이유 — 이 provider는 실패하지 않는다. 서버·캐시가 모두
      // 없으면 앱 번들 기본값이 온다. 그래도 error를 대비해 두는 것은,
      // 예상 못 한 예외로 **가입이 통째로 막히는 것을 막기 위해서**다.
      child: bundle.maybeWhen(
        data: _content,
        orElse: () =>
            bundle.hasError ? _content(ConsentBundle.bundled) : _waiting(),
      ),
    );
  }

  /// 약관을 읽어 오는 동안. 골격은 같고 누를 것만 비활성이다.
  Widget _waiting() {
    return ElumScaffold(
      onBack: _leave,
      bottomButton: ElumButton(label: context.l10n.commonNext, onPressed: null),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElumHeader(
              title: context.l10n.consentTitle,
              shouldRevealOnEnter: true,
            ),
            SizedBox(height: context.space.headerToContent.h),
            // 불러오는 동안은 글 대신 동그라미 (낭독은 안내 문구)
            Semantics(label: context.l10n.consentLoading, child: const Center(child: ElumSpinner())),
          ],
        ),
      ),
    );
  }

  Widget _content(ConsentBundle bundle) {
    final allRequired = _allRequiredChecked(bundle);

    return ElumScaffold(
      // 잘못 고른 계정에서 나가는 길 (iOS 는 이 버튼뿐)
      onBack: _leave,
      isBackEnabled: !_isSubmitting && !busy,
      bottomButton: ElumButton(
        label: _isSubmitting
            ? context.l10n.consentSaving
            : context.l10n.commonNext,
        loading: _isSubmitting,
        onPressed: allRequired && !busy ? () => _submit(bundle) : null,
        onPressedWhileDisabled: () =>
            showElumToast(context, context.l10n.consentRequiredToast, state: ElumStateKind.info),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElumHeader(
              title: context.l10n.consentTitle,
              shouldRevealOnEnter: true,
              // 부제가 상태를 말한다. 왜 `다음`이 꺼져 있는지 여기서만 알 수 있다 —
              // 고정 문구로 두면 비활성 버튼 앞에서 막힌 사람이 이유를 모른다.
              description: allRequired
                  ? context.l10n.consentDescriptionReady
                  : context.l10n.consentDescriptionNeeded,
            ),
            SizedBox(height: _headerToAllAgree.h),

            ConsentAllAgreeButton(
              checked: _allChecked(bundle),
              onTap: () => _toggleAll(bundle),
            ),
            SizedBox(height: _allAgreeToItems.h),

            for (final item in bundle.items) ...[
              ConsentRow(
                item: item,
                isChecked: _checked.contains(item.key),
                onToggle: () => setState(() {
                  if (!_checked.remove(item.key)) _checked.add(item.key);
                }),
                onOpen: () => Navigator.of(context).push(
                  slideRoute<void>(ConsentDocumentScreen(item: item)),
                ),
              ),
              SizedBox(height: ConsentRow.gap.h),
            ],
          ],
        ),
      ),
    );
  }
}
