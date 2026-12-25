import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_bottom_sheet.dart';
import '../../../../core/widgets/elum_button.dart';
import '../../../../core/widgets/elum_sheet_frame.dart';
import '../../domain/talk_post.dart';
import 'talk_report_sheet.dart';

/// 가려진 내 글 시트: 가린 안내 > 신고 사유(있을 때만) > 내리기. 내리기를 누르면 true
/// 신고한 사람은 서버가 주지 않아 화면에도 없다
Future<bool> showTalkHiddenPostSheet(
  BuildContext context,
  TalkPostSummary post,
) async {
  final shouldTakeDown = await showElumSheet<bool>(
    context: context,
    builder: (_) => _TalkHiddenPostSheet(post: post),
  );
  return shouldTakeDown ?? false;
}

class _TalkHiddenPostSheet extends StatelessWidget {
  const _TalkHiddenPostSheet({required this.post});

  final TalkPostSummary post;

  /// 사유 제목 > 사유 줄, 사유 줄 사이
  static const _labelToReason = 8.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final typo = context.typo;

    return ElumSheetFrame(
      title: l10n.talkHiddenPostLabel,
      description: l10n.talkCommentHiddenNotice,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (post.hiddenReasons.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ElumSheetFrame.textInset.w,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.talkHiddenPostReasonTitle,
                    style: typo.talkMeta.copyWith(color: colors.talkMetaText),
                  ),
                  for (final reason in post.hiddenReasons) ...[
                    SizedBox(height: _labelToReason.h),
                    Text(
                      talkReportReasonLabel(l10n, reason),
                      style: typo.talkCommentBody.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: ElumSheetFrame.bodyToButton.h),
          ],
          ElumButton(
            label: l10n.talkMenuTakeDown,
            labelStyle: typo.sheetActionLabel,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
  }
}
