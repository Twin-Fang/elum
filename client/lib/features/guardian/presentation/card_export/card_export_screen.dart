import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_dialog.dart';
import '../../../../core/widgets/elum_error_view.dart';
import '../../../../core/widgets/elum_scaffold.dart';
import '../../../../core/widgets/elum_spinner.dart';
import '../../../../core/widgets/elum_state_body.dart';
import '../../../../core/widgets/show_failure.dart';
import '../../../../shared/models/routine.dart';
import '../../../member/application/plan_access.dart';
import '../../../subscription/application/plan_paywall_entry.dart';
import '../../../subscription/domain/plan_benefit.dart';
import '../../application/card_export_pictures.dart';
import '../../data/card_export_files.dart';
import '../../domain/card_export_options.dart';
import 'card_export_action_bar.dart';
import 'card_export_capture.dart';
import 'card_export_delivery.dart';
import 'card_export_layout.dart';
import 'card_export_notices.dart';
import 'card_export_options_panel.dart';
import 'card_export_preview.dart';
import 'print_sheets.dart';

/// 카드 저장하기: 위 고정 미리 보기 + 아래 옵션 스크롤 + 아래 띠 `공유하기` · `다운로드 (N장)`
///
/// Free 는 카드 한 장씩 · 기본 디자인 + 이룸 로고 띠, Pro 는 모양·배치·디자인 전부 + 띠 없음. 정리: docs/features/card-export.md
class CardExportScreen extends ConsumerStatefulWidget {
  const CardExportScreen({super.key, required this.routine});

  final Routine routine;

  @override
  ConsumerState<CardExportScreen> createState() => _CardExportScreenState();
}

class _CardExportScreenState extends ConsumerState<CardExportScreen> {
  static const _files = CardExportFiles();
  static const _capture = CardExportCapture(files: _files);
  static const _delivery = CardExportDelivery(files: _files);

  /// 준비 중 동그라미 굵기 (화면 한 장 로딩과 같음)
  static const _spinnerStrokeWidth = 4.0;

  CardExportOptions _options = const CardExportOptions();

  /// Free 가 Pro 미리 보기로 보고 있는 잠긴 설정 (판매 중일 때만). 고를 수 있는 값으로 돌아오면 지움
  ({CardExportOptions options, CardExportLock lock})? _proPreview;
  bool _isBusy = false;

  /// 공유 시트 위치(아이패드 팝오버) 재는 자리
  final _shareButtonKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final access = ref.watch(planAccessProvider);
    // 권한 밖 값은 Free 값으로 (Pro 가 끝난 뒤 남은 설정이 미리 보기·저장으로 나가지 않게)
    final options = _limited(_options, access);
    final proPreview = _proPreview;
    final shownOptions = proPreview?.options ?? options;
    final hasWatermark = !access.canExportCardsWithoutWatermark;
    final picturesAsync = ref.watch(cardExportPicturesProvider(widget.routine));
    final pictures = picturesAsync.value;
    final previewSheets = pictures == null
        ? const <PrintSheet>[]
        : buildPrintSheets(
            routine: widget.routine,
            options: shownOptions,
            pictures: pictures,
            hasWatermark: hasWatermark,
            shouldDecodeFullResolution: false,
          );
    if (widget.routine.steps.isEmpty) {
      return ElumScaffold.subPage(
        onBack: () => Navigator.of(context).pop(),
        title: l10n.cardExportOpen,
        child: ElumStateBody(child: ElumErrorView(message: l10n.cardExportNoCards, compact: true)),
      );
    }
    return ElumScaffold.subPage(
      onBack: () => Navigator.of(context).pop(),
      title: l10n.cardExportOpen,
      horizontalPadding: CardExportLayout.horizontalPadding,
      bottomButton: proPreview == null
          ? CardExportActionBar.export(
              context: context,
              shareKey: _shareButtonKey,
              downloadCount: _includedSheetsOf(previewSheets, options).length,
              isPreparing: pictures == null && !picturesAsync.hasError,
              isBusy: _isBusy,
              isReady: pictures != null,
              onDownload: () => _export(pictures, options, hasWatermark: hasWatermark, isShare: false),
              onShare: () => _export(pictures, options, hasWatermark: hasWatermark, isShare: true),
            )
          : _proPreviewBar(context, proPreview.lock),
      child: CardExportLayout(
        preview: _preview(context, picturesAsync, previewSheets, shownOptions),
        options: CardExportOptionsPanel(
          options: shownOptions,
          onChanged: (next) => _onOptionsChanged(next, access),
          canUseAllLayouts: access.canUseAllCardExportLayouts,
          canUseAllThemes: access.canUseAllCardDesignThemes,
          shouldShowProLayouts: access.shouldShowEntryFor(PlanBenefit.cardExportAllLayouts),
          shouldShowProThemes: access.shouldShowEntryFor(PlanBenefit.cardExportAllThemes),
          onLockedPick: (previewOptions, lock) => _onLockedPick(access, previewOptions, lock),
          notices: pictures == null
              ? const []
              : cardExportNotices(
                  context,
                  ref,
                  routine: widget.routine,
                  pictures: pictures,
                ),
          onUpsellTap: access.shouldPromoteBenefit(PlanBenefit.cardExportAllLayouts)
              ? () => openPlanPaywall(context, ref, highlight: PlanBenefit.cardExportAllLayouts)
              : null,
        ),
      ),
    );
  }

  CardExportOptions _limited(CardExportOptions options, PlanAccess access) => options.limitedTo(
    canUseAllLayouts: access.canUseAllCardExportLayouts,
    canUseAllThemes: access.canUseAllCardDesignThemes,
  );

  /// 저장할 지면: 카드 한 장씩에서 뺀 카드 제외
  List<PrintSheet> _includedSheetsOf(List<PrintSheet> sheets, CardExportOptions options) => [
    for (final sheet in sheets)
      if (sheet.cardId == null || !options.excludedCardIds.contains(sheet.cardId)) sheet,
  ];

  // 미리 보기 칸: 준비 중 > 실패(다시 하기) > 지면
  Widget _preview(
    BuildContext context,
    AsyncValue<CardExportPictures> picturesAsync,
    List<PrintSheet> sheets,
    CardExportOptions shownOptions,
  ) {
    final l10n = context.l10n;
    if (picturesAsync.value == null && !picturesAsync.hasError) {
      return ElumStateBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ElumSpinner(strokeWidth: _spinnerStrokeWidth),
            SizedBox(height: context.space.md.h),
            Text(l10n.cardExportPreparing, style: context.typo.body.copyWith(color: context.colors.textSecondary)),
          ],
        ),
      );
    }
    if (picturesAsync.value == null) {
      return ElumStateBody(
        child: ElumErrorView(
          message: l10n.cardExportImageFailed,
          errorCode: CardExportErrorCode.image,
          onRetry: () => ref.invalidate(cardExportPicturesProvider(widget.routine)),
          compact: true,
        ),
      );
    }
    final proPreview = _proPreview;
    return CardExportPreview(
      sheets: sheets,
      changeKey: (
        shownOptions.format,
        shownOptions.theme,
        shownOptions.orientation,
        shownOptions.cardsPerPage,
        shownOptions.shouldIncludeText,
      ),
      excludedCardIds: shownOptions.excludedCardIds,
      onToggleCard: _toggleCard,
      proPreviewLine: proPreview == null
          ? null
          : proPreview.lock == CardExportLock.layout
          ? l10n.proTeaserCardLayoutBenefit
          : l10n.proTeaserCardThemeBenefit,
    );
  }

  // Pro 미리 보기 아래 띠: 되돌리기 + Pro 버튼 (체험 기간 글)
  Widget _proPreviewBar(BuildContext context, CardExportLock lock) {
    final actions = watchProUpsellActions(context, ref, highlight: _benefitOf(lock));
    return CardExportActionBar.proPreview(
      context: context,
      onRevert: () => setState(() => _proPreview = null),
      onLearnPro: actions.onStart,
      freeTrialLabel: actions.freeTrialLabel,
    );
  }

  static PlanBenefit _benefitOf(CardExportLock lock) =>
      lock == CardExportLock.layout ? PlanBenefit.cardExportAllLayouts : PlanBenefit.cardExportAllThemes;

  // 옵션 바뀜: Pro 미리 보기 중 잠긴 값이 남으면 미리 보기만 바꾸고, 다 고를 수 있는 값이면 내 설정으로
  void _onOptionsChanged(CardExportOptions next, PlanAccess access) {
    final limited = _limited(next, access);
    final isStillLocked = next.format != limited.format || next.theme != limited.theme;
    setState(() {
      if (_proPreview case final proPreview? when isStillLocked) {
        _proPreview = (options: next, lock: proPreview.lock);
      } else {
        _options = next;
        _proPreview = null;
      }
    });
  }

  // 잠긴 값 고름: 판매 중 > 미리 보기 칸에 Pro 미리 보기 · 아니면 Pro 안내
  void _onLockedPick(PlanAccess access, CardExportOptions previewOptions, CardExportLock lock) {
    final benefit = _benefitOf(lock);
    if (access.shouldPromoteBenefit(benefit)) {
      setState(() => _proPreview = (options: previewOptions, lock: lock));
      return;
    }
    openProOnlyNotice(
      context,
      ref,
      title: lock == CardExportLock.layout ? context.l10n.cardExportProLayoutLocked : context.l10n.cardExportProThemeLocked,
      benefit: benefit,
    );
  }

  void _toggleCard(String cardId) {
    final excluded = {..._options.excludedCardIds};
    excluded.contains(cardId) ? excluded.remove(cardId) : excluded.add(cardId);
    setState(() => _options = _options.copyWith(excludedCardIds: excluded));
  }

  // 다운로드 · 공유: 고른 장 확인 > 원본 해상도 굽기(PNG) > 사진 앱 또는 공유 시트 > 결과 안내
  Future<void> _export(
    CardExportPictures? pictures,
    CardExportOptions options, {
    required bool hasWatermark,
    required bool isShare,
  }) async {
    if (pictures == null) return;
    final l10n = context.l10n;
    final sheets = _includedSheetsOf(
      buildPrintSheets(
        routine: widget.routine,
        options: options,
        pictures: pictures,
        hasWatermark: hasWatermark,
        shouldDecodeFullResolution: true,
      ),
      options,
    );
    if (sheets.isEmpty) {
      await showElumDialog<void>(
        context: context,
        title: l10n.cardExportNoneSelected,
        actions: [ElumDialogAction(label: l10n.commonConfirm)],
      );
      return;
    }
    setState(() => _isBusy = true);
    try {
      final List<Uint8List> pngs;
      try {
        pngs = await _capture.capturePngs(context, sheets: sheets, pictures: pictures);
      } on Object catch (error) {
        if (mounted) await showFailure(context, error, fallback: l10n.cardExportRenderFailed, fallbackCode: CardExportErrorCode.render);
        return;
      }
      if (!mounted) return;
      final fileStem = exportFileStem(widget.routine.title);
      isShare
          ? await _delivery.share(context, pngs: pngs, fileStem: fileStem, shareButtonContext: _shareButtonKey.currentContext)
          : await _delivery.download(context, pngs: pngs, fileStem: fileStem);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
