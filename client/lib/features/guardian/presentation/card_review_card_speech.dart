part of 'card_review_screen.dart';

/// 카드확인 읽어주기: 읽기·멈추기, 실패 안내, 화면을 벗어날 때 소리 끊기
mixin CardReviewCardSpeech<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// 지금 읽고 있는 카드 id. null이면 아무것도 안 읽고 있다.
  String? speakingId;

  /// dispose에서 `ref`를 읽으면 "unmounted" 오류가 난다.
  /// 미리 잡아두고 정리할 때 쓴다.
  SpeechService? _speech;

  /// 첫 프레임 뒤: 소리 서비스 잡기
  void holdSpeechService() => _speech = ref.read(speechServiceProvider);

  void stopSpeech() => _speech?.stop();

  /// 미리 만든 단계 음성 위치 (#675). 일과 id 가 없으면(저장 전) 기기 음성만
  // 보호자 목소리는 Pro 일 때만 (이룸이가 듣는 것과 맞춤)
  StoredSpeechSource? _storedSpeechOf(ActionCard card) => storedSpeechOf(
    ref.read(routineFlowProvider).routine?.id,
    card,
    shouldIncludeGuardianVoice: ref
        .read(planAccessProvider)
        .canUseGuardianVoice,
  );

  /// 카드를 읽어준다. 읽는 중에 다시 누르면 멈춘다.
  ///
  /// 아동이 여러 번 누를 때 소리가 겹치면 알아들을 수 없다.
  Future<void> speakCard(ActionCard card) async {
    final speech = ref.read(speechServiceProvider);

    if (speakingId == card.id) {
      await speech.stop();
      if (mounted) setState(() => speakingId = null);
      return;
    }

    setState(() => speakingId = card.id);

    // 제목만 읽으면 무엇을 해야 하는지가 빠지고, 설명만 읽으면 화면의
    // 큰 제목과 어긋난다. 둘을 이어 붙인다.
    final language = ref.read(routineFlowProvider).routine?.language ?? 'ko';
    final ok = await speech.speak(
      '${card.displayTitle}. ${card.description}',
      language: language,
      stored: _storedSpeechOf(card),
    );

    if (!mounted) return;
    setState(() => speakingId = null);

    // 음성이 없는 언어는 안내창 없이 글만 보여준다
    if (!ok && shouldShowSpeechFailure(language)) _showFailure();
  }

  /// 소리를 낼 수 없을 때. 식별자는 보호자가 제보할 때 필요하다.
  void _showFailure() {
    showFailure(
      context,
      null,
      title: context.l10n.cardReviewSoundFailedTitle,
      fallback: context.l10n.cardReviewSoundFailedFallback,
      fallbackCode: 'E-TTS',
    );
  }
}
