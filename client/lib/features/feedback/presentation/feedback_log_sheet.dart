import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/elum_bottom_sheet.dart';
import '../../../core/widgets/elum_sheet_frame.dart';
import '../application/feedback_sender.dart';

/// 의견과 함께 나가는 앱 상태 기록·기기 정보를 그대로 보여 주는 시트 (#1706)
Future<void> showFeedbackLogSheet(BuildContext context, WidgetRef ref) async {
  FocusScope.of(context).unfocus();
  final lines = (await ref.read(feedbackSenderProvider).readLog()).split('\n');
  if (!context.mounted) return;
  await showElumSheet<void>(
    context: context,
    builder: (sheetContext) => ElumSheetFrame(
      title: sheetContext.l10n.feedbackLogTitle,
      // 기록이 길어 보이는 줄만 그림
      child: SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * _heightRatio,
        child: ListView.builder(
          itemCount: lines.length,
          itemBuilder: (_, index) => Text(
            lines[index],
            style: sheetContext.typo.bodySmall.copyWith(color: sheetContext.colors.textSecondary),
          ),
        ),
      ),
    ),
  );
}

const _heightRatio = 0.5;
