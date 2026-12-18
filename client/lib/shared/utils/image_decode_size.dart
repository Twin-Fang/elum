import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// 그림 디코딩 크기: 화면에 그리는 칸 크기(논리 px) > 기기 픽셀 수
/// 원본 해상도 그대로 풀면 1600px 사진 한 장이 메모리 약 10MB (작은 썸네일도 같음)
abstract final class ImageDecodeSize {
  /// cover 로 칸을 채울 때 비율이 다른 그림도 흐려지지 않게 둔 여유 (칸 긴 변의 1.5배)
  /// 칸과 비율 차이가 1.5배 이내인 그림(1:1, 4:3, 3:4, 16:9 등)은 늘리지 않고 그려짐
  static const coverAspectAllowance = 1.5;

  /// 논리 폭 > 디코딩 폭(기기 픽셀). 칸 크기를 모르면(무한대·0) null = 원본 그대로
  static int? pixelsFor(BuildContext context, double logicalExtent) {
    if (!logicalExtent.isFinite || logicalExtent <= 0) return null;
    return (logicalExtent * MediaQuery.devicePixelRatioOf(context)).ceil();
  }

  /// cover 칸 크기 > 긴 변 기준 디코딩 크기 (원본보다 작을 때만 줄어듦, ResizeImage 기본값)
  static ImageProvider coverProvider(
    BuildContext context,
    ImageProvider original,
    BoxConstraints constraints,
  ) {
    final longestSide = math.max(
      constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0,
      constraints.maxHeight.isFinite ? constraints.maxHeight : 0.0,
    );
    final pixels = pixelsFor(context, longestSide * coverAspectAllowance);
    if (pixels == null) return original;
    // 정사각 상자 안에 비율 유지로 맞춤 (fit) > 긴 변이 pixels 를 넘지 않음
    return ResizeImage(
      original,
      width: pixels,
      height: pixels,
      policy: ResizeImagePolicy.fit,
    );
  }
}
