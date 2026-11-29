import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/layout/app_text_scale.dart';
import '../../../../core/layout/layout_context_ext.dart';
import '../../../../core/layout/window_size_class.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/character_badge.dart';
import '../../../../core/widgets/elum_circle_icon_button.dart';
import '../../../../core/widgets/elum_floating_pill_button.dart';
import '../../../../core/widgets/elum_spinner.dart';
import '../../../member/application/plan_access.dart';
import '../../../subscription/domain/plan_benefit.dart';
import '../../application/guardian_child_identity.dart';
import '../../application/routine_schedule_controller.dart';
import '../../application/routine_manage_coach_notifier.dart';
import 'coach_help_button.dart';
import '../../../../core/widgets/elum_empty_state.dart';
import '../../../../core/widgets/elum_state_body.dart';

// 일과관리 칸 화면 조각: 머리, 빈 상태, `+ 일과 만들기` 버튼 (#805). 격자는 library_entry_grid.dart

/// 제목 + 오른쪽 📅 주간 계획 동그라미(Free 는 PRO) + (폰만) 오른쪽 위 이룸이 화면 배지. 태블릿은 옆 메뉴에 입구가 있다
class LibraryManageHeader extends ConsumerWidget {
  const LibraryManageHeader();

  /// 입구 2개를 제목 옆 한 줄에 둘 수 있는 최소 폭 (393 폰은 제목이 한 글자씩 꺾여 아래 줄로 내림)
  static const _twoEntriesInlineMinWidth = 480.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;
    final isPhone = context.sizeClass == WindowSizeClass.compact;
    final identity = ref.watch(guardianChildIdentityProvider);
    // 입구: 주간 계획 (Pro 이거나 정해 둔 반복이 있을 때) · Free 면 Pro 배지
    final access = ref.watch(planAccessProvider);
    final entries = <Widget>[
      if (ref.watch(canShowRoutineScheduleProvider))
        ElumCircleIconButton(
          iconAsset: AppAssets.iconCalendar,
          semanticLabel: context.l10n.weeklyPlanEntry,
          shouldShowProBadge: access.shouldShowTeaserFor(PlanBenefit.routineSchedule),
          onTap: () => context.push(Routes.guardianWeeklyPlan),
        ),
    ];
    // 제목 + 사용법(코치마크) 다시 보기 `?`
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            context.l10n.guardianTabManage,
            // 제목은 한 줄을 지킨다 (입구 알약이 줄어들어 자리를 내줌)
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: context.typo.libraryTitle.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        // `?` 누름 영역 40 안에 그림 둘레 10 이 있어 따로 띄우지 않음
        CoachHelpButton(
          onTap: () => ref
              .read(routineManageCoachProvider.notifier)
              .requestReplay(),
        ),
      ],
    );
    final badge = isPhone
        ? AppPressable(
            onTap: () => context.go(Routes.child),
            scaleDown: AppPressable.scaleIcon,
            semanticLabel: context.l10n.guardianHomeGoChildScreen,
            child: CharacterBadge(character: identity.character),
          )
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.screenH.w,
        space.sm.h,
        space.screenH.w,
        0,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shouldStackEntries = entries.isNotEmpty &&
              (AppTextScale.isLargeTextOf(context) || (entries.length >= 2 && constraints.maxWidth < _twoEntriesInlineMinWidth));
          if (shouldStackEntries) {
            // 제목·배지 한 줄 > 입구 줄 (좁으면 또 내림)
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [Expanded(child: title), ?badge]),
                SizedBox(height: space.xs.h),
                Wrap(spacing: space.xs.w, runSpacing: space.xs.h, children: entries),
              ],
            );
          }
          return Row(
            children: [
              title,
              // 제목이 먼저 자리를 잡고, 남는 폭 안에서 입구가 줄어든다
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(children: entries),
                  ),
                ),
              ),
              if (isPhone && entries.isNotEmpty) SizedBox(width: space.xs.w),
              ?badge,
            ],
          );
        },
      ),
    );
  }
}

/// 원본이 하나도 없을 때: 화면 한 장 빈 상태 공통 모양 (그림 > 제목 > 한 줄). 만들기는 아래 `+ 새로 만들기` 가 맡는다
class LibraryEmptyState extends StatelessWidget {
  const LibraryEmptyState({required this.bottomSpace});

  /// 아래 `+ 새로 만들기` 자리만큼 비운다 (가운데가 버튼에 가리지 않게)
  final double bottomSpace;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpace),
      child: ElumStateBody(
        child: ElumEmptyState(
          illustrationAsset: AppAssets.emptyStateNoRoutines,
          title: context.l10n.routineLibraryEmptyTitle,
          body: context.l10n.routineLibraryEmptyBody,
        ),
      ),
    );
  }
}

/// 가운데 아래 `+ 새로 만들기` (글자가 있는 둥근 버튼 — 무엇을 하는지 바로 보이게, 시안 1664:6876)
class CreateRoutineFab extends StatelessWidget {
  const CreateRoutineFab({
    required this.isBusy,
    required this.onTap,
    this.isLoading = false,
    this.isArranging = false,
  });

  final bool isBusy;

  /// 이 버튼이 시작한 일(새 일과 크레딧 확인)을 기다리는 중
  final bool isLoading;
  final VoidCallback onTap;

  /// 정리 상태면 `+ 새로 만들기` 대신 `완료`가 된다 (#837)
  final bool isArranging;

  /// 버튼 높이 · 아래 여백 · 자리: 이야기 `+ 올리기` 와 같은 알약 (#964)
  static const height = ElumFloatingPillButton.height;
  static const scrollBottomSpace = ElumFloatingPillButton.scrollBottomSpace;
  static const FloatingActionButtonLocation location =
      ElumFloatingPillButton.location;

  @override
  Widget build(BuildContext context) {
    return ElumFloatingPillButton(
      label: isArranging
          ? context.l10n.libraryArrangeDone
          : context.l10n.routineLibraryCreate,
      // 동작 중에는 눌리지 않음. 스피너는 만들기 확인 중일 때만 (다른 동작의 바쁨 표시는 목록 위)
      onTap: isBusy ? null : onTap,
      leading: isLoading
          ? ElumSpinner(size: ElumFloatingPillButton.iconSize.w, color: context.colors.buttonEnabledText)
          : isArranging
          ? null
          : const ElumFloatingPillPlusIcon(),
    );
  }
}
