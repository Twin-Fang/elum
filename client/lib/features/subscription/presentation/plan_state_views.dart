import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_celebration.dart';
import '../../../core/widgets/elum_button.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/elum_sheet_action_row.dart';
import '../../../core/widgets/gem_loading_centerpiece.dart';
import '../../../core/widgets/elum_guide_panel.dart';
import '../../../core/widgets/pro_badge.dart';

/// 결제 단계 안내 한 덩이: 머리 그림 > PRO 배지 > 제목 > 설명 > 버튼 (하나면 꽉 찬 버튼, 둘이면 시트 버튼 줄)
/// 코드가 있으면 실패: 구역 실패 공통 모양([ElumErrorView] 작은 모드)으로 (#1704)
class PlanStateMessage extends StatelessWidget {
  const PlanStateMessage({
    super.key,
    required this.title,
    this.body,
    this.errorCode,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.isPrimaryLoading = false,
  });

  final String title;
  final String? body;

  /// 추적용 식별자 (`E-PLAN-VERIFY` · 서버 코드). null 이면 자리 없음
  final String? errorCode;

  final String primaryLabel;
  final VoidCallback? onPrimary;

  /// 왼쪽 회색 버튼 (보통 `닫기`). null 이면 버튼 하나
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool isPrimaryLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;
    final body = this.body;
    final errorCode = this.errorCode;
    final secondaryLabel = this.secondaryLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorCode != null)
          ElumErrorView(message: title, description: body, errorCode: errorCode, compact: true)
        else
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.space.xs.w),
            child: Column(
              children: [
                const ElumGuideIllustration(asset: AppAssets.myPlanProLumi, size: ElumGuideIllustrationSize.dialog),
                SizedBox(height: context.space.sm.h),
                const ProBadge(),
                SizedBox(height: context.space.sm.h),
                Text(title, textAlign: TextAlign.center, style: typo.sheetStepTitle.copyWith(color: colors.sheetTitleText)),
                if (body != null) ...[
                  SizedBox(height: context.space.xs.h),
                  Text(body, textAlign: TextAlign.center, style: typo.sheetDescription.copyWith(color: colors.sheetTitleText)),
                ],
              ],
            ),
          ),
        SizedBox(height: context.space.lg.h),
        if (secondaryLabel == null)
          ElumButton(label: primaryLabel, loading: isPrimaryLoading, onPressed: onPrimary)
        else
          ElumSheetActionRow(
            cancelLabel: secondaryLabel,
            onCancel: onSecondary,
            confirmLabel: primaryLabel,
            onConfirm: onPrimary,
            isLoading: isPrimaryLoading,
          ),
      ],
    );
  }
}

/// 기다리는 중 한 줄: 보석 + 문구 (가격 불러오기 · 결제 확인)
class PlanProgressLine extends StatelessWidget {
  const PlanProgressLine({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.space.lg.h),
      child: Column(
        children: [
          GemLoadingCenterpiece.compact(),
          SizedBox(height: context.space.sm.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: context.typo.body.copyWith(color: context.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Pro 시작 순간: 축하 장면(왕관 루미 > 제목 > 새로 열린 혜택, 햅틱) > 주 버튼 하나 (크레딧 받은 순간과 같은 크기)
class PlanActivatedCelebration extends StatelessWidget {
  const PlanActivatedCelebration({
    super.key,
    required this.title,
    required this.openedBenefitsText,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;

  /// 새로 열린 혜택 (한 줄씩)
  final String openedBenefitsText;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCelebration(
          illustrationAsset: AppAssets.myPlanProLumi,
          title: title,
          reasonText: openedBenefitsText,
        ),
        SizedBox(height: context.space.lg.h),
        ElumButton(label: buttonLabel, onPressed: onPressed),
      ],
    );
  }
}
