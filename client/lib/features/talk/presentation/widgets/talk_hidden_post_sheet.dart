import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/elum_bottom_sheet.dart';
import '../../../../core/widgets/elum_button.dart';
import '../../../../core/widgets/elum_sheet_frame.dart';
import '../../../../core/theme/theme_context_ext.dart';

/// 가려진 내 글 시트: 가린 안내 > 삭제하기. 삭제하기를 누르면 true
/// 안내는 늘 같은 한 문장 (신고 사유는 운영 판단이 아니고 신고자를 짐작하게 해 보이지 않음)
Future<bool> showTalkHiddenPostSheet(BuildContext context) async {
  final shouldDelete = await showElumSheet<bool>(
    context: context,
    builder: (sheetContext) => ElumSheetFrame(
      title: sheetContext.l10n.talkHiddenPostLabel,
      description: sheetContext.l10n.talkCommentHiddenNotice,
      child: ElumButton(
        label: sheetContext.l10n.talkHiddenPostDeleteAction,
        labelStyle: sheetContext.typo.sheetActionLabel,
        onPressed: () => Navigator.of(sheetContext).pop(true),
      ),
    ),
  );
  return shouldDelete ?? false;
}
