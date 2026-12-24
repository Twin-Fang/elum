import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/layout/share_origin.dart';
import '../../../../core/widgets/elum_dialog.dart';
import '../../../../core/widgets/elum_state_icon.dart';
import '../../../../core/widgets/elum_toast.dart';
import '../../../../core/widgets/show_failure.dart';
import '../../data/card_export_files.dart';

/// 구운 PNG 내보내기 2갈래 + 결과 안내: 다운로드(사진 앱) · 공유하기(기기 공유 시트)
class CardExportDelivery {
  const CardExportDelivery({required this.files});

  final CardExportFiles files;

  /// 사진 앱 저장 결과 3개: 토스트 · 권한 거부(설정 열기, E-EXPORT-SAVE-DENIED) · 실패 팝업(E-EXPORT-SAVE)
  Future<void> download(BuildContext context, {required List<Uint8List> pngs, required String fileStem}) async {
    final outcome = await files.saveToPhotos(pngs: pngs, fileStem: fileStem);
    if (!context.mounted) return;
    final l10n = context.l10n;
    switch (outcome) {
      case CardSaveOutcome.saved:
        showElumToast(
          context,
          l10n.cardExportSaved(pngs.length),
          state: ElumStateKind.success,
        );
      case CardSaveOutcome.permissionDenied:
        final shouldOpenSettings = await showElumDialog<bool>(
          context: context,
          title: l10n.cardExportSaveDenied,
          code: CardExportErrorCode.saveDenied,
          actions: [
            ElumDialogAction(label: l10n.commonCancel, value: false, tone: ElumDialogTone.neutral),
            ElumDialogAction(label: l10n.cardExportOpenSettings, value: true),
          ],
        );
        if (shouldOpenSettings == true) await files.openAppSettings();
      case CardSaveOutcome.failed:
        await showFailureMessage(context, sentence: l10n.cardExportSaveFailed, code: CardExportErrorCode.save);
    }
  }

  /// 공유 시트 (파일 `{일과}_01.png`, 아이패드는 공유하기 버튼 자리에서 팝오버). 시트를 닫는 것은 실패가 아님
  Future<void> share(
    BuildContext context, {
    required List<Uint8List> pngs,
    required String fileStem,
    required BuildContext? shareButtonContext,
  }) async {
    try {
      await files.share(
        files: [
          for (final (index, png) in pngs.indexed)
            (fileName: '${fileStem}_${(index + 1).toString().padLeft(2, '0')}.png', bytes: png, mimeType: 'image/png'),
        ],
        sharePositionOrigin: shareButtonContext == null ? null : shareOriginOf(shareButtonContext),
      );
    } on Object catch (error) {
      if (!context.mounted) return;
      await showFailure(context, error, fallback: context.l10n.cardExportShareFailed, fallbackCode: CardExportErrorCode.share);
    }
  }
}
