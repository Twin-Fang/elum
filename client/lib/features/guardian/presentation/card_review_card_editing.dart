part of 'card_review_screen.dart';

/// 카드확인 카드 고치기: 지우기(묻고 나서), 제목·설명·사진 수정, 새 카드 추가
mixin CardReviewCardEditing<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, CardReviewAddedImage<T> {
  /// 새 카드 자리로 넘김 (화면이 페이지 위치를 가짐)
  void showNewCard(int index);

  /// 카드 지우기 — **묻고 나서** 뺀다.
  ///
  /// `✕` 가 곧바로 지우면 잘못 눌러도 되돌릴 길이 없다. 카드 그림은 AI 가 만든
  /// 것이라 다시 받으려면 크레딧이 든다. 일과 삭제 팝업과 같은 모양을 쓴다.
  /// 바깥을 눌러 닫으면 false 라 취소로 다룬다.
  Future<void> confirmRemoveCard(ActionCard card) async {
    final confirmed = await confirmDangerousAction(
      context,
      icon: ElumDangerIcon.trash,
      title: context.l10n.cardReviewDeleteConfirmTitle,
      actionLabel: context.l10n.cardReviewDeleteAction,
    );
    // 팝업이 떠 있는 사이 화면이 닫혔으면 건드리지 않는다
    if (!confirmed || !mounted) return;
    ref.read(routineFlowProvider.notifier).removeStep(card.id);
  }

  /// 지금 보고 있는 카드의 제목·설명을 바텀시트로 수정한다.
  /// [shouldStartPhotoPick]: 열자마자 사진 고르기 (카드 추가하기에서 `사진 넣기` 를 고른 뒤)
  Future<void> editCard(ActionCard card, {bool shouldStartPhotoPick = false}) async {
    final serverCard = CardPhotoTarget.of(
      routineId: ref.read(routineFlowProvider).routine?.id ?? '',
      stepId: card.id,
    );
    final edited = await CardEditSheet.show(
      context,
      // displayTitle이 아니라 실제 title을 넘긴다. title이 없는 카드는
      // displayTitle이 description을 대신 돌려주는데, 그 값이 제목칸에 채워지면
      // 사용자가 제목을 안 고쳤을 때 title=description으로 저장돼 제목·설명이
      // 똑같아진다. title이 비면 제목칸도 비워 사용자가 직접 채우게 한다.
      title: card.title,
      description: card.description,
      // 서버 id 가 있는 카드만 사진으로 바꿀 수 있다. 아니면 칩이 없다.
      photo: serverCard,
      shouldStartPhotoPick: shouldStartPhotoPick && serverCard != null,
      // 녹음 칸: 서버 카드이고 입구 대상이거나 녹음이 남아 있을 때만
      voice:
          CardVoiceBlock.isShownFor(
            canShowGuardianVoiceEntry: ref
                .read(planAccessProvider)
                .shouldShowEntryFor(PlanBenefit.guardianVoice),
            guardianVoicePath: card.guardianVoicePath,
          )
          ? serverCard
          : null,
    );
    // 저장 없이 닫았다 — 아무것도 바꾸지 않는다
    if (edited == null || !mounted) return;

    final failure = await ref
        .read(routineFlowProvider.notifier)
        .updateStep(
          stepId: card.id,
          title: edited.title,
          description: edited.description,
        );

    // 서버 반영 실패 — 로컬에는 반영됐지만 저장하기(승인) 전에 앱을 끄면
    // 사라진다. 에러 코드가 있어야 제보를 추적할 수 있다.
    if (failure != null && mounted) {
      showFailure(
        context,
        failure,
        title: context.l10n.cardReviewEditFailedTitle,
        fallback: context.l10n.cardReviewEditFailedFallback,
        fallbackCode: 'E-STEP',
      );
    }
  }

  /// 새 카드를 직접 추가한다 (시안 1197:6044).
  ///
  /// 서버에 **시트 안에서** 넣는다 — 실패하면 시트가 열린 채 쓴 글이 남는다.
  /// 그림: AI로 그리기 > 서버가 그림 (#868) · 사진 넣기 > 새 카드 고치기 시트 + 사진 고르기 · 나중에 > 그림 없이 (#1549)
  /// 성공하면 새 카드로 넘어간다.
  Future<void> addCard() async {
    final notifier = ref.read(routineFlowProvider.notifier);
    final before = ref.read(routineFlowProvider).routine?.steps.length ?? 0;

    // 사진 넣기를 골랐으면 추가 뒤 새 카드 고치기 시트를 열어 사진 고르기를 띄움
    String? photoPickStepId;
    final added = await CardEditSheet.showAdd(
      context,
      imageCredits: ref.read(creditCostPreviewProvider)?.imageCredits,
      canDrawAiPicture: (ref.read(memberProvider).value?.imageStyle ?? ImageStyle.character).drawsCardImages,
      onSubmit: (title, description, picture) async {
        final outcome = await notifier.addStep(
          title: title,
          description: description,
          shouldGenerateImage: picture.shouldGenerateImage,
        );
        final failure = outcome.failure;
        if (failure == null) {
          if (picture.shouldGenerateImage) followAddedCardImage(outcome.addedStepId, outcome.imageState);
          if (picture == CardAddPictureChoice.photo) photoPickStepId = outcome.addedStepId;
          return true;
        }
        if (mounted) {
          showFailure(
            context,
            failure,
            title: context.l10n.cardReviewAddFailedTitle,
            fallback: context.l10n.cardReviewAddFailedFallback,
            fallbackCode: 'E-STEP-ADD',
          );
        }
        return false;
      },
    );
    if (added == null || !mounted) return;

    // 새 카드는 맨 뒤다.
    showNewCard(before); // 추가 전 개수 = 새 카드의 인덱스
    _openPhotoPickForAddedCard(photoPickStepId);
  }

  /// 새 카드 고치기 시트 + 사진 고르기 (카드 추가하기에서 `사진 넣기`)
  void _openPhotoPickForAddedCard(String? stepId) {
    if (stepId == null) return;
    for (final card in ref.read(routineFlowProvider).routine?.steps ?? const <ActionCard>[]) {
      if (card.id == stepId) {
        unawaited(editCard(card, shouldStartPhotoPick: true));
        return;
      }
    }
  }
}
