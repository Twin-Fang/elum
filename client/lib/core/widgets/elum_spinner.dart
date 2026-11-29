import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 작은 인라인 로딩 스피너.
///
/// [size] 는 호출한 쪽이 화면 비율을 적용한 최종 값이다(`.w` 포함). null 이면 부모가 정한 크기를
/// 따른다. 화면 한 장을 채우는 로딩은 [ElumStateBody.loading] 을 쓴다.
class ElumSpinner extends StatelessWidget {
  const ElumSpinner({
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 2,
  });

  /// 기다림 창·칸 안 대기 스피너 (광고 대기 · 구매 복원 · 결제 확인 · 꾸러미 가격): 32, 굵기 3
  factory ElumSpinner.wait({Key? key}) => ElumSpinner(key: key, size: _waitSize.w, strokeWidth: _waitStrokeWidth);

  static const _waitSize = 32.0;
  static const _waitStrokeWidth = 3.0;

  final double? size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final spinner = CircularProgressIndicator(
      strokeWidth: strokeWidth,
      color: color,
    );
    final size = this.size;
    if (size == null) return spinner;
    return SizedBox(width: size, height: size, child: spinner);
  }
}
