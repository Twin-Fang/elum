import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/widgets/app_reveal.dart';
import '../../../../core/widgets/elum_spinner.dart';
import '../../../../shared/example_card_image/example_card_art.dart';
import '../../../../shared/example_card_image/example_card_image_catalog.dart';
import '../../../../shared/pictogram/pictogram_art.dart';
import '../../../../shared/pictogram/pictogram_catalog.dart';
import '../../../../shared/utils/image_decode_size.dart';
import '../../data/card_image_repository.dart';

/// 카드 그림 조회 상태 — 화면이 "그림이 없다"를 알아야 할 때 쓴다.
enum CardImageState {
  /// 받는 중. 아직 모른다 — 기본 카드도 그리지 않는다.
  loading,

  /// 그림이 있다.
  ready,

  /// 그림이 없다 — 저장 전 카드·서버가 못 줬다·받다가 실패했다.
  none,
}


/// 카드 한 장의 그림 상태를 구독한다. [CardImage]와 카드 안 배치가 **같은 값**을 본다 —
/// 각자 판정하면 그림 자리는 기본 카드인데 제목 줄은 그림이 있는 것처럼 어긋난다.
CardImageState watchCardImageState(
  WidgetRef ref, {
  required String routineId,
  required String stepId,
  String? imagePath,
}) {
  if (!canFetchCardImage(routineId, stepId)) return CardImageState.none;
  return ref
      .watch(
        cardImageProvider(
          (routineId: routineId, stepId: stepId, imagePath: imagePath),
        ),
      )
      .when(
        loading: () => CardImageState.loading,
        error: (_, _) => CardImageState.none,
        data: (bytes) =>
            bytes == null ? CardImageState.none : CardImageState.ready,
      );
}

/// 사진·AI 그림 없이 번들 그림(예시 이미지·픽토그램)이 그림 자리를 채우는가
/// [CardImage] 와 카드 안 제목 줄 배치가 같은 판정을 쓴다
bool showsBundledArt(
  CardImageState state, {
  String? pictogramId,
  String? exampleImageId,
}) =>
    state == CardImageState.none &&
    (ExampleCardImageCatalog.parse(exampleImageId) != null ||
        PictogramCatalog.parse(pictogramId) != null);

/// 카드 이미지.
///
/// 서버가 AI로 만든 그림을 `GET /api/routines/{id}/steps/{stepId}/image`로 준다.
/// **인증이 필요해 `Image.network`를 쓸 수 없다** — Authorization 헤더가 붙지 않는다.
/// 그래서 바이트를 직접 받아 `Image.memory`로 그린다.
///
/// 그림이 없으면 [emptyBuilder]가 만든 **기본 카드**를 보여준다.
/// 자리를 비우면 카드 비율이 무너지고, 카드와 상관없는 고정 일러스트는 뜻을 흐린다.
class CardImage extends ConsumerWidget {
  const CardImage({
    super.key,
    required this.routineId,
    required this.stepId,
    this.imagePath,
    this.pictogramId,
    this.exampleImageId,
    this.pictogramLabel = '',
    required this.emptyBuilder,
  });

  /// 기다림 표시 지름 (썸네일 칸에도 들어가는 크기, 화면 비율 미적용)
  static const _loadingSpinnerSize = 24.0;

  final String routineId;
  final String stepId;

  /// 그림이 없을 때 보여줄 무료 픽토그램 id. null·카탈로그에 없는 값이면 [emptyBuilder].
  final String? pictogramId;

  /// 앱에 번들된 예시 카드 이미지 id (#866). 있으면 픽토그램보다 먼저 보여준다.
  final String? exampleImageId;

  /// 낭독기가 번들 그림 대신 읽을 이름 — 카드 제목.
  final String pictogramLabel;

  /// 서버가 준 그림 열쇠. **캐시 열쇠의 일부다** — 보호자가 사진으로 바꾸면 값이 바뀌고,
  /// 그 순간 이전 그림 캐시를 버리고 새로 받는다. 모르면 null.
  final String? imagePath;

  /// 그림도 픽토그램도 없을 때 자리를 채울 기본 카드.
  final WidgetBuilder emptyBuilder;

  /// 그림이 없을 때 자리를 채운다: 예시 이미지 > 픽토그램 > 기본 카드.
  WidgetBuilder get _noPictureBuilder {
    final pictogram = PictogramCatalog.parse(pictogramId);
    final pictogramBuilder = pictogram == null
        ? emptyBuilder
        : (BuildContext context) => PictogramArt(
            id: pictogram,
            label: pictogramLabel,
            fallbackBuilder: emptyBuilder,
          );
    final exampleImage = ExampleCardImageCatalog.parse(exampleImageId);
    if (exampleImage == null) return pictogramBuilder;
    // 예시 이미지를 못 읽으면 픽토그램 > 기본 카드로 내려간다
    return (context) => ExampleCardArt(
      id: exampleImage,
      label: pictogramLabel,
      fallbackBuilder: pictogramBuilder,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = watchCardImageState(
      ref,
      routineId: routineId,
      stepId: stepId,
      imagePath: imagePath,
    );

    final child = switch (state) {
      // 받는 중에는 기본 카드를 그리지 않음 (그림이 오는 카드마다 번쩍였다 사라짐)
      // 오래 걸릴 때만 늦게 기다림 표시 (바로 받는 그림에는 안 보임)
      CardImageState.loading => const SizedBox.expand(
        key: ValueKey('loading'),
        child: AppReveal(
          delay: AppMotion.slow,
          offset: 0,
          child: Center(child: ElumSpinner(size: _loadingSpinnerSize)),
        ),
      ),
      CardImageState.none => KeyedSubtree(
        key: const ValueKey('none'),
        child: _noPictureBuilder(context),
      ),
      CardImageState.ready => _Picture(
        routineId: routineId,
        stepId: stepId,
        imagePath: imagePath,
        // 받은 바이트가 깨졌을 때도 픽토그램이 있으면 그것을 먼저 보여준다
        emptyBuilder: _noPictureBuilder,
      ),
    };

    // 그림이 툭 나타나지 않게 부드럽게 바꾼다
    return AnimatedSwitcher(duration: AppMotion.fast, child: child);
  }
}

class _Picture extends ConsumerWidget {
  const _Picture({
    required this.routineId,
    required this.stepId,
    required this.imagePath,
    required this.emptyBuilder,
  });

  final String routineId;
  final String stepId;
  final String? imagePath;
  final WidgetBuilder emptyBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref
        .watch(
          cardImageProvider(
            (routineId: routineId, stepId: stepId, imagePath: imagePath),
          ),
        )
        .value;
    // watchCardImageState 가 ready 를 준 뒤라 bytes 는 있다. 그래도 `!` 대신 막아 둔다.
    if (bytes == null) return emptyBuilder(context);

    // **칸에 꽉 채운다** (시안 `Rectangle 31` 313×230 · objectFit cover).
    // AnimatedSwitcher 의 Stack 은 자식에게 느슨한 제약만 줘서 expand 없이는 그림이 제 비율대로
    // 줄어 칸 안에 떠 버린다 — 정사각 그림이면 좌우로 흰 띠가 생겼다. 칸 비율과 다른 그림은
    // cover 가 넘치는 쪽을 잘라 맞춘다. 열쇠에 imagePath 를 넣어 사진을 바꾸면 부드럽게 갈아 끼운다.
    return SizedBox.expand(
      key: ValueKey('ready|$stepId|$imagePath'),
      // 칸 크기만큼만 디코딩 (썸네일 묶음에서 원본 해상도로 풀면 장마다 수 MB)
      child: LayoutBuilder(
        builder: (context, constraints) => Image(
          image: ImageDecodeSize.coverProvider(context, MemoryImage(bytes), constraints),
          fit: BoxFit.cover,
          // 디코딩 실패도 앱을 죽이면 안 된다 — 기본 카드로 대체한다
          errorBuilder: (context, _, _) => emptyBuilder(context),
        ),
      ),
    );
  }
}
