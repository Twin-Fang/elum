import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/theme_context_ext.dart';
import 'elum_scaffold.dart';

/// 가장자리가 흐려지는 스크롤 칸: 위·아래로 스크롤된 만큼만 그 가장자리가 흐려져 잘린 글이 싹둑 잘려 보이지 않고 더 있음을 알림
/// 그라데이션·유리 배경 위에서도 줄이 남지 않게 바탕색 띠 대신 알파 마스크로 흐림 (가만히 있을 때 첫 줄·끝 줄은 흐려지지 않음)
class FadedScrollView extends StatefulWidget {
  const FadedScrollView({
    super.key,
    required this.child,
    this.shouldFadeTop = false,
    this.shouldFadeBottom = false,
    this.hasBottomPadding = false,
  });

  final Widget child;

  /// 위로 스크롤돼 올라간 내용을 윗변에서 흐리게 (머리 줄 밑)
  final bool shouldFadeTop;

  /// 아래로 더 있는 내용을 아랫변에서 흐리게 (하단 버튼 위)
  final bool shouldFadeBottom;

  /// 끝까지 내렸을 때 마지막 줄이 흐림 위에 서도록 끝에 흐림 높이만큼 비움 ([shouldFadeBottom] 과 함께)
  final bool hasBottomPadding;

  @override
  State<FadedScrollView> createState() => _FadedScrollViewState();
}

class _FadedScrollViewState extends State<FadedScrollView> {
  final _controller = ScrollController();
  bool _isRebuildScheduled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 내용 길이·칸 크기가 바뀜 (키보드 열림 등) > 다음 프레임에 흐림 세기를 다시 계산
  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    if (_isRebuildScheduled) return false;
    _isRebuildScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isRebuildScheduled = false;
      if (mounted) setState(() {});
    });
    return false;
  }

  /// 가장자리 흐림 세기 0~1: 스크롤로 가려진 길이가 흐림 높이만큼 되면 1
  double _strengthOf(double hiddenLength, double fadeHeight) =>
      fadeHeight <= 0 ? 0 : (hiddenLength / fadeHeight).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final topFadeHeight = ElumScaffold.topFadeHeight.h;
    final bottomFadeHeight = ElumScaffold.bottomFadeHeight.h;
    // dstIn 은 알파만 봄 (색은 무관)
    final opaque = context.colors.background;

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetricsChanged,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) {
            final position = _controller.hasClients && _controller.position.hasContentDimensions
                ? _controller.position
                : null;
            final topStrength = widget.shouldFadeTop && position != null
                ? _strengthOf(position.pixels - position.minScrollExtent, topFadeHeight)
                : 0.0;
            final bottomStrength = widget.shouldFadeBottom && position != null
                ? _strengthOf(position.maxScrollExtent - position.pixels, bottomFadeHeight)
                : 0.0;
            final height = bounds.height <= 0 ? 1.0 : bounds.height;
            return LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                opaque.withValues(alpha: 1 - topStrength),
                opaque,
                opaque,
                opaque.withValues(alpha: 1 - bottomStrength),
              ],
              stops: [
                0,
                (topFadeHeight / height).clamp(0.0, 0.5),
                (1 - bottomFadeHeight / height).clamp(0.5, 1.0),
                1,
              ],
            ).createShader(bounds);
          },
          child: child,
        ),
        child: SingleChildScrollView(
          controller: _controller,
          padding: EdgeInsets.only(
            bottom: widget.hasBottomPadding ? bottomFadeHeight : 0,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
