import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/layout/app_text_scale.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_row_card.dart';
import '../../data/guardian_voice_api.dart';
import '../../data/guardian_voice_recorder.dart';
import 'card_voice_block.dart';
import 'card_voice_parts.dart';

/// 녹음 칸 진행 상태 5개 (녹음 있음·없음·Pro 끝남은 ready 안에서 열쇠·권한으로 가름)
enum CardVoicePhase { ready, recording, uploading, micDenied, failed }

/// 녹음 칸 그리기만 (상태 > 줄). 상태 전환은 [CardVoiceBlock] 이 맡는다
///
/// 시안 `card-edit-options` A (#1549): 녹음 전 민트 마이크 + 남색 녹음 버튼 > 녹음 중 민트 점 · 소리 막대 · 멈추기 둘레 15초 고리
/// > 녹음됨 듣기 버튼 · 고정 파형 · 길이 · `다시 녹음` `지우기`
class CardVoiceView extends StatelessWidget {
  const CardVoiceView({
    super.key,
    required this.phase,
    required this.canRecord,
    required this.voiceKey,
    this.isPlaying = false,
    this.elapsedSeconds = 0,
    this.recordedSeconds,
    this.playedFraction = 0,
    this.soundLevels,
    this.failure,
    this.canRetrySame = false,
    this.onStartRecording,
    this.onStopRecording,
    this.onTogglePlaying,
    this.onDelete,
    this.onOpenSettings,
    this.onDismissMicDenied,
    this.onFailureButton,
  });

  final CardVoicePhase phase;

  /// 지금 Pro(GUARDIAN_VOICE) 인가 — 아니면 녹음 버튼 없이 듣기·지우기만
  final bool canRecord;

  /// 카드의 녹음 열쇠. null 이면 녹음 없음
  final String? voiceKey;
  final bool isPlaying;
  final int elapsedSeconds;

  /// 녹음 길이 (초). 이번에 녹음했거나 들어 본 뒤에만 앎, 모르면 null
  final int? recordedSeconds;

  /// 0~1 듣는 동안 들은 만큼
  final double playedFraction;

  /// 녹음 중 마이크 소리 크기 (0~1). null 이면 잔잔한 막대
  final Stream<double>? soundLevels;
  final VoiceFailure? failure;

  /// 실패 버튼이 같은 녹음 다시 올리기인가 (아니면 닫기)
  final bool canRetrySame;
  final VoidCallback? onStartRecording;
  final VoidCallback? onStopRecording;
  final VoidCallback? onTogglePlaying;
  final VoidCallback? onDelete;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onDismissMicDenied;
  final VoidCallback? onFailureButton;

  static const _leadingToText = 12.0;
  static const _textToWave = 4.0;

  @override
  Widget build(BuildContext context) {
    return CardVoiceFrame(
      minHeight: CardVoiceBlock.minHeight.h,
      isLive: phase == CardVoicePhase.recording,
      child: _row(context),
    );
  }

  Widget _row(BuildContext context) {
    final l10n = context.l10n;
    switch (phase) {
      case CardVoicePhase.recording:
        return _recordingRow(context);
      case CardVoicePhase.uploading:
        return ElumRowCardRow(title: l10n.guardianVoiceSaving, leading: const CardVoiceSpinner());
      case CardVoicePhase.micDenied:
        return ElumRowCardRow(
          title: l10n.guardianVoiceMicDeniedTitle,
          subtitle: l10n.guardianVoiceMicDeniedBody,
          leading: const CardVoiceLeadingBadge(iconAsset: AppAssets.iconMicrophone),
          actions: [
            ElumRowCardChip(label: l10n.guardianVoiceOpenSettings, onTap: onOpenSettings),
            ElumRowCardChip(label: l10n.commonConfirm, onTap: onDismissMicDenied),
          ],
        );
      case CardVoicePhase.failed:
        final shown = failure ?? VoiceFailure.recordFailed;
        return ElumRowCardRow(
          title: l10n.guardianVoiceFailedTitle,
          // 제보를 받았을 때 어디서 터졌는지 찾는 식별자
          subtitle: '${shown.message} (${shown.code})',
          actions: [
            ElumRowCardChip(
              label: canRetrySame ? l10n.guardianVoiceRetry : l10n.commonConfirm,
              iconAsset: canRetrySame ? AppAssets.iconRefresh : null,
              onTap: onFailureButton,
            ),
          ],
        );
      case CardVoicePhase.ready:
        return _readyRow(context);
    }
  }

  /// 녹음 중: 민트 점 > 제목(지난 초) + 소리 막대 > 멈추기 (둘레 15초 고리)
  Widget _recordingRow(BuildContext context) {
    final l10n = context.l10n;
    final maxSeconds = GuardianVoiceRules.maxDuration.inSeconds;
    return Row(
      children: [
        const CardVoiceLeadingBadge(child: CardVoiceLiveDot()),
        SizedBox(width: _leadingToText.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title(context, l10n.guardianVoiceRecording(elapsedSeconds)),
              SizedBox(height: _textToWave.h),
              ExcludeSemantics(child: CardVoiceLiveBars(levels: soundLevels)),
            ],
          ),
        ),
        SizedBox(width: _leadingToText.w),
        CardVoiceRoundButton(
          iconAsset: AppAssets.iconStop,
          // 낭독: 멈추기 + 최대 길이
          semanticLabel: '${l10n.guardianVoiceStop}, ${l10n.guardianVoiceRecordingLimit(maxSeconds)}',
          progress: elapsedSeconds / maxSeconds,
          onTap: onStopRecording,
        ),
      ],
    );
  }

  /// 녹음 전 · 녹음 있음 · Pro 끝남 (녹음 있음/없음)
  Widget _readyRow(BuildContext context) {
    final l10n = context.l10n;
    final voiceKey = this.voiceKey;
    if (voiceKey == null && !canRecord) {
      // Pro 가 끝난 뒤 녹음을 지웠다: 이제 할 일이 없다 (시트를 다시 열면 칸이 빠짐)
      return ElumRowCardRow(title: l10n.guardianVoicePlanEnded);
    }
    if (voiceKey == null) {
      return Row(
        children: [
          const CardVoiceLeadingBadge(iconAsset: AppAssets.iconMicrophone),
          SizedBox(width: _leadingToText.w),
          Expanded(child: _texts(context, l10n.guardianVoiceRecordAction, l10n.guardianVoiceRecordHint)),
          SizedBox(width: _leadingToText.w),
          CardVoiceRoundButton(
            iconAsset: AppAssets.iconMicrophone,
            semanticLabel: l10n.guardianVoiceRecordAction,
            onTap: onStartRecording,
          ),
        ],
      );
    }
    return _recordedRow(context, voiceKey);
  }

  /// 녹음됨: 듣기 버튼 > 고정 파형 + 길이 > `다시 녹음` `지우기` (Pro 끝남: 다시 녹음 없음, 글자 크면 버튼 줄을 아래로)
  Widget _recordedRow(BuildContext context, String voiceKey) {
    final l10n = context.l10n;
    final recordedSeconds = this.recordedSeconds;
    final caption = !canRecord
        ? l10n.guardianVoicePlanEnded
        : recordedSeconds == null
            ? l10n.guardianVoiceMine
            : l10n.guardianVoiceMineSeconds(recordedSeconds);
    final actions = [
      if (canRecord) CardVoiceTextButton(label: l10n.guardianVoiceRerecord, onTap: onStartRecording),
      CardVoiceTextButton(label: l10n.guardianVoiceDelete, onTap: onDelete, isSubtle: true),
    ];
    final player = Row(
      children: [
        CardVoiceRoundButton(
          iconAsset: isPlaying ? AppAssets.iconStop : AppAssets.iconPlay,
          semanticLabel: isPlaying ? l10n.guardianVoiceStop : l10n.guardianVoicePlay,
          onTap: onTogglePlaying,
        ),
        SizedBox(width: _leadingToText.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: CardVoiceStaticWave(seed: voiceKey.hashCode, playedFraction: playedFraction)),
              SizedBox(height: _textToWave.h),
              Text(caption, style: context.typo.bodySmall.copyWith(color: context.colors.textSecondary)),
            ],
          ),
        ),
      ],
    );
    if (AppTextScale.isLargeTextOf(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          player,
          Wrap(alignment: WrapAlignment.end, children: actions),
        ],
      );
    }
    return Row(children: [Expanded(child: player), ...actions]);
  }

  Widget _texts(BuildContext context, String title, String subtitle) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(context, title),
        Text(subtitle, style: context.typo.bodySmall.copyWith(color: context.colors.textSecondary)),
      ],
    );
  }

  Widget _title(BuildContext context, String text) => Text(
        // 어절 중간(숫자와 초 사이)에서 꺾이지 않게
        keepWords(text, locale: context.appLocale),
        semanticsLabel: text,
        style: context.typo.body.copyWith(color: context.colors.textPrimary, fontWeight: FontWeight.w600),
      );
}
