import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_error_code_text.dart';
import '../../../../core/widgets/elum_secondary_button.dart';
import '../../../../shared/models/routine.dart';
import '../../application/card_export_pictures.dart';
import '../../data/card_export_files.dart';

/// 옵션 칸 맨 위 안내 2개 (지면 밖에만, 지면 = 저장되는 그림 그대로): 그림 일부 실패(다시 받기 · 코드) · 그림 없는 카드
List<Widget> cardExportNotices(
  BuildContext context,
  WidgetRef ref, {
  required Routine routine,
  required CardExportPictures pictures,
}) {
  final l10n = context.l10n;
  final caption = context.typo.caption.copyWith(color: context.colors.textSecondary);
  return [
    if (pictures.failedCount > 0)
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.cardExportSomePicturesFailed(pictures.failedCount), style: caption),
          ElumSecondaryButton(
            label: l10n.commonRetry,
            onTap: () => retryCardExportPictures(ref, routine, pictures),
            isCompact: true,
          ),
          const ElumErrorCodeText(CardExportErrorCode.image, textAlign: TextAlign.left),
        ],
      ),
    if (pictures.hasMissingPicture) Text(l10n.cardExportMissingPicture, style: caption),
  ];
}
