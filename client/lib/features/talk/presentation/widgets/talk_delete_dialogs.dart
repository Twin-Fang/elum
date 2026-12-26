import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/elum_danger_confirm_dialog.dart';

/// "이 글을 내릴까요?" 확인: 내리기를 누르면 true
Future<bool> confirmTalkTakeDown(BuildContext context) => _confirmDelete(
  context,
  title: context.l10n.talkTakeDownTitle,
  // 내리기는 실제 삭제 > 되돌릴 수 없다는 줄을 덧붙임 (#1838)
  message: '${context.l10n.talkTakeDownMessage}\n${context.l10n.talkTakeDownIrreversibleMessage}',
  actionLabel: context.l10n.talkMenuTakeDown,
);

/// 가려진 내 글 삭제 확인: 삭제하기를 누르면 true
/// 이미 남에게 안 보여 `내리기` 대신 삭제라고 말한다
Future<bool> confirmTalkHiddenPostDelete(BuildContext context) =>
    _confirmDelete(
      context,
      title: context.l10n.talkHiddenPostDeleteTitle,
      message: context.l10n.talkDeleteIrreversibleMessage,
      actionLabel: context.l10n.talkHiddenPostDeleteAction,
    );

/// "댓글을 지울까요?" 확인: 지우기를 누르면 true. 가려진 댓글은 되돌릴 수 없다는 안내를 더한다
Future<bool> confirmTalkCommentDelete(
  BuildContext context, {
  required bool isHidden,
}) => _confirmDelete(
  context,
  title: context.l10n.talkCommentDeleteTitle,
  message: isHidden ? context.l10n.talkDeleteIrreversibleMessage : null,
  actionLabel: context.l10n.talkCommentDeleteAction,
);

Future<bool> _confirmDelete(
  BuildContext context, {
  required String title,
  required String actionLabel,
  String? message,
}) => confirmDangerousAction(
  context,
  icon: ElumDangerIcon.trash,
  title: title,
  message: message,
  actionLabel: actionLabel,
);
