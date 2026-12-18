import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/theme_context_ext.dart';
import '../../../core/widgets/app_pressable.dart';
import '../../../core/widgets/elum_choice_chip.dart';
import '../../../core/widgets/elum_bottom_sheet.dart';
import '../../../core/widgets/elum_sheet_frame.dart';
import '../domain/routine_template.dart';
import '../domain/routine_template_catalog.dart';
import '../../../core/theme/app_spacing.dart';

/// 예시 일과 시트 (#777): 카테고리 고르기 > 예시 고르기 > 고른 예시를 돌려준다
///
/// 시트는 입력칸을 직접 채우지 않는다 — 부르는 쪽(일과 만들기 화면)이 채운다.
class RoutineTemplateSheet extends StatefulWidget {
  const RoutineTemplateSheet({super.key});

  /// 시트 높이 비율 (일과 상세 시트와 같은 0.72)
  static const heightRatio = 0.72;

  static Future<RoutineTemplate?> show(BuildContext context) =>
      showElumSheet<RoutineTemplate>(
        context: context,
        builder: (_) => const RoutineTemplateSheet(),
      );

  static ValueKey<String> categoryKey(RoutineTemplateCategory category) =>
      ValueKey('routine.template.category.${category.name}');

  static ValueKey<String> templateKey(RoutineTemplate template) =>
      ValueKey('routine.template.${template.id}');

  @override
  State<RoutineTemplateSheet> createState() => _RoutineTemplateSheetState();
}

class _RoutineTemplateSheetState extends State<RoutineTemplateSheet> {
  var _category = RoutineTemplateCategory.values.first;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;
    final space = context.space;
    final l10n = context.l10n;
    final templates = routineTemplatesOf(_category);
    // 시트 간격 표준 (ElumSheetFrame): 제목은 본문보다 8 안쪽, 본문 좌우 16
    final bodyInset = space.md.w;
    final titleInset = (space.md + ElumSheetFrame.textInset).w;

    return ElumSheetSurface(
      height:
          MediaQuery.sizeOf(context).height * RoutineTemplateSheet.heightRatio,
      // 여백은 내용에 준다 (시트 면에 주면 손잡이까지 밀려 제목과 겹친다)
      child: Padding(
        padding: EdgeInsets.only(top: ElumSheetFrame.titleTop.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 제목 (설명 없이: 누르면 입력칸이 채워지는 것은 고르면 바로 보임)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: titleInset),
              child: Text(
                l10n.routineTemplateSheetTitle,
                style: typo.sheetTitle.copyWith(color: colors.textPrimary),
              ),
            ),
            SizedBox(height: ElumSheetFrame.headerToBody.h),
            // 분류 칩: 줄바꿈으로 전부 보이게 (옆으로 넘기면 끝 칩이 가장자리에서 잘림)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: bodyInset),
              child: Wrap(
                spacing: space.sm.w,
                runSpacing: space.sm.h,
                children: [
                  for (final category in RoutineTemplateCategory.values)
                    ElumChoiceChip(
                      key: RoutineTemplateSheet.categoryKey(category),
                      label: category.labelOf(l10n),
                      isSelected: category == _category,
                      onTap: () => setState(() => _category = category),
                    ),
                ],
              ),
            ),
            SizedBox(height: space.md.h),
            // 예시 목록
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(
                  bodyInset,
                  0,
                  bodyInset,
                  MediaQuery.paddingOf(context).bottom + ElumSheetFrame.bottomGap.h,
                ),
                itemCount: templates.length,
                separatorBuilder: (_, _) => SizedBox(height: space.xs.h),
                itemBuilder: (context, index) {
                  final template = templates[index];
                  return _TemplateRow(
                    key: RoutineTemplateSheet.templateKey(template),
                    template: template,
                    onTap: () => Navigator.of(context).pop(template),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 예시 한 줄: 이모지 > 이름 (누르면 시트가 닫히고 입력칸이 채워져 꺾쇠 없음)
class _TemplateRow extends StatelessWidget {
  const _TemplateRow({super.key, required this.template, required this.onTap});

  final RoutineTemplate template;
  final VoidCallback onTap;

  /// 줄 높이 56 (모든 줄 같음, 글자가 커지면 늘어남) · 안쪽 가로 18 · 이모지 > 이름 12 · 모서리 20
  static const _minHeight = 56.0;
  static const _paddingHorizontal = 18.0;
  static const _paddingVertical = 12.0;
  static const _iconToText = 12.0;
  static const _radius = AppSpacing.standardCardRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typo = context.typo;

    return AppPressable(
      onTap: onTap,
      semanticLabel: template.textOf(context.l10n),
      child: Container(
        constraints: BoxConstraints(minHeight: _minHeight.h),
        padding: EdgeInsets.symmetric(
          horizontal: _paddingHorizontal.w,
          vertical: _paddingVertical.h,
        ),
        decoration: BoxDecoration(
          color: colors.editChipBg,
          borderRadius: BorderRadius.circular(_radius.r),
        ),
        child: Row(
          children: [
            ExcludeSemantics(child: Text(template.icon, style: typo.sheetTitle)),
            SizedBox(width: _iconToText.w),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  template.textOf(context.l10n),
                  style: typo.sheetStepTitle.copyWith(color: colors.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
