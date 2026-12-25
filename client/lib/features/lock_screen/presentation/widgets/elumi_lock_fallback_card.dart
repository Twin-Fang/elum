import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pop_in.dart';

/// 이룸이 잠금화면 카드에 지금 할 카드가 없을 때: 큰 그림 한 장 + 한 줄
/// 오늘 일과를 다 했으면 별 + "다 했어요!", 그 밖에는 "앱을 열어 오늘 일과를 확인해요"
/// 보호자 요약(오늘 이룸이 일과 · 2/3 · 다음 할 일)은 보이지 않음 (이룸이가 읽을 숫자·호칭이 없게)
class ElumiLockFallbackCard extends StatelessWidget {
  const ElumiLockFallbackCard({super.key, this.isAllDone = false});

  final bool isAllDone;

  /// 그림 한 변 (393 기준, 이룸이 카드 그림 280 보다 작게: 할 일 카드가 아님)
  static const _artSize = 200.0;

  @override
  Widget build(BuildContext context) {
    final message = isAllDone ? context.l10n.childHomeGroupAllDone : context.l10n.lockScreenStaleMessage;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppPopIn(
          child: Image.asset(
            isAllDone ? AppAssets.featureIconStar : AppAssets.featureIconLockScreen,
            width: _artSize.w,
            height: _artSize.w,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
        SizedBox(height: context.space.lg.h),
        Text(
          keepWords(message, locale: context.appLocale),
          semanticsLabel: message,
          textAlign: TextAlign.center,
          style: context.typo.cardHeadline.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
