import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/l10n/content_locale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../shared/example_card_image/example_card_art.dart';
import '../../../../shared/models/action_card.dart';
import '../../../../shared/pictogram/pictogram_svg_loader.dart';
import '../../../../shared/utils/image_decode_size.dart';
import '../../application/card_export_pictures.dart';
import '../../domain/card_export_options.dart';
import '../../domain/card_palette.dart';

/// 저장 지면의 카드 한 장: 흰 카드 + 디자인 테두리 > 그림 칸(바탕 없이 테두리만) > (번호) > 제목 (+ 설명)
///
/// 지면은 A4 포인트 좌표라 `.w`·`.h` 를 쓰지 않는다 (화면 폭과 무관해야 저장 그림 크기가 같음).
class PrintCard extends StatelessWidget {
  const PrintCard({
    super.key,
    required this.card,
    required this.index,
    required this.picture,
    required this.options,
    required this.language,
    required this.shouldDecodeFullResolution,
    this.shouldShowNumber = true,
    this.shouldShowDescription = false,
  });

  final ActionCard card;

  /// 일과 안 순서 (0부터). 기본 디자인 색과 번호가 따른다
  final int index;
  final CardExportPicture picture;
  final CardExportOptions options;

  /// 일과 언어 (카드 문장 글꼴·줄바꿈)
  final String language;

  /// 받은 그림을 원본 해상도로 푸는가: 저장 굽기 true, 미리 보기 false (칸 크기로 풀어 메모리 절약)
  final bool shouldDecodeFullResolution;

  /// 오려 쓰는 카드는 순서를 바꿔 붙이므로 번호를 뺀다
  final bool shouldShowNumber;

  /// 카드 한 장 이미지만 설명까지 넣는다
  final bool shouldShowDescription;

  /// 카드 모서리 · 안쪽 여백 · 그림↔글 간격 (A4 포인트)
  static const _radius = 16.0;
  static const _inset = 10.0;
  static const _pictureToText = 8.0;
  static const _numberSize = 30.0;
  static const _numberInset = 6.0;
  static const _pictogramInset = 6.0;

  /// 그림 칸 테두리 두께 (포인트, 바탕 없이 이 선만)
  static const _pictureBorderWidth = 1.0;

  /// 큰 글자 디자인의 그림 칸 폭 (카드 폭 대비)
  static const _largeTextPictureWidthFactor = 0.75;

  /// 흑백 디자인: 받은 그림(AI·사진)·앱 예시 그림을 회색으로 (Mulberry 픽토그램은 라이선스상 변형하지 않음)
  static const _grayscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = _PrintCardStyle.of(options.theme, index, colors);
    // 그림이 없으면 그림 칸에 제목을 크게 넣으므로 아래 글 줄은 두지 않음 (같은 제목이 두 번 찍히지 않게)
    final hasText = options.shouldIncludeText && picture.hasPicture;
    final pictureRadius = BorderRadius.circular(_radius - _inset / 2);
    final pictureBox = Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(borderRadius: pictureRadius, child: _picture(context, style)),
        ),
        // 그림 칸: 바탕색 없이 테두리만 (그림 위에 그려 사진 가장자리도 같은 선)
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: pictureRadius,
                border: Border.all(color: style.pictureBorder, width: _pictureBorderWidth),
              ),
            ),
          ),
        ),
        if (shouldShowNumber) Positioned(left: _numberInset, top: _numberInset, child: _number(context, style)),
      ],
    );
    // 카드 모양 고정 (칸 모양과 무관, 남는 곳은 바깥 여백) > 그림 칸 4:3 고정 > 남는 높이에 글
    return Center(
      child: AspectRatio(
        aspectRatio: printCardAspectRatio,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(color: style.border, width: style.borderWidth),
          ),
          padding: const EdgeInsets.all(_inset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: hasText ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              // 큰 글자 디자인은 그림 칸을 줄여 글 자리를 넓힘
              FractionallySizedBox(
                widthFactor: options.theme == CardDesignTheme.largeText ? _largeTextPictureWidthFactor : 1,
                child: AspectRatio(aspectRatio: printCardPictureAspectRatio, child: pictureBox),
              ),
              if (hasText) ...[
                const SizedBox(height: _pictureToText),
                Expanded(child: _texts(context)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // 그림 자리: 받은 그림 > 예시 > 픽토그램 > 제목만 크게 (빈 칸으로 찍히지 않게). 바탕색은 칠하지 않음
  Widget _picture(BuildContext context, _PrintCardStyle style) {
    Widget grayscaleIfNeeded(Widget art) =>
        style.isGrayscalePicture ? ColorFiltered(colorFilter: _grayscale, child: art) : art;
    final bytes = picture.bytes;
    if (bytes != null) {
      return grayscaleIfNeeded(_downloadedPicture(bytes));
    }
    Widget titleOnly(BuildContext context) => Center(
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: FittedBox(fit: BoxFit.scaleDown, child: _title(context, maxLines: 3)),
      ),
    );
    if (picture.exampleImageId case final id?) {
      // 예시 그림은 앱이 가진 루미 그림이라 흑백 변형 가능
      return grayscaleIfNeeded(
        ExampleCardArt(id: id, label: card.displayTitle, fallbackBuilder: titleOnly),
      );
    }
    if (picture.pictogramId case final id?) {
      // 앱용 PictogramArt 는 여백이 화면 기준이라 작은 칸에서 그림이 줄어듦 > 지면은 여백을 칸 비율로
      return Padding(
        padding: const EdgeInsets.all(_pictogramInset),
        child: SvgPicture(
          PictogramSvgLoader(id),
          fit: BoxFit.contain,
          errorBuilder: (context, _, _) => titleOnly(context),
        ),
      );
    }
    return titleOnly(context);
  }

  // 받은 그림: 저장은 원본 해상도, 미리 보기는 칸 크기로 풀기 (ImageDecodeSize)
  Widget _downloadedPicture(Uint8List bytes) {
    final original = MemoryImage(bytes);
    if (shouldDecodeFullResolution) {
      return Image(image: original, fit: BoxFit.cover, gaplessPlayback: true);
    }
    return LayoutBuilder(
      builder: (context, constraints) => Image(
        image: ImageDecodeSize.coverProvider(context, original, constraints),
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    );
  }

  Widget _number(BuildContext context, _PrintCardStyle style) => Container(
    width: _numberSize,
    height: _numberSize,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: style.numberFill, shape: BoxShape.circle),
    child: Text(
      '${index + 1}',
      style: context.typo.printCardNumber.copyWith(color: style.numberText),
    ),
  );

  Widget _texts(BuildContext context) => ContentLocale(
    language: language,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 긴 문장은 잘리지 않게 글자를 줄여 맞춘다 (최대 2줄)
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _title(context, maxLines: 2),
          ),
        ),
        if (shouldShowDescription && card.description != card.displayTitle) ...[
          const SizedBox(height: 4),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                card.description,
                textAlign: TextAlign.center,
                maxLines: 3,
                style: context.typo.printCardDescription.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _title(BuildContext context, {required int maxLines}) => Text(
    card.displayTitle,
    textAlign: TextAlign.center,
    maxLines: maxLines,
    style: (options.theme == CardDesignTheme.largeText
            ? context.typo.printCardTitleLarge
            : context.typo.printCardTitle)
        .copyWith(color: context.colors.textPrimary),
  );
}

/// 디자인 > 카드 선·번호·그림 칸 선 (디자인 하나 더하기 = 여기 한 줄 + [CardDesignTheme] 값 하나)
class _PrintCardStyle {
  const _PrintCardStyle({
    required this.border,
    required this.borderWidth,
    required this.pictureBorder,
    required this.numberFill,
    required this.numberText,
    this.isGrayscalePicture = false,
  });

  final Color border;
  final double borderWidth;

  /// 그림 칸 테두리 색 (안쪽은 칠하지 않음)
  final Color pictureBorder;
  final Color numberFill;
  final Color numberText;
  final bool isGrayscalePicture;

  static _PrintCardStyle of(CardDesignTheme theme, int index, AppColors colors) {
    final palette = CardPalette.at(index);
    return switch (theme) {
      // 순서별 색 테두리 · 번호 (카드 바탕은 흰색)
      CardDesignTheme.basic => _PrintCardStyle(
        border: palette.border,
        borderWidth: 3,
        pictureBorder: palette.border,
        numberFill: palette.border,
        numberText: colors.surface,
      ),
      // 검은 선 + 그림 흑백
      CardDesignTheme.monochrome => _PrintCardStyle(
        border: colors.textPrimary,
        borderWidth: 2,
        pictureBorder: colors.textPrimary,
        numberFill: colors.textPrimary,
        numberText: colors.surface,
        isGrayscalePicture: true,
      ),
      // 순서별 색 굵은 테두리 (글자를 크게 쓰는 쪽은 PrintCard 가 정함)
      CardDesignTheme.largeText => _PrintCardStyle(
        border: palette.border,
        borderWidth: 4,
        pictureBorder: palette.border,
        numberFill: palette.border,
        numberText: colors.surface,
      ),
    };
  }
}
