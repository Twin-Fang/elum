import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/batchim.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/app_shake.dart';
import '../../../core/widgets/elum_choice_card.dart';
import '../../../core/widgets/elum_guide_panel.dart';
import '../../../core/widgets/elum_guide_steps.dart';
import '../../../core/widgets/elum_header.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_secondary_button.dart';
import '../../../core/widgets/selectable_group.dart';
import '../../guardian/application/home_next_step.dart';
import '../application/onboarding_exit_route.dart';
import '../application/onboarding_notifier.dart';
import '../domain/onboarding_step.dart';
import 'widgets/onboarding_step_dots.dart';

/// 온보딩 마지막 단계 (#1473): 이룸이가 쓸 기기 고르기 2장 > `다음` · `나중에 할게요`
/// 다른 기기 > 연결 코드 화면(온보딩 모드). 이 기기 > 돌아오는 법 안내 창 > 홈 연결 권유 끔 + 이룸이 화면. 나중에 > 보호자 홈
class LinkDeviceStepScreen extends ConsumerStatefulWidget {
  const LinkDeviceStepScreen({super.key});

  @override
  ConsumerState<LinkDeviceStepScreen> createState() => _LinkDeviceStepScreenState();
}

/// 이룸이가 쓸 기기 2가지
enum _ElumiDeviceChoice { otherDevice, thisDevice }

class _LinkDeviceStepScreenState extends ConsumerState<LinkDeviceStepScreen> {
  /// 헤더 > 첫 카드, 카드 사이 (역할 선택 화면과 같은 값)
  static const _headerToCardsSpacing = 52.0;
  static const _cardSpacing = 16.0;

  _ElumiDeviceChoice? _selectedChoice;

  /// 고르지 않고 `다음`을 누른 횟수 (카드를 흔들어 고를 곳을 알림)
  int _missingChoiceCount = 0;

  void _onNextWithoutChoice() {
    if (_isLeaving) return;
    setState(() => _missingChoiceCount++);
    showElumToast(context, context.l10n.onboardingChooseOneToast, state: ElumStateKind.info);
  }

  /// 다음 자리로 옮기는 중 (두 번 누름 무시)
  bool _isLeaving = false;

  /// 다음: 고르기와 확정을 나눔 (잘못 눌러도 되돌릴 여지)
  Future<void> _submit() async {
    switch (_selectedChoice) {
      case _ElumiDeviceChoice.otherDevice:
        context.push(Routes.linkCodeFromOnboarding);
      case _ElumiDeviceChoice.thisDevice:
        await _startOnThisDevice();
      case null:
        return;
    }
  }

  /// 이 기기를 같이 씀: 돌아오는 법 안내 창 (닫으면 남음) > 홈 연결 권유 끔(#1435 와 같은 저장값) > 이룸이 화면 (#1535)
  Future<void> _startOnThisDevice() async {
    if (_isLeaving) return;
    // 이룸이 화면에서는 보호자용 안내를 띄우지 않음 > 넘어가기 전에 보호자에게 먼저 보여 줌
    final isConfirmed = await showThisDeviceReturnGuideDialog(context);
    if (isConfirmed != true || !mounted) return;
    setState(() => _isLeaving = true);
    // 저장 실패해도 dismiss 안에서 기록만 하고 넘어감
    await ref.read(isLinkDeviceSuggestionDismissedProvider.notifier).dismiss();
    if (!mounted) return;
    context.go(Routes.child);
  }

  /// 나중에: 보호자 홈 (go 로 온보딩 스택을 끝냄)
  Future<void> _later() async {
    if (_isLeaving) return;
    setState(() => _isLeaving = true);
    final nextRoute = await ref.read(onboardingExitRouteProvider).resolveAfterLinkStep();
    if (!mounted) return;
    context.go(nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = ref.watch(onboardingProvider).displayName;
    return PopScope(
      // 비밀암호 화면이 go 로 끝나 돌아갈 곳이 없음 > 시스템 뒤로가기 = 나중에
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _later();
      },
      child: ElumScaffold(
        // 돌아갈 화면이 없어 화살표는 숨기고 줄만 둠 (단계 점 자리, 다른 단계와 제목 높이 같음)
        onBack: _later,
        isBackButtonVisible: false,
        headerCenter: const OnboardingStepDots(step: OnboardingStep.linkDevice),
        bottomButton: ElumButton(
          label: l10n.commonNext,
          onPressed: _selectedChoice != null && !_isLeaving ? _submit : null,
          onPressedWhileDisabled: _onNextWithoutChoice,
        ),
        belowButton: ElumSecondaryButton(label: l10n.onboardingDeviceUsageLater, onTap: _isLeaving ? null : _later),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElumHeader(
                // 단계 그림: 기기 연결 3D
                illustrationAsset: AppAssets.featureIconLinkDevice,
                shouldRevealOnEnter: true,
                title: l10n.onboardingDeviceUsageTitle(name, batchimOf(name)),
                description: l10n.onboardingDeviceUsageDescription,
              ),
              SizedBox(height: _headerToCardsSpacing.h),
              AppShake(
                trigger: _missingChoiceCount,
                child: SelectableGroup<_ElumiDeviceChoice>(
                items: _ElumiDeviceChoice.values,
                selected: {?_selectedChoice},
                allowDeselect: false,
                asRadio: true,
                gap: _cardSpacing.h,
                onChanged: (next) {
                  if (_isLeaving || next.isEmpty) return;
                  setState(() => _selectedChoice = next.first);
                },
                semanticLabelOf: (choice) => '${_titleOf(choice)}, ${_descriptionOf(choice)}',
                itemBuilder: (context, choice, isSelected) => _choiceCard(choice, isSelected),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 고르기 카드 (다른 기기는 이룸이 주황, 이 기기는 보호자 포인트색: 역할 선택 화면과 같은 색 뜻)
  Widget _choiceCard(_ElumiDeviceChoice choice, bool isSelected) {
    final l10n = context.l10n;
    final colors = context.colors;
    final isOtherDevice = choice == _ElumiDeviceChoice.otherDevice;
    return ElumChoiceCard(
      highlightedWord: isOtherDevice ? l10n.onboardingDeviceUsageOtherWord : l10n.onboardingDeviceUsageThisWord,
      titleSuffix: isOtherDevice ? l10n.onboardingDeviceUsageOtherSuffix : l10n.onboardingDeviceUsageThisSuffix,
      description: _descriptionOf(choice),
      highlightColor: isOtherDevice ? colors.roleElumi : colors.checkDone,
      isSelected: isSelected,
    );
  }

  /// 카드 제목 전체 (낭독기용)
  String _titleOf(_ElumiDeviceChoice choice) => switch (choice) {
    _ElumiDeviceChoice.otherDevice =>
      '${context.l10n.onboardingDeviceUsageOtherWord}${context.l10n.onboardingDeviceUsageOtherSuffix}',
    _ElumiDeviceChoice.thisDevice =>
      '${context.l10n.onboardingDeviceUsageThisWord}${context.l10n.onboardingDeviceUsageThisSuffix}',
  };

  String _descriptionOf(_ElumiDeviceChoice choice) => switch (choice) {
    _ElumiDeviceChoice.otherDevice => context.l10n.onboardingDeviceUsageOtherDescription,
    _ElumiDeviceChoice.thisDevice => context.l10n.onboardingDeviceUsageThisDescription,
  };
}

/// 이 기기를 같이 쓸 때 돌아오는 법 안내 창: 자물쇠 그림 > 제목 > 한 줄 > 2단계 (캐릭터 > 비밀암호) > 열기(true) · 취소(false) (#1550)
Future<bool?> showThisDeviceReturnGuideDialog(BuildContext context) {
  final l10n = context.l10n;
  return showElumGuideDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => ElumGuidePanel(
      placement: ElumGuidePlacement.dialog,
      illustration: const ElumGuideIllustration(
        asset: AppAssets.featureIconPin,
        size: ElumGuideIllustrationSize.dialog,
      ),
      title: l10n.onboardingDeviceUsageThisConfirmTitle,
      description: l10n.onboardingDeviceUsageReturnTitle,
      content: [
        ElumGuideStepRow(number: 1, title: l10n.onboardingDeviceUsageReturnStepCharacter),
        ElumGuideStepRow(number: 2, title: l10n.onboardingDeviceUsageReturnStepPin),
      ],
      primaryAction: ElumGuideAction(
        label: l10n.onboardingDeviceUsageThisConfirmAction,
        onTap: () => Navigator.of(dialogContext).pop(true),
      ),
      secondaryActions: [
        ElumSecondaryButton(label: l10n.commonCancel, onTap: () => Navigator.of(dialogContext).pop(false)),
      ],
    ),
  );
}
