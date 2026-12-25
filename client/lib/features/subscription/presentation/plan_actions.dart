import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/config/app_config.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/elum_dialog.dart';
import '../../../core/widgets/elum_guide_panel.dart';
import '../../../core/widgets/elum_guide_steps.dart';
import '../../../core/widgets/gem_loading_centerpiece.dart';
import '../../../core/widgets/show_failure.dart';
import '../../member/domain/member_subscription.dart';
import '../application/plan_status_providers.dart';
import '../application/store_purchase_coordinator.dart';
import '../data/store_billing_client.dart';
import '../domain/plan_catalog.dart';
import '../domain/plan_error_code.dart';

/// 결제: 보호자 암호 확인 > 결제창 (결과는 결제 단계로 화면에 옴). 암호를 안 넣고 돌아오면 아무것도 안 함
Future<void> confirmGuardianAndBuy(
  BuildContext context,
  WidgetRef ref,
  PlanOffer offer,
) async {
  final isConfirmed = await context.push<bool>(Routes.guardianPlanPin);
  if (isConfirmed != true || !context.mounted) return;
  await ref.read(storePurchaseCoordinatorProvider).buy(offer);
}

/// 이 기기의 스토어가 App Store 인가 (스토어별 확인 경로 · 버튼 문구, 아니면 Play 스토어)
bool get isAppStoreDevice => defaultTargetPlatform == TargetPlatform.iOS;

/// 구매 복원: 대기 팝업 > 복원 > 결과 팝업 (되찾음 · 없음 + 확인할 계정 · 실패 + 코드)
Future<void> restorePlanPurchases(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n; // await 뒤 context 를 읽지 않으려고 미리 잡음
  unawaited(
    showElumGuideDialog<void>(
      context: context,
      builder: (_) => const PopScope(canPop: false, child: _RestoringPanel()),
    ),
  );
  final outcome = await ref.read(storePurchaseCoordinatorProvider).restore();
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pop();

  switch (outcome.result) {
    case PlanRestoreResult.restored:
      await showElumDialog<void>(
        context: context,
        icon: ElumDialogIcon.success,
        title: l10n.planRestoreDone,
        actions: [ElumDialogAction(label: l10n.commonConfirm)],
      );
    case PlanRestoreResult.stillChecking:
      await showElumDialog<void>(
        context: context,
        title: l10n.planVerificationPendingTitle,
        message: l10n.planVerificationPendingBody,
        actions: [ElumDialogAction(label: l10n.commonConfirm)],
      );
    case PlanRestoreResult.nothingToRestore:
      await showPlanRestoreNothingDialog(context);
    case PlanRestoreResult.failed:
      await showFailure(
        context,
        outcome.failure,
        title: l10n.planRestoreFailedTitle,
        fallback: l10n.planFailedFallback,
        fallbackCode: PlanErrorCode.restore,
      );
  }
}

/// 프로모션 코드 입력: iOS 는 App Store 코드 시트, Android 는 Play 코드 입력 화면 (받은 상품은 구매 소식으로 와서 서버 확인)
Future<void> openStoreCodeRedemption(BuildContext context, WidgetRef ref) async {
  final isOpened = isAppStoreDevice
      ? await _presentAppStoreCodeSheet(ref)
      : await _openExternal(AppConfig.playCodeRedemptionUrl, step: 'redeem');
  if (isOpened || !context.mounted) return;
  await showFailure(
    context,
    null,
    fallback: context.l10n.planRedeemCodeFailed,
    fallbackCode: PlanErrorCode.redeemCode,
  );
}

/// App Store 코드 시트 띄우기. 띄웠으면 true
Future<bool> _presentAppStoreCodeSheet(WidgetRef ref) async {
  try {
    await ref.read(storeBillingClientProvider).presentCodeRedemptionSheet();
    return true;
  } catch (error, stack) {
    AppLogger.error('[plan redeem] code sheet failed', error, stack);
    return false;
  }
}

/// 스토어 구독 관리 화면 열기 (해지·결제 수단 변경은 스토어에서만 가능)
/// 스토어는 결제한 곳 기준 (App Store 구독을 Android 기기에서 열어도 App Store), 모르면 이 기기 스토어
Future<void> openSubscriptionManagement(BuildContext context, WidgetRef ref) async {
  final subscription = ref.read(memberSubscriptionProvider);
  final storePlatform = switch (subscription?.source) {
    SubscriptionSource.appleIap => TargetPlatform.iOS,
    SubscriptionSource.googleIap => TargetPlatform.android,
    _ => defaultTargetPlatform,
  };
  final url = AppConfig.subscriptionManagementUrl(
    storePlatform,
    productId: subscription?.productId,
  );
  final isOpened = url != null && await _openExternal(url, step: 'manage');
  if (isOpened || !context.mounted) return;
  await showFailure(
    context,
    null,
    fallback: context.l10n.planManageFailed,
    fallbackCode: PlanErrorCode.manage,
  );
}

/// 이용약관: 게시 주소가 있으면 브라우저, 없으면 앱 안 약관 화면
Future<void> openTermsOfUse(BuildContext context) async {
  final url = Uri.tryParse(AppConfig.termsOfUseUrl);
  if (url == null || !url.hasScheme) {
    await context.push<void>(Routes.guardianTerms);
    return;
  }
  await _openLegalLink(context, url);
}

/// 개인정보처리방침 게시 페이지
Future<void> openPrivacyPolicy(BuildContext context) async {
  final url = Uri.tryParse(AppConfig.privacyPolicyUrl);
  if (url == null) return;
  await _openLegalLink(context, url);
}

Future<void> _openLegalLink(BuildContext context, Uri url) async {
  if (await _openExternal(url, step: 'legal') || !context.mounted) return;
  await showFailure(
    context,
    null,
    fallback: context.l10n.planLinkFailed,
    fallbackCode: PlanErrorCode.legalLink,
  );
}

/// https 주소만 외부 앱(브라우저·스토어)으로 연다. 열었으면 true
Future<bool> _openExternal(Uri url, {required String step}) async {
  if (url.scheme != 'https') return false;
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } catch (error, stack) {
    AppLogger.error('[plan link] open failed', error, stack, {'step': step, 'host': url.host});
    return false;
  }
}

/// 구매 복원 대기 창 (광고 대기와 같은 안내 뼈대, 스피너가 그림 자리). 닫을 수 없음 — 끝나면 흐름이 직접 닫음
class _RestoringPanel extends StatelessWidget {
  const _RestoringPanel();

  @override
  Widget build(BuildContext context) {
    return ElumGuidePanel(
      placement: ElumGuidePlacement.dialog,
      illustration: GemLoadingCenterpiece.compact(),
      title: context.l10n.planRestoring,
    );
  }
}

/// 되찾을 구독이 없음 안내 창 띄우기 (구매 복원 결과)
Future<void> showPlanRestoreNothingDialog(BuildContext context) => showElumGuideDialog<void>(
  context: context,
  barrierDismissible: true,
  builder: (_) => const _RestoreNothingPanel(),
);

/// 되찾을 구독이 없음 안내 창: 그림 > 제목 > 한 줄 > 확인할 것 2단계 (스토어 계정 > 같은 로그인) > 확인 (#1550)
class _RestoreNothingPanel extends StatelessWidget {
  const _RestoreNothingPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ElumGuidePanel(
      placement: ElumGuidePlacement.dialog,
      illustration: const ElumGuideIllustration(asset: AppAssets.featureIconHelp, size: ElumGuideIllustrationSize.dialog),
      title: l10n.planRestoreNothing,
      description: l10n.planRestoreNothingCheckTitle,
      content: [
        ElumGuideStepRow(
          number: 1,
          title: isAppStoreDevice ? l10n.planRestoreNothingStepApple : l10n.planRestoreNothingStepGoogle,
        ),
        ElumGuideStepRow(number: 2, title: l10n.planRestoreNothingStepSameLogin),
      ],
      primaryAction: ElumGuideAction(label: l10n.commonConfirm, onTap: () => Navigator.of(context).pop()),
    );
  }
}
