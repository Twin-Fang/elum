import 'package:flutter/material.dart';

import '../l10n/l10n_context.dart';
import '../text/keep_words.dart';

/// 여러 줄 문장의 줄 길이를 고르게 맞춘 글: 마지막 줄에 한 단어만 남는 것 방지
///
/// 줄 수는 그대로 두고 글 폭을 좁힘. 한국어는 어절, 일본어는 문절 단위로 끊음. 낭독기에는 원문
class BalancedText extends StatelessWidget {
  const BalancedText(this.text, {super.key, required this.style, this.textAlign = TextAlign.start, this.maxLines});

  /// 넘으면 말줄임 (종이 칸)
  final int? maxLines;

  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  /// 좁혀 볼 가장 작은 폭 비율 · 이분 탐색 횟수 (1px 안쪽까지)
  static const _minimumWidthRatio = 0.5;
  static const _searchSteps = 9;

  @override
  Widget build(BuildContext context) {
    final locale = context.appLocale;
    final shaped = shapeForWrap(text, locale);
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: textAlign == TextAlign.center ? Alignment.center : AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: SizedBox(
          width: _balancedWidth(context, shaped, constraints.maxWidth),
          child: Text(
            shaped,
            semanticsLabel: text,
            style: style,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  /// 같은 줄 수가 나오는 가장 좁은 폭 (한 줄이면 [maxWidth] 그대로)
  double _balancedWidth(BuildContext context, String shaped, double maxWidth) {
    if (!maxWidth.isFinite) return maxWidth;
    final painter = TextPainter(
      text: TextSpan(text: shaped, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: context.appLocale,
    );
    int lineCountAt(double width) {
      painter.layout(maxWidth: width);
      return painter.computeLineMetrics().length;
    }

    final lineCount = lineCountAt(maxWidth);
    var narrow = maxWidth * _minimumWidthRatio;
    var wide = maxWidth;
    if (lineCount > 1) {
      for (var step = 0; step < _searchSteps; step++) {
        final middle = (narrow + wide) / 2;
        lineCountAt(middle) > lineCount ? narrow = middle : wide = middle;
      }
    }
    painter.dispose();
    return wide;
  }
}
