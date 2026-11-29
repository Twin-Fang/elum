import 'package:flutter/material.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/elum_quick_menu_sheet.dart';

/// 글 ⋯ 메뉴에서 고른 동작
enum TalkPostMenuAction { report, block, edit, takeDown }

/// 댓글 메뉴에서 고른 동작
enum TalkCommentMenuAction { report, block, delete }

/// 글 ⋯ 메뉴: 남의 글은 신고하기 · 이 보호자 글 숨기기, 내 글은 고치기 · 내리기
Future<TalkPostMenuAction?> showTalkPostMenu(
  BuildContext context, {
  required bool isMine,
}) {
  final l10n = context.l10n;
  return showElumQuickMenuSheet<TalkPostMenuAction>(
    context,
    items: isMine
        ? [
            ElumQuickMenuItem(
              returnValue: TalkPostMenuAction.edit,
              icon: AppAssets.iconPencil,
              label: l10n.talkMenuEdit,
            ),
            ElumQuickMenuItem(
              returnValue: TalkPostMenuAction.takeDown,
              icon: AppAssets.iconTrash,
              label: l10n.talkMenuTakeDown,
              isDanger: true,
            ),
          ]
        : [
            ElumQuickMenuItem(
              returnValue: TalkPostMenuAction.report,
              icon: AppAssets.iconFlag,
              label: l10n.talkMenuReport,
            ),
            ElumQuickMenuItem(
              returnValue: TalkPostMenuAction.block,
              icon: AppAssets.iconEyeCrossed,
              label: l10n.talkMenuBlock,
            ),
          ],
  );
}

/// 댓글 메뉴(⋯ 버튼·길게 누르기): 남의 댓글은 신고하기 · 이 보호자 글 숨기기, 내 댓글은 지우기
Future<TalkCommentMenuAction?> showTalkCommentMenu(
  BuildContext context, {
  required bool isMine,
}) {
  final l10n = context.l10n;
  return showElumQuickMenuSheet<TalkCommentMenuAction>(
    context,
    items: isMine
        ? [
            ElumQuickMenuItem(
              returnValue: TalkCommentMenuAction.delete,
              icon: AppAssets.iconTrash,
              label: l10n.talkCommentDeleteAction,
              isDanger: true,
            ),
          ]
        : [
            ElumQuickMenuItem(
              returnValue: TalkCommentMenuAction.report,
              icon: AppAssets.iconFlag,
              label: l10n.talkMenuReport,
            ),
            ElumQuickMenuItem(
              returnValue: TalkCommentMenuAction.block,
              icon: AppAssets.iconEyeCrossed,
              label: l10n.talkMenuBlock,
            ),
          ],
  );
}
