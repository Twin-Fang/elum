import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/logger/app_logger.dart';
import '../../../../shared/pictogram/pictogram_svg_loader.dart';
import '../../application/card_export_pictures.dart';
import '../../data/card_export_files.dart';
import 'print_sheets.dart';

/// 저장 지면 굽기: 원본 그림 미리 읽기 > 화면 밖에 지면 한 장씩 그림 > PNG > 받은 그림 캐시 비움
///
/// 미리 보기는 칸 크기로 푼 그림이라 그대로 구우면 흐려짐 > 원본 해상도 지면을 한 장씩만 따로 그린다 (한꺼번에 다 그리지 않음)
class CardExportCapture {
  const CardExportCapture({this.files = const CardExportFiles()});

  final CardExportFiles files;

  /// 그림·svg 가 자리 잡을 때까지 기다리는 프레임 수 (원본은 미리 읽어 둬서 캐시에서 바로 나옴, svg 그림 풀기 몇 프레임 여유)
  static const _settleFrameCount = 4;

  /// 원본 해상도 지면 [sheets] > PNG 목록 (차례 그대로). 실패하면 던짐 (부르는 쪽이 E-EXPORT-RENDER)
  Future<List<Uint8List>> capturePngs(
    BuildContext context, {
    required List<PrintSheet> sheets,
    required CardExportPictures pictures,
  }) async {
    final overlay = Overlay.of(context);
    await _precacheFullResolution(context, pictures);
    try {
      final pngs = <Uint8List>[];
      for (final sheet in sheets) {
        pngs.add(await _captureOne(overlay, sheet));
      }
      return pngs;
    } finally {
      // 원본 해상도로 푼 받은 그림은 저장이 끝나면 메모리에서 내림 (성공·실패 공통)
      _evictFullResolution(pictures);
    }
  }

  // 지면 하나: 화면 밖 오버레이에 그림 > 프레임 대기 > PNG > 오버레이 걷기 (성공·실패 공통)
  Future<Uint8List> _captureOne(OverlayState overlay, PrintSheet sheet) async {
    final boundaryKey = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        // 화면 왼쪽 밖 (그리기는 하되 보이지 않음)
        left: -sheet.size.width * 2,
        top: 0,
        width: sheet.size.width,
        height: sheet.size.height,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              key: boundaryKey,
              child: SizedBox.fromSize(size: sheet.size, child: sheet.page),
            ),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    try {
      await _waitForPaint();
      final boundary = boundaryKey.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) throw StateError('card export sheet not painted');
      return await files.capturePng(boundary, sheet.pixelRatio);
    } finally {
      entry.remove();
    }
  }

  Future<void> _waitForPaint() async {
    for (var frame = 0; frame < _settleFrameCount; frame++) {
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  // 원본 그림 미리 읽기 (받은 그림 · 예시 그림 · 픽토그램). 덜 읽힌 채 구우면 빈 칸이 찍힘
  Future<void> _precacheFullResolution(BuildContext context, CardExportPictures pictures) async {
    try {
      for (final picture in pictures.byCardId.values) {
        if (!context.mounted) return;
        if (picture.bytes case final bytes?) {
          await precacheImage(MemoryImage(bytes), context);
        } else if (picture.exampleImageId case final id?) {
          await precacheImage(AssetImage(AppAssets.exampleRoutineImage(id)), context);
        } else if (picture.pictogramId case final id?) {
          final loader = PictogramSvgLoader(id);
          await svg.cache.putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null));
        }
      }
    } on Object catch (error) {
      // 미리 읽기 실패는 막지 않는다 — 그 그림은 그릴 때 대체 그림(제목)으로 내려감
      AppLogger.error('card export precache failed', error);
    }
  }

  void _evictFullResolution(CardExportPictures pictures) {
    final imageCache = PaintingBinding.instance.imageCache;
    for (final picture in pictures.byCardId.values) {
      if (picture.bytes case final bytes?) imageCache.evict(MemoryImage(bytes));
    }
  }
}
