import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/layout/app_text_scale.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_button.dart';
import '../../../../core/widgets/elum_button_row.dart';
import 'routine_sheet_action.dart';

/// 아래 버튼: 일과관리 원본 `카드 고치기` · `오늘 보내기`, 지난 일과 `다시하기`, 오늘 일과 `편집하기` (끝낸 일과는 꺼짐)
class RoutineDetailBottomAction extends StatelessWidget {
  const RoutineDetailBottomAction({
    super.key,
    required this.isLibrary,
    required this.isPast,
    required this.isFinishedToday,
    required this.isEditable,
    required this.isInGroup,
    required this.onAction,
  });

  final bool isLibrary;
  final bool isPast;
  final bool isFinishedToday;
  final bool isEditable;
  final bool isInGroup;
  final ValueChanged<RoutineSheetAction> onAction;

  @override
  Widget build(BuildContext context) {
    if (isLibrary) {
      return _LibraryActions(
        isEditable: isEditable,
        isInGroup: isInGroup,
        onAction: onAction,
      );
    }
    final l10n = context.l10n;
    return ElumButton(
      label: isPast
          ? l10n.routineDetailRerun
          : isFinishedToday
          ? l10n.routineDetailFinishedToday
          : l10n.routineDetailEdit,
      labelStyle: context.typo.sheetActionLabel,
      // 다 끝낸 오늘 일과는 눌리지 않는다. 지난 일과의 `다시하기`는 그대로 둔다.
      onPressed: isFinishedToday
          ? null
          : () => onAction(isPast ? RoutineSheetAction.rerun : RoutineSheetAction.edit),
    );
  }
}

/// 일과관리 원본의 아래 버튼 두 개: `카드 고치기`(보조, 웜그레이 + 남색 글) · 사이 8 · `오늘 보내기`(주)
/// 큰 글자면 위 `오늘 보내기`, 아래 `카드 고치기` 전체 폭
///
/// 남이 만든 원본은 고치지 못하므로 보내기 하나만 둔다 — 보내기는 누구나 할 수 있다.
class _LibraryActions extends StatelessWidget {
  const _LibraryActions({required this.isEditable, required this.isInGroup, required this.onAction});

  final bool isEditable;
  final bool isInGroup;
  final ValueChanged<RoutineSheetAction> onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = context.typo.sheetActionLabel;
    final sendLabel = isInGroup
        ? context.l10n.routineLibrarySendOnlyThis
        : context.l10n.routineLibrarySendToday;
    final editLabel = context.l10n.routineLibraryEditCards;
    final sendButton = ElumButton(
      label: sendLabel,
      labelStyle: labelStyle,
      onPressed: () => onAction(RoutineSheetAction.send),
    );
    if (!isEditable) return sendButton;
    final editButton = ElumButton(
      label: editLabel,
      labelStyle: labelStyle,
      backgroundColor: colors.buttonNeutral,
      labelColor: colors.buttonNeutralText,
      onPressed: () => onAction(RoutineSheetAction.edit),
    );
    // 큰 글자: 위 보내기 · 아래 카드 고치기 전체 폭 (옆에 두면 `카드 고치`/`기`로 꺾임)
    if (AppTextScale.isLargeTextOf(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [sendButton, SizedBox(height: context.space.xs.h), editButton],
      );
    }
    // 한쪽 글이 제 칸에 안 들어가면 위아래로
    final padding = context.space.md.w;
    return ElumButtonRow(
      gap: context.space.xs.w,
      slots: [
        ElumButtonSlot(label: editLabel, style: labelStyle, padding: padding, flex: 2, child: editButton),
        ElumButtonSlot(label: sendLabel, style: labelStyle, padding: padding, flex: 3, isPrimary: true, child: sendButton),
      ],
    );
  }
}
