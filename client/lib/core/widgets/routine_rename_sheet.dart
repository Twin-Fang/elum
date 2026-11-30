import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../l10n/l10n_context.dart';
import 'elum_bottom_sheet.dart';
import 'elum_button.dart';
import 'elum_sheet_frame.dart';
import 'elum_sheet_text_field.dart';

/// 일과 이름 글자 수 상한. 서버 `PATCH /api/routines/{id}/title` 검증과 같은 값 (#804)
const routineTitleMaxLength = 30;

/// 이름 바꾸기 시트 (시안 1759:9649 이름 시트 결): 지금 이름이 채워진 입력칸 + 저장. 저장하면 새 이름(앞뒤 공백 제거)을 돌려준다
///
/// 비었거나 그대로면 저장을 막는다 — 서버에 보내 봐야 거절되거나 바뀌는 것이 없다.
/// 묶음 이름도 같은 시트를 쓴다 (#807): [maxLength] · [hintText] 만 다르다.
/// [onSave] 를 주면 시트 안에서 저장: 저장 중 버튼 스피너 > 성공이면 닫기, 실패면 입력 그대로 둔 채 시트 유지
/// 가로 태블릿은 옆 패널로 (상세 옆 패널 위에서 열어도 같은 자리)
Future<String?> showRoutineRenameSheet(
  BuildContext context, {
  required String currentTitle,
  int maxLength = routineTitleMaxLength,
  String? hintText,
  Future<bool> Function(String newTitle)? onSave,
}) {
  return showElumSheet<String>(
    context: context,
    isSidePanelOnWideTablet: true,
    builder: (_) => _RoutineRenameSheet(
      currentTitle: currentTitle,
      maxLength: maxLength,
      hintText: hintText,
      onSave: onSave,
    ),
  );
}

class _RoutineRenameSheet extends StatefulWidget {
  const _RoutineRenameSheet({
    required this.currentTitle,
    required this.maxLength,
    required this.hintText,
    required this.onSave,
  });

  final String currentTitle;

  /// 시트 안 저장 (true 면 성공). null 이면 새 이름만 들고 닫음
  final Future<bool> Function(String newTitle)? onSave;
  final int maxLength;

  /// 비우면 일과 이름 안내 글
  final String? hintText;

  @override
  State<_RoutineRenameSheet> createState() => _RoutineRenameSheetState();
}

class _RoutineRenameSheetState extends State<_RoutineRenameSheet> {
  late final _controller = TextEditingController(text: widget.currentTitle);

  @override
  void initState() {
    super.initState();
    // 지금 이름을 통째로 골라 두어 바로 새로 쓸 수 있게
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.currentTitle.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _newTitle => _controller.text.trim();

  bool get _canSave =>
      _newTitle.isNotEmpty && _newTitle != widget.currentTitle.trim();

  var _isSaving = false;

  /// 저장: (onSave 있으면) 저장 중 표시 > 성공 시 닫기 / 실패 시 입력 유지
  Future<void> _save() async {
    if (!_canSave || _isSaving) return;
    final newTitle = _newTitle;
    final onSave = widget.onSave;
    if (onSave == null) {
      Navigator.of(context).pop(newTitle);
      return;
    }
    setState(() => _isSaving = true);
    final isSaved = await onSave(newTitle);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (isSaved) Navigator.of(context).pop(newTitle);
  }

  /// 입력칸 > 저장 버튼 (시트 간격 표준)
  static const _fieldToButton = ElumSheetFrame.bodyToButton;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ElumSheetFrame(
      title: l10n.routineLibraryMenuRename,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElumSheetTextField(
            controller: _controller,
            hintText: widget.hintText ?? l10n.routineLibraryRenameHint,
            maxLength: widget.maxLength,
            isAutofocused: true,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
          ),
          SizedBox(height: _fieldToButton.h),
          ElumButton(
            label: l10n.routineLibraryRenameSave,
            loading: _isSaving,
            onPressed: _canSave ? _save : null,
          ),
        ],
      ),
    );
  }
}
