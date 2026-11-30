import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/elum_spinner.dart';

/// 목록 끝 상태 (피드 · 내가 쓴 글 · 댓글 공통): 다음 쪽 받는 중 스피너 | 받기 실패 `눌러서 다시 해 보세요` 줄 | 없음
class TalkListEndState extends StatelessWidget {
  const TalkListEndState({
    super.key,
    required this.isLoadingMore,
    required this.hasLoadMoreFailed,
    required this.onRetryPressed,
  });

  final bool isLoadingMore;
  final bool hasLoadMoreFailed;
  final VoidCallback onRetryPressed;

  /// 스피너 한 변
  static const _spinnerSize = 24.0;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final colors = context.colors;
    if (isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: space.sm.h),
        child: Center(
          child: ElumSpinner(size: _spinnerSize.w, color: colors.talkMetaIcon),
        ),
      );
    }
    if (!hasLoadMoreFailed) return const SizedBox.shrink();
    return AppPressable(
      onTap: onRetryPressed,
      scaleDown: AppPressable.scaleCard,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: space.screenH.w,
          vertical: space.md.h,
        ),
        child: Center(
          child: Text(
            context.l10n.talkLoadMoreRetry,
            textAlign: TextAlign.center,
            style: context.typo.talkGuide.copyWith(color: colors.talkMetaText),
          ),
        ),
      ),
    );
  }
}
