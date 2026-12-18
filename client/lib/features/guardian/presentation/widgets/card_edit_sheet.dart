import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/state/busy_state_mixin.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_shake.dart';
import '../../../../core/widgets/credit_cost_label.dart';
import '../../../../core/widgets/elum_bottom_sheet.dart';
import '../../../../core/widgets/elum_button.dart';
import '../../../../core/widgets/elum_dialog.dart';
import '../../../../core/widgets/elum_sheet_frame.dart';
import '../../data/card_photo.dart';
import '../../domain/card_add_picture_choice.dart';
import '../../domain/card_text_limits.dart';
import 'card_add_picture_picker.dart';
import 'card_cost_panel.dart';
import 'card_photo_block.dart';
import 'card_sheet_text_field.dart';
import 'card_split_chip.dart';
import 'card_voice_block.dart';

/// 시트가 카드를 고치는지, 새로 넣는지.
enum CardSheetMode { edit, add }

/// 카드 고치기 · 추가하기 시트 ([ElumSheetFrame], 시안 `card-edit-options` #1549): 고치기 그림 > 녹음 > 나누기 > 제목 > 설명,
/// 추가하기 그림 고르기 > 제목 > 설명 > 그림 안내. 꺼진 버튼은 빈 칸으로 커서를 보냄, 서버 반영은 호출한 화면의 몫
class CardEditSheet extends StatefulWidget {
  const CardEditSheet({
    super.key,
    required this.mode,
    this.initialTitle = '',
    this.initialDescription = '',
    this.onSubmit,
    this.photo,
    this.voice,
    this.addImageCredits,
    this.canDrawAiPicture = false,
    this.shouldStartPhotoPick = false,
  });

  final CardSheetMode mode;

  /// 추가 시트: 새 카드에 AI 그림을 그릴 때 드는 크레딧 (서버 단가). null 이면 비용 줄 없음 (크레딧 꺼짐 · 모름)
  final int? addImageCredits;

  /// 추가 시트: 이룸이 그림 방식이 AI 로 그리는가 (아니면 `AI로 그리기` 칸 없음)
  final bool canDrawAiPicture;

  /// 그림을 사진으로 바꿀 카드. **서버 id 가 있는 수정 시트에서만** 준다 —
  /// null 이면 그림 칸도 `사진 바꾸기` 칩도 없다(추가 시트·서버에 없는 카드).
  final CardPhotoTarget? photo;

  /// 보호자 목소리를 녹음할 카드 (Pro 이거나 녹음이 남은 서버 카드만). null 이면 녹음 칸이 없다
  final CardPhotoTarget? voice;

  /// 고치기 시트를 열자마자 사진 고르기를 띄움 (추가하기에서 `사진 넣기` 를 고른 뒤)
  final bool shouldStartPhotoPick;

  /// 값을 받아 서버에 넣는다. true 면 시트가 닫히고, false 면 **열린 채 입력을 남긴다.**
  ///
  /// null 이면 값만 돌려주고 닫는다(수정 — 실패는 호출한 화면이 닫힌 뒤 알린다).
  /// 추가는 새 카드의 id 를 서버가 줘야 해서, 실패했는데 시트가 닫히면 보호자가 쓴
  /// 글이 사라진다.
  final Future<bool> Function(String title, String description, CardAddPictureChoice picture)? onSubmit;
  final String initialTitle;
  final String initialDescription;

  /// 칸 사이 · 그림 칸 아래 · 녹음 칸 아래 · 안내 줄 위 (시안 A, 버튼 위는 시트 표준)
  static const _fieldGap = 16.0;
  static const _photoGap = 16.0;
  static const _voiceGap = 12.0;
  static const _noteGap = 12.0;

  /// 수정 결과. 완료를 눌러야만 값이 돌아오고, 밖을 탭해 닫으면 null이다.
  static Future<({String title, String description})?> show(
    BuildContext context, {
    required String title,
    required String description,
    CardPhotoTarget? photo,
    CardPhotoTarget? voice,
    bool shouldStartPhotoPick = false,
  }) {
    return _open(
      context,
      CardEditSheet(
        mode: CardSheetMode.edit,
        initialTitle: title,
        initialDescription: description,
        photo: photo,
        voice: voice,
        shouldStartPhotoPick: shouldStartPhotoPick,
      ),
    );
  }

  /// 새 카드. 결과는 [show] 와 같다.
  static Future<({String title, String description})?> showAdd(
    BuildContext context, {
    required Future<bool> Function(String title, String description, CardAddPictureChoice picture) onSubmit,
    required bool canDrawAiPicture,
    int? imageCredits,
  }) {
    return _open(
      context,
      CardEditSheet(
        mode: CardSheetMode.add,
        onSubmit: onSubmit,
        addImageCredits: imageCredits,
        canDrawAiPicture: canDrawAiPicture,
      ),
    );
  }

  static Future<({String title, String description})?> _open(
    BuildContext context,
    CardEditSheet sheet,
  ) {
    return showElumSheet<({String title, String description})>(
      context: context,
      barrierColor: context.colors.sheetScrim,
      // 끌어 내리면 묻지 못하고 글이 사라짐 > 끌기 막고 바깥 누르기 · 뒤로가기는 시트가 물어봄
      isDraggable: false,
      builder: (_) => sheet,
    );
  }

  @override
  State<CardEditSheet> createState() => _CardEditSheetState();
}

class _CardEditSheetState extends State<CardEditSheet>
    with BusyStateMixin<CardEditSheet> {
  late final _titleController = TextEditingController(text: widget.initialTitle);
  late final _descriptionController = TextEditingController(text: widget.initialDescription);
  final _titleFocusNode = FocusNode();
  final _descriptionFocusNode = FocusNode();

  /// 꺼진 버튼을 누른 횟수 (빈 칸 흔들기)
  var _titleShakeCount = 0;
  var _descriptionShakeCount = 0;

  /// 추가하기: 그림을 어떻게 넣을지 (AI 그림 방식이면 AI, 아니면 나중에)
  late var _pictureChoice = widget.canDrawAiPicture ? CardAddPictureChoice.ai : CardAddPictureChoice.later;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _titleFocusNode.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  bool get _isAdd => widget.mode == CardSheetMode.add;

  bool get _isTitleEmpty => _titleController.text.trim().isEmpty;
  bool get _isDescriptionEmpty => _descriptionController.text.trim().isEmpty;

  /// 제목·설명 둘 다 있어야 저장할 수 있다.
  /// 빈 카드가 저장되면 이룸이 화면에 내용 없는 카드가 나간다.
  bool get _canSave => !_isTitleEmpty && !_isDescriptionEmpty;

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final submit = widget.onSubmit;

    if (submit != null) {
      // 서버에 넣는 동안 다시 눌러도 두 번 가지 않게 잠근다. 진행 중이면 null 이다.
      final ok = await runBusy(() => submit(title, description, _pictureChoice));
      if (ok == null || !mounted) return;
      // 실패하면 열어 둔다 — 쓴 글이 남아 있어야 다시 누를 수 있다
      if (!ok) return;
    }
    if (!mounted) return;
    Navigator.of(context).pop((title: title, description: description));
  }

  /// 꺼진 버튼을 누름: 첫 빈 칸으로 커서 + 그 칸 흔들기 (막다른 길이 되지 않게)
  void _pointToEmptyField() {
    setState(() {
      if (_isTitleEmpty) {
        _titleShakeCount++;
        _titleFocusNode.requestFocus();
      } else {
        _descriptionShakeCount++;
        _descriptionFocusNode.requestFocus();
      }
    });
  }

  /// 처음 글에서 바뀌었는가 (닫을 때 물어볼지)
  bool get _hasUnsavedText =>
      _titleController.text.trim() != widget.initialTitle.trim() ||
      _descriptionController.text.trim() != widget.initialDescription.trim();

  /// 고친 글이 있는데 닫으려 함: `고친 글을 저장할까요?` > 저장하기(저장 가능할 때) · 저장 안 함 · 바깥 누르면 계속 고치기
  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final shouldSave = await showElumDialog<bool>(
      context: context,
      title: l10n.cardEditLeaveTitle,
      actions: [
        ElumDialogAction(label: l10n.cardEditLeaveDiscard, value: false, tone: ElumDialogTone.neutral),
        if (_canSave) ElumDialogAction(label: l10n.cardEditLeaveSave, value: true),
      ],
    );
    if (!mounted || shouldSave == null) return;
    if (shouldSave) {
      await _save();
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUnsavedText || busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: _buildSheet(context),
    );
  }

  /// 시트 본문: 제목 > (그림 · 녹음 · 나누기) > 제목 칸 > 설명 칸 > 버튼
  Widget _buildSheet(BuildContext context) {
    final l10n = context.l10n;
    return ElumSheetFrame(
      title: _isAdd ? l10n.cardEditAddTitle : l10n.cardEditTitle,
      // 버튼은 고정 영역: 키보드가 열려도 입력칸만 스크롤되고 버튼은 키보드 위에 남음
      footer: ElumButton(
        label: _isAdd ? l10n.cardEditAddAction : l10n.cardEditDoneAction,
        onPressed: _canSave ? _save : null,
        // 꺼진 버튼도 누르면 빈 칸을 알려 줌 (버튼은 꺼짐 모양 그대로)
        onPressedWhileDisabled: _pointToEmptyField,
        loading: busy,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isAdd) ..._addPictureSection(context) else ..._editMediaSection(context),
          AppShake(
            trigger: _titleShakeCount,
            child: CardSheetTextField(
              controller: _titleController,
              focusNode: _titleFocusNode,
              label: l10n.cardEditFieldTitle,
              hintText: l10n.cardEditTitleHint,
              maxLength: CardTextLimits.titleMaxLength,
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(height: CardEditSheet._fieldGap.h),
          AppShake(
            trigger: _descriptionShakeCount,
            child: CardSheetTextField(
              controller: _descriptionController,
              focusNode: _descriptionFocusNode,
              label: l10n.cardEditFieldDescription,
              hintText: l10n.cardEditDescriptionHint,
              maxLength: CardTextLimits.descriptionMaxLength,
              // 설명은 소리로 읽히는 한 문장: 두 줄까지 보이고 줄바꿈은 막음
              maxLines: 2,
              shouldBlockLineBreaks: true,
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (_isAdd) ..._addPictureNote(context),
          // 칸 > 버튼 간격은 시트 표준 (고정 영역 위 흐림 높이만큼은 틀이 이미 비움)
          SizedBox(height: (ElumSheetFrame.bodyToButton - ElumSheetFrame.footerFadeHeight).h),
        ],
      ),
    );
  }

  /// 고치기: 그림 칸 > 녹음 칸 > 나누기 칩 (서버 카드만)
  List<Widget> _editMediaSection(BuildContext context) {
    final photo = widget.photo;
    final voice = widget.voice;
    return [
      if (photo != null)
        Padding(
          padding: EdgeInsets.only(bottom: CardEditSheet._photoGap.h),
          child: CardPhotoBlock(
            routineId: photo.routineId,
            stepId: photo.stepId,
            shouldStartPhotoPick: widget.shouldStartPhotoPick,
          ),
        ),
      if (voice != null)
        Padding(
          padding: EdgeInsets.only(bottom: CardEditSheet._voiceGap.h),
          child: CardVoiceBlock(routineId: voice.routineId, stepId: voice.stepId),
        ),
      if (photo != null) CardSplitChip(routineId: photo.routineId, stepId: photo.stepId),
    ];
  }

  /// 추가하기: 그림 라벨 > 고르기 칸
  List<Widget> _addPictureSection(BuildContext context) {
    final colors = context.colors;
    return [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: context.space.xs.w),
        child: Text(
          context.l10n.cardAddPictureLabel,
          style: context.typo.sheetFieldLabel.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      SizedBox(height: context.space.xs.h),
      CardAddPicturePicker(
        selected: _pictureChoice,
        canDrawAiPicture: widget.canDrawAiPicture,
        onSelected: (choice) => setState(() => _pictureChoice = choice),
      ),
      SizedBox(height: CardEditSheet._fieldGap.h),
    ];
  }

  /// 고른 그림 안내 한 줄: AI 면 크레딧 비용(있을 때만), 사진 · 나중에는 다음에 할 일
  List<Widget> _addPictureNote(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final style = context.typo.creditCaption.copyWith(color: colors.textPrimary);
    final credits = widget.addImageCredits;
    final Widget? note = switch (_pictureChoice) {
      CardAddPictureChoice.ai when credits != null && credits > 0 =>
        CreditCostLabel(text: l10n.cardAddImageCost(credits), style: style),
      CardAddPictureChoice.ai => null,
      CardAddPictureChoice.photo => Text(l10n.cardAddPicturePhotoNote, textAlign: TextAlign.center, style: style),
      CardAddPictureChoice.later => Text(l10n.cardAddPictureLaterNote, textAlign: TextAlign.center, style: style),
    };
    if (note == null) return const [];
    return [SizedBox(height: CardEditSheet._noteGap.h), CardCostPanel(child: note)];
  }
}
