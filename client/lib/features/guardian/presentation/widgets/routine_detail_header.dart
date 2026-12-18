import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/content_locale.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/elum_circle_icon_button.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/elum_bottom_sheet.dart';
import '../../../../core/widgets/kept_text.dart';

/// 스크롤해도 남는 머리 부분.
class RoutineDetailHeader extends StatelessWidget {
  const RoutineDetailHeader({
    super.key,
    required this.title,
    required this.language,
    this.caption,
    this.onMoreTap,
    this.onTitleEditTap,
    this.onExportTap,
    this.progressLabel,
  });

  final String title;

  /// 제목(일과 글)의 언어. 아래 caption 은 화면 문구라 따르지 않는다.
  final String language;

  /// 제목 아래 한 줄 (`엄마가 만든 일과예요`). 없으면 자리도 없다 — 내 일과의 시트는 그대로다.
  final String? caption;

  /// 있으면 제목 오른쪽에 `⋯` 버튼을 둔다 (#834)
  final VoidCallback? onMoreTap;

  /// 있으면 제목 옆 연필 > 이름 바꾸기 (고칠 수 있는 일과만)
  final VoidCallback? onTitleEditTap;

  /// 있으면 제목 오른쪽에 ↓ 버튼 > 카드 저장하기 (#1073 · #1461)
  final VoidCallback? onExportTap;

  /// 제목 아래 진행 한 줄 (`오늘 2/5 했어요`). 없으면 자리도 없다 (#1298)
  final String? progressLabel;

  /// 동그라미 버튼(누르는 자리 48)과 제목 첫 줄 가운데를 맞추는 위 여백
  static const _titleTopInset = 10.0;

  /// 제목: 일과 글 언어 + 어절 단위 줄바꿈 (끝 글자 하나만 다음 줄로 넘어가지 않게). 고칠 수 있으면 제목도 눌러 이름 바꾸기
  Widget _buildTitle(BuildContext context) {
    final title = Padding(
      padding: EdgeInsets.only(top: _titleTopInset.h),
      child: ContentLocale(
        language: language,
        child: KeptText(
          this.title,
          style: context.typo.sheetTitle.copyWith(color: context.colors.sheetTitleText),
        ),
      ),
    );
    final onTitleEditTap = this.onTitleEditTap;
    if (onTitleEditTap == null) return title;
    return AppPressable(
      onTap: onTitleEditTap,
      scaleDown: AppPressable.scaleCard,
      semanticLabel: context.l10n.routineTitleEdit,
      child: title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      // 배경이 없으면 스크롤되는 목록이 제목 뒤로 비친다 (덤프의 `스크롤 시 fix 영역`에도
      // background 사각형이 따로 있다).
      color: colors.background,
      // 시안(980:5146) 헤더는 68 높이다 — 손잡이 16 · 제목 40~60 · 아래 8.
      // 아래를 16 으로 두면 헤더가 76 이 되어 목록 전체가 8 씩 밀린다.
      //
      // 위는 **12**다. 16 으로 두어 손잡이가 시안보다 4 내려가 있었다.
      // 아래 제목까지의 간격에서 그 4 를 되돌려 주므로 목록은 제자리다.
      padding: EdgeInsets.fromLTRB(24.w, ElumSheetSurface.defaultHandleTop.h, 24.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: ElumSheetHandle()),
          // 위 여백에서 줄인 4 를 여기서 되돌린다 — 손잡이만 올라가고 제목·목록은 시안 자리에 그대로 있다
          SizedBox(height: 24.h),
          // 제목(어절 단위 줄바꿈) + 오른쪽 같은 모양 동그라미 셋: 이름 바꾸기 · 카드 저장하기 ↓ · ⋯ (#1458)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildTitle(context)),
              if (onTitleEditTap case final onTitleEditTap?)
                ElumCircleIconButton(
                  iconAsset: AppAssets.iconPencilEdit,
                  semanticLabel: context.l10n.routineTitleEdit,
                  onTap: onTitleEditTap,
                ),
              if (onExportTap case final onExportTap?) ...[
                SizedBox(width: 8.w),
                ElumCircleIconButton(
                  iconAsset: AppAssets.iconDownload,
                  semanticLabel: context.l10n.cardExportOpen,
                  onTap: onExportTap,
                ),
              ],
              if (onMoreTap case final onMoreTap?) ...[
                SizedBox(width: 8.w),
                ElumCircleIconButton(
                  iconAsset: AppAssets.iconMenuDots,
                  semanticLabel: context.l10n.routineDetailMore,
                  onTap: onMoreTap,
                ),
              ],
            ],
          ),
          if (caption != null) ...[
            SizedBox(height: 4.h),
            Text(
              caption!,
              style: context.typo.body.copyWith(color: colors.textSecondary),
            ),
          ],
          if (progressLabel case final progressLabel?) ...[
            SizedBox(height: 4.h),
            Text(
              progressLabel,
              style: context.typo.body.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
