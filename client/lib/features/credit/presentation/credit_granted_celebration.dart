import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/haptics/tap_haptics.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_celebration.dart';
import '../../../core/widgets/elum_dialog.dart';
import '../../../core/widgets/elum_guide_panel.dart';
import '../application/credit_start_gate.dart';
import '../application/low_credit_notice.dart';
import '../data/credit_repository.dart';

/// 크레딧 받은 순간 창: 잔액 다시 읽기 > 축하 창 (광고 보상 · 꾸러미 구매 공통). 버튼을 누르면 true
///
/// 서버가 지급한 뒤에만 부른다. 잔액 조회가 실패하면 게이지 없이 축하만
Future<bool?> showCreditGrantedCelebration(
  BuildContext context,
  CreditRepository repository, {
  required int grantedCredits,
  required String illustrationAsset,
  required String reasonText,
  required String buttonLabel,
}) async {
  final balance = await _readBalanceAfterGrant(repository);
  if (!context.mounted) return null;
  return showElumGuideDialog<bool>(
    context: context,
    builder: (_) => CreditGrantedCelebration(
      grantedCredits: grantedCredits,
      balance: balance,
      illustrationAsset: illustrationAsset,
      reasonText: reasonText,
      buttonLabel: buttonLabel,
    ),
  );
}

/// 받은 뒤 잔액 (조회 실패 · 크레딧 꺼짐이면 null > 잔액 줄 없이 축하만)
Future<int?> _readBalanceAfterGrant(CreditRepository repository) async {
  try {
    final summary = await repository.getMine().timeout(creditStartCheckTimeout);
    return summary.enabled ? summary.available : null;
  } catch (e) {
    AppLogger.error('[credit celebration] balance read failed (gauge hidden)', e);
    return null;
  }
}

/// 크레딧 받은 순간 창 본문: 축하 장면(그림 튐 > 제목 > 받은 이유 > 이전 > 지금 잔액 게이지, 햅틱) > 주 버튼 하나 (누르면 true)
///
/// 받은 수를 모르면 숫자 없는 제목. 잔액 조회가 실패하면 게이지 없음. 게이지 가득 = 일과 1개 어림 크레딧
class CreditGrantedCelebration extends StatelessWidget {
  const CreditGrantedCelebration({
    super.key,
    required this.grantedCredits,
    required this.balance,
    required this.illustrationAsset,
    required this.reasonText,
    required this.buttonLabel,
  });

  /// 받은 크레딧 (0 이면 모름)
  final int grantedCredits;

  /// 받은 뒤 잔액 (조회 실패면 null)
  final int? balance;

  /// 받은 길마다 다른 그림 (광고 보상 · 꾸러미)
  final String illustrationAsset;

  /// 왜 받았는지 한 줄
  final String reasonText;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final balance = this.balance;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCelebration(
          illustrationAsset: illustrationAsset,
          title: grantedCredits > 0 ? l10n.creditRewardTitle(grantedCredits) : l10n.creditRewardTitleNoCount,
          reasonText: reasonText,
          gauge: balance == null
              ? null
              : AppCelebrationGauge(
                  // 받기 전 잔액에서 차오름
                  before: (balance - grantedCredits).clamp(0, balance),
                  after: balance,
                  maximum: lowCreditRoutineEstimate,
                  valueFormat: l10n.creditGuideCount,
                ),
        ),
        SizedBox(height: context.space.md.h),
        ElumDialogButton(label: buttonLabel, onTap: withTapHaptic(() => Navigator.of(context).pop(true))),
      ],
    );
  }
}
