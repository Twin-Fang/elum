import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/layout/layout_context_ext.dart';
import '../../../../core/layout/window_size_class.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_scaffold.dart';

/// 카드 저장 화면 틀: 옵션을 바꾸는 동안 미리 보기가 늘 보이게
///
/// 폰·세로 태블릿: 위 미리 보기 고정 + 아래 옵션만 스크롤 (옵션이 짧으면 남는 높이를 미리 보기가 씀) / 가로 태블릿: 왼쪽 미리 보기 + 오른쪽 옵션 스크롤
class CardExportLayout extends StatelessWidget {
  const CardExportLayout({super.key, required this.preview, required this.options});

  final Widget preview;
  final Widget options;

  /// 화면 좌우 여백 (설정 계열 하위 화면과 같음)
  static const horizontalPadding = 16.0;

  /// 위 미리 보기 기본 높이: 본문 높이 대비 (폰 · 세로 태블릿), 최소 높이. 옵션이 길 때 지키는 높이
  static const _phonePreviewHeightFactor = 0.42;
  static const _tabletPreviewHeightFactor = 0.5;
  static const _minPreviewHeight = 200.0;

  /// 미리 보기 ↔ 옵션 사이, 옵션 칸 위 흐림 높이
  static const _previewToOptions = 12.0;
  static const _topFadeHeight = 16.0;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final layout = context.layout;
    final sizeClass = context.sizeClass;
    final isSideBySide = sizeClass == WindowSizeClass.expanded && context.isLandscape;
    // 머리 줄 아래 첫 내용 간격 (형제 하위 화면과 같은 24)
    final topGap = space.lg.h;
    if (isSideBySide) {
      return Padding(
        padding: EdgeInsets.only(top: topGap),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: Padding(padding: EdgeInsets.only(bottom: _bottomInset(context)), child: preview)),
            SizedBox(width: layout.paneGutter.w),
            SizedBox(width: layout.sidePanelWidth.w, child: _optionsScroll(context)),
          ],
        ),
      );
    }
    final previewHeightFactor = sizeClass == WindowSizeClass.compact ? _phonePreviewHeightFactor : _tabletPreviewHeightFactor;
    return LayoutBuilder(
      builder: (context, constraints) {
        final previewHeight = (constraints.maxHeight * previewHeightFactor).clamp(_minPreviewHeight.h, constraints.maxHeight);
        // 옵션 칸 최대 높이: 기본 미리 보기 높이를 뺀 나머지 (넘으면 스크롤). 짧으면 남는 높이가 미리 보기로 감
        final optionsMaxHeight = (constraints.maxHeight - topGap - previewHeight - _previewToOptions.h).clamp(0.0, constraints.maxHeight);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: topGap),
            Expanded(child: preview),
            SizedBox(height: _previewToOptions.h),
            // heightFactor 1: 옵션 높이만큼만 차지 (Center 는 최대 높이를 다 먹음)
            // 옵션 줄이 늘고 줄 때 미리 보기가 튀지 않게 높이 변화를 부드럽게 (동작 줄이기면 바로)
            Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: AnimatedSize(
                duration: AppMotion.isReducedMotionOf(context) ? Duration.zero : AppMotion.fast,
                curve: AppMotion.standard,
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: layout.contentColumnMaxWidth.w, maxHeight: optionsMaxHeight),
                  child: _optionsScroll(context),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 옵션 스크롤 끝 여백: 아래 버튼 띠의 흐림 자리 + 한 칸 (마지막 옵션이 버튼 뒤에 숨지 않게)
  double _bottomInset(BuildContext context) => ElumScaffold.bottomFadeHeight.h + context.space.lg.h;

  // 옵션만 스크롤 (위 가장자리는 흐려지며 미리 보기 밑으로 사라짐)
  Widget _optionsScroll(BuildContext context) {
    final fadeStop = _topFadeHeight.h;
    // dstIn 은 알파만 봄 (색은 무관)
    final opaque = context.colors.background;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [opaque.withValues(alpha: 0), opaque],
        stops: [0, bounds.height <= 0 ? 0 : (fadeStop / bounds.height).clamp(0.0, 1.0)],
      ).createShader(bounds),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(top: fadeStop, bottom: _bottomInset(context)),
        child: options,
      ),
    );
  }
}
