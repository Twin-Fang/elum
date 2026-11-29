part of 'card_photo_block.dart';

// 카드 그림 칸 부품: 진행 덮개 · 실패 덮개

/// 그림 위를 덮는 반투명 판 — 뒤 그림은 흐릿하게 비친다(목업 `upload_loading`).
class _Overlay extends StatelessWidget {
  const _Overlay({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(space.xs),
        ),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          // 글자를 키워도 판 밖으로 넘치지 않게 줄인다
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    );
  }
}

/// 진행 중 덮개 (올리는 중 · 다시 그리는 중): 그림을 흐리게 비추고 빛줄기 + (그리는 중) 민트 반짝이 + 아래 글
class _ProgressOverlay extends StatelessWidget {
  const _ProgressOverlay({required this.message, required this.isDrawing});

  final String message;

  /// AI 가 그리는 중 (반짝이). 사진 올리기는 작은 스피너
  final bool isDrawing;

  /// 그림이 비치는 정도 (흰 판 55%)
  static const _veilOpacity = 0.55;
  static const _textPaddingH = 8.0;
  static const _textPaddingV = 10.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final caption = Padding(
      padding: EdgeInsets.symmetric(horizontal: _textPaddingH.w, vertical: _textPaddingV.h),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isDrawing) ...[
              ElumSpinner(size: 16.w, strokeWidth: 2, color: colors.textPrimary),
              SizedBox(width: space.xs.w),
            ],
            Text(
              message,
              style: context.typo.body.copyWith(color: colors.textPrimary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(space.xs),
        child: DecoratedBox(
          decoration: BoxDecoration(color: colors.surface.withValues(alpha: _veilOpacity)),
          // 낭독기가 진행 상황을 바로 읽음
          child: Semantics(
            liveRegion: true,
            label: message,
            child: ExcludeSemantics(child: CardDrawingProgress(hasSparkles: isDrawing, child: caption)),
          ),
        ),
      ),
    );
  }
}

class _FailureOverlay extends StatelessWidget {
  const _FailureOverlay({required this.failure, required this.onButton});

  final PhotoFailure failure;
  final VoidCallback onButton;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;
    final dismiss = failure.kind == PhotoFailureKind.dismissOnly;

    return _Overlay(
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.cardPhotoUploadFailed,
              style: typo.body.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: typo.bodySmall.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: 2.h),
            // 제보를 받았을 때 어디서 터졌는지 찾는 식별자
            Text(
              failure.code,
              style: typo.bodySmall.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: 8.h),
            AppPressable(
              onTap: onButton,
              semanticLabel: dismiss
                  ? context.l10n.commonConfirm
                  : context.l10n.cardPhotoRetry,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: colors.editChipBg,
                    borderRadius: BorderRadius.circular(cardEditChipPillRadius),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!dismiss) ...[
                        const CardEditChipIcon(asset: AppAssets.iconRefresh),
                        SizedBox(width: 6.w),
                      ],
                      Text(
                        dismiss
                            ? context.l10n.commonConfirm
                            : context.l10n.cardPhotoRetry,
                        style: typo.editChipLabel.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
