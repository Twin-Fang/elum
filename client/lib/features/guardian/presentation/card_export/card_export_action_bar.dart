import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/layout/app_text_scale.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_button.dart';
import '../../../../core/widgets/elum_secondary_button.dart';
import '../../../../core/widgets/pro_upsell_button.dart';

/// 카드 저장 아래 버튼 한 줄 (ElumScaffold 하단 띠 안): 보조 1 + 주 2, 높이는 주 버튼
///
/// 평소: `공유하기` + `다운로드 (N장)`. Free 가 잠긴 값을 미리 보는 중: `되돌리기` + Pro 버튼
/// 큰 글자: 위 주 버튼 · 아래 보조 버튼 전체 폭 (좁은 칸에서 글이 꺾이지 않게, #1591)
class CardExportActionBar extends StatelessWidget {
  const CardExportActionBar({
    super.key,
    required this.secondaryLabel,
    required this.onSecondaryTap,
    required this.primary,
    this.secondaryKey,
  });

  /// 공유 시트 위치(아이패드 팝오버)를 재는 자리
  final Key? secondaryKey;
  final String secondaryLabel;
  final VoidCallback? onSecondaryTap;
  final Widget primary;

  /// 보조 : 주 폭 비율
  static const _secondaryFlex = 1;
  static const _primaryFlex = 2;

  /// 평소 한 줄: 공유하기 + 다운로드 (N장). 준비 중이면 다운로드에 스피너, [isReady] 가 아니면 둘 다 꺼짐
  factory CardExportActionBar.export({
    Key? key,
    Key? shareKey,
    required BuildContext context,
    required int downloadCount,
    required bool isPreparing,
    required bool isBusy,
    required bool isReady,
    required VoidCallback onDownload,
    required VoidCallback onShare,
  }) {
    final l10n = context.l10n;
    final canAct = isReady && !isBusy;
    return CardExportActionBar(
      key: key,
      secondaryKey: shareKey,
      secondaryLabel: l10n.cardExportShare,
      onSecondaryTap: canAct ? onShare : null,
      primary: ElumButton(
        label: l10n.cardExportDownloadCount(downloadCount),
        loading: isBusy || isPreparing,
        onPressed: canAct ? onDownload : null,
      ),
    );
  }

  /// Pro 미리 보기 한 줄: 되돌리기 + Pro 버튼 (체험 기간 글)
  factory CardExportActionBar.proPreview({
    Key? key,
    required BuildContext context,
    required VoidCallback onRevert,
    required VoidCallback onLearnPro,
    String? freeTrialLabel,
  }) => CardExportActionBar(
    key: key,
    secondaryLabel: context.l10n.cardExportRevertPreview,
    onSecondaryTap: onRevert,
    primary: ProUpsellButton(style: ProUpsellStyle.filled, onTap: onLearnPro, freeTrialLabel: freeTrialLabel),
  );

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final secondaryButton = ElumSecondaryButton(key: secondaryKey, label: secondaryLabel, onTap: onSecondaryTap);
    if (AppTextScale.isLargeTextOf(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [primary, SizedBox(height: space.xs.h), secondaryButton],
      );
    }
    // 두 버튼 같은 높이 (주 버튼 66)
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: space.buttonH.h),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: _secondaryFlex,
              child: secondaryButton,
            ),
            SizedBox(width: space.xs.w),
            Expanded(flex: _primaryFlex, child: primary),
          ],
        ),
      ),
    );
  }
}
