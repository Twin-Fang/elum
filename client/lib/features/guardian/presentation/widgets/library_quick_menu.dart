import 'package:flutter/material.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/elum_quick_menu_sheet.dart';
import '../../../../shared/models/routine.dart';
import 'anchored_quick_menu.dart';

/// 일과관리 낱개 원본을 길게 눌렀을 때 고르는 동작
enum LibraryMenuAction {
  send,
  rename,
  addToGroup,
  copy,
  shareToTalk,
  sendLink,
  turnOffLink,
  remove,
}

/// 일과관리 묶음(폴더)을 길게 눌렀을 때 고르는 동작 (#807)
enum GroupMenuAction { send, rename, reorder, copy, ungroup }

/// 낱개 원본 메뉴. 남이 만든 일과는 보내기·묶음에 넣기·복사하기만 (#805)
///
/// 이름 바꾸기·지우기는 만든 사람만 할 수 있어 서버도 막지만, 누를 수 없는 줄은 처음부터 보이지 않는다.
/// [sharedPostIdBySourceRoutineId] 는 이야기에 올린 글(원본 일과 id > 글 id), 올린 일과면 `내 글 보기` 줄이 된다.
/// [linkPostIdBySourceRoutineId] 는 켜진 링크(원본 일과 id > 링크 글 id), 있으면 `링크 끄기` 줄이 붙는다.
Future<LibraryMenuAction?> showLibraryQuickMenu(
  BuildContext context,
  Routine routine, {
  required Rect anchor,
  required Widget highlight,
  Map<String, String> sharedPostIdBySourceRoutineId = const {},
  Map<String, String> linkPostIdBySourceRoutineId = const {},
}) => showAnchoredQuickMenu(
  context,
  anchor: anchor,
  highlight: highlight,
  rows: libraryMenuRows(
    context,
    routine,
    sharedPostIdBySourceRoutineId: sharedPostIdBySourceRoutineId,
    linkPostIdBySourceRoutineId: linkPostIdBySourceRoutineId,
  ),
);

/// 같은 메뉴를 아래 시트로: 상세 시트의 ⋯ 처럼 눌린 칸이 없을 때 (#834)
Future<LibraryMenuAction?> showLibraryQuickMenuSheet(
  BuildContext context,
  Routine routine, {
  Map<String, String> sharedPostIdBySourceRoutineId = const {},
  Map<String, String> linkPostIdBySourceRoutineId = const {},
}) => showQuickMenuSheet(
  context,
  title: routine.displayTitle,
  rows: libraryMenuRows(
    context,
    routine,
    sharedPostIdBySourceRoutineId: sharedPostIdBySourceRoutineId,
    linkPostIdBySourceRoutineId: linkPostIdBySourceRoutineId,
  ),
);

/// 낱개 원본 메뉴 줄 (격자가 길게 누르는 동안 그리는 미리보기도 이 줄을 쓴다)
List<QuickMenuRow<LibraryMenuAction>> libraryMenuRows(
  BuildContext context,
  Routine routine, {
  Map<String, String> sharedPostIdBySourceRoutineId = const {},
  Map<String, String> linkPostIdBySourceRoutineId = const {},
}) {
  final l10n = context.l10n;
  final isMine = routine.isEditableByMe;
  // 예시 일과 · 이야기·링크에서 가져온 일과는 올릴 수 없다
  final canShareToTalk = !routine.isExample && routine.talkPostId == null;
  final hasSharedPost = sharedPostIdBySourceRoutineId.containsKey(routine.id);
  // 링크는 내가 만든 일과만 보낸다 (공유 불가 조건은 이야기와 같다, 서버도 막음)
  final canSendLink = isMine && canShareToTalk;
  final hasActiveLink = linkPostIdBySourceRoutineId.containsKey(routine.id);
  return [
    QuickMenuRow(
      value: LibraryMenuAction.send,
      icon: AppAssets.iconPaperPlane,
      label: l10n.routineLibrarySendToday,
    ),
    if (isMine)
      QuickMenuRow(
        value: LibraryMenuAction.rename,
        icon: AppAssets.iconPencil,
        label: l10n.routineLibraryMenuRename,
      ),
    QuickMenuRow(
      value: LibraryMenuAction.addToGroup,
      icon: AppAssets.iconFolderAdd,
      label: l10n.routineGroupMenuAddToGroup,
    ),
    QuickMenuRow(
      value: LibraryMenuAction.copy,
      icon: AppAssets.iconCopy,
      label: l10n.routineLibraryMenuCopy,
    ),
    // 올리기는 내가 만든 일과만. 이미 올린 내 글은 계속 열 수 있다
    if (canShareToTalk && (isMine || hasSharedPost))
      QuickMenuRow(
        value: LibraryMenuAction.shareToTalk,
        icon: AppAssets.iconBook,
        label: hasSharedPost ? l10n.talkMenuViewMyPost : l10n.talkMenuShare,
      ),
    if (canSendLink)
      QuickMenuRow(
        value: LibraryMenuAction.sendLink,
        icon: AppAssets.iconShare,
        label: l10n.talkLinkSend,
      ),
    // 켜진 링크는 보내기 줄과 따로 본다 (보낼 수 없는 상태가 되어도 끌 수 있게)
    if (isMine && hasActiveLink)
      QuickMenuRow(
        value: LibraryMenuAction.turnOffLink,
        icon: AppAssets.iconEyeCrossed,
        label: l10n.talkLinkTurnOff,
        isDanger: true,
      ),
    if (isMine)
      QuickMenuRow(
        value: LibraryMenuAction.remove,
        icon: AppAssets.iconTrash,
        label: l10n.routineLibraryMenuRemove,
        isDanger: true,
      ),
  ];
}

/// 묶음 메뉴: 보내기 · 이름 바꾸기 · 순서 바꾸기 · 복사하기 · 묶음 풀기 (풀어도 일과는 남는다)
Future<GroupMenuAction?> showGroupQuickMenu(
  BuildContext context, {
  required Rect anchor,
  required Widget highlight,
}) => showAnchoredQuickMenu(
  context,
  anchor: anchor,
  highlight: highlight,
  rows: groupMenuRows(context),
);

/// 묶음 메뉴 줄 (격자 미리보기도 이 줄을 쓴다)
List<QuickMenuRow<GroupMenuAction>> groupMenuRows(BuildContext context) {
  final l10n = context.l10n;
  return [
    QuickMenuRow(
      value: GroupMenuAction.send,
      icon: AppAssets.iconPaperPlane,
      label: l10n.routineLibrarySendToday,
    ),
    QuickMenuRow(
      value: GroupMenuAction.rename,
      icon: AppAssets.iconPencil,
      label: l10n.routineLibraryMenuRename,
    ),
    QuickMenuRow(
      value: GroupMenuAction.reorder,
      icon: AppAssets.iconInterlining,
      label: l10n.routineGroupMenuReorder,
    ),
    QuickMenuRow(
      value: GroupMenuAction.copy,
      icon: AppAssets.iconCopy,
      label: l10n.routineLibraryMenuCopy,
    ),
    QuickMenuRow(
      value: GroupMenuAction.ungroup,
      icon: AppAssets.iconFolderMinus,
      label: l10n.routineGroupMenuUngroup,
    ),
  ];
}

/// 빠른 메뉴 시트: 공통 [showElumQuickMenuSheet] 에 일과관리 줄 자료를 넘김. 고른 줄의 값을 돌려준다
Future<T?> showQuickMenuSheet<T>(
  BuildContext context, {
  required String title,
  required List<QuickMenuRow<T>> rows,
}) => showElumQuickMenuSheet<T>(context, title: title, items: toQuickMenuItems(rows));

/// 흰 묶음 판 안 메뉴 줄들 (공통 [ElumQuickMenuGroup]). 누르면 그 줄의 값으로 시트를 닫는다
class QuickMenuGroup<T> extends StatelessWidget {
  const QuickMenuGroup({super.key, required this.rows});

  final List<QuickMenuRow<T>> rows;

  @override
  Widget build(BuildContext context) => ElumQuickMenuGroup<T>(items: toQuickMenuItems(rows));
}

/// 일과관리 줄 자료 > 공통 빠른 메뉴 줄 자료 (칸 옆 메뉴와 시트가 같은 줄을 씀)
List<ElumQuickMenuItem<T>> toQuickMenuItems<T>(List<QuickMenuRow<T>> rows) => [
  for (final row in rows)
    ElumQuickMenuItem<T>(
      returnValue: row.value,
      icon: row.icon,
      label: row.label,
      isDanger: row.isDanger,
      shouldShowProBadge: row.shouldShowProBadge,
    ),
];
