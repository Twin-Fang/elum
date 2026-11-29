import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/content_locale.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/text/keep_words.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_pressable.dart';
import '../../../../core/widgets/elum_check_circle.dart';
import '../../../../shared/models/routine.dart';
import '../../application/library_talk_import_state.dart';
import '../../application/routine_schedule_controller.dart';
import 'card_image.dart';
import 'routine_schedule_labels.dart';

/// 일과관리 격자 한 칸: 첫 카드 그림 + 이름 + (반복이 켜져 있으면) 반복 한 줄 + 오늘 보냈으면 ✓ (#805)
///
/// 누르면 상세, 길게 누르면 빠른 메뉴. 휴대폰 바탕화면 앱 아이콘처럼 보이게 둔다.
/// 이야기에서 가져온 일과는 그림 왼쪽 아래 `이야기에서` 알약, 아직 안 열어 봤으면 민트 테두리 + `새 일과` 칩 (민트 = 안 읽음).
class LibraryRoutineTile extends ConsumerWidget {
  const LibraryRoutineTile({
    super.key,
    required this.routine,
    required this.isSentToday,
    required this.onTap,
    this.onLongPress,
  });

  final Routine routine;

  /// 오늘 이룸이에게 이미 보냈는가 (오른쪽 아래 ✓)
  final bool isSentToday;
  final VoidCallback onTap;

  /// null 이면 길게 누르기를 바깥(끌기)에 맡긴다 (#807)
  final VoidCallback? onLongPress;

  /// 그림 칸 한 변 · 모서리 · ✓ 배지 한 변 (시안 1664:6876)
  static const iconSize = 68.0;
  static const iconRadius = 16.0;
  static const badgeSize = 22.0;

  /// 안 열어 본 가져온 일과의 테두리 두께
  static const _newOutlineWidth = 2.0;

  /// 이름 > 반복 한 줄 간격
  static const _titleToScheduleGap = 2.0;

  /// 반복 한 줄 글자 (작은 칩 글자와 같은 10)
  static TextStyle scheduleLineStyleOf(BuildContext context) => context.typo.libraryNewChipLabel;

  /// 반복 한 줄이 차지하는 높이 (간격 포함, 글자 배율 반영) · 격자 칸 높이 계산용
  static double scheduleLineHeightOf(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: 'A', style: scheduleLineStyleOf(context)),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final measured = painter.height;
    painter.dispose();
    return _titleToScheduleGap.h + measured;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final space = context.space;
    final l10n = context.l10n;
    final isFromTalk = routine.talkPostId != null;
    final isNew =
        isFromTalk &&
        !ref.watch(talkImportedSeenRoutineIdsProvider).contains(routine.id);
    // 켜진 반복만 한 줄 (멈춘 반복은 상세 시트에서 안내)
    final schedule = ref.watch(routineScheduleOfProvider(routine.id));
    final scheduleSummary = schedule == null || schedule.isPaused
        ? null
        : routineScheduleSummaryLabel(context, schedule);
    final label = [
      routine.displayTitle,
      ?scheduleSummary,
      if (isFromTalk) l10n.routineLibraryFromTalk,
      if (isNew) l10n.routineLibraryNewBadge,
      if (isSentToday) l10n.routineLibrarySentBadge,
    ].join(', ');

    return Semantics(
      label: label,
      hint: l10n.routineLibraryTileHint,
      button: true,
      excludeSemantics: true,
      child: AppPressable(
        onTap: onTap,
        onLongPress: onLongPress,
        scaleDown: AppPressable.scaleIcon,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // 정사각형 — 가로세로 모두 .w
                // 테두리는 그림 위에 덧그린다 — 감싸면 두께만큼 그림이 밀린다
                Container(
                  foregroundDecoration: isNew
                      ? BoxDecoration(
                          borderRadius: BorderRadius.circular(iconRadius.w),
                          border: Border.all(
                            color: colors.libraryNewOutline,
                            width: _newOutlineWidth.w,
                          ),
                        )
                      : null,
                  child: RoutineThumbnailBox(
                    routine: routine,
                    size: iconSize,
                    radius: iconRadius,
                  ),
                ),
                if (isNew)
                  Positioned(
                    top: -space.xs.h / 2,
                    right: -space.xs.w / 2,
                    child: _TileBadge(
                      label: l10n.routineLibraryNewBadge,
                      color: colors.checkDone,
                    ),
                  ),
                // 이름 아래 줄로 두면 이름이 한 줄로 잘리고 글자가 붙어 보인다 (#1298)
                if (isFromTalk)
                  Positioned(
                    left: -space.xs.w / 2,
                    bottom: -space.xs.h / 2,
                    child: _TileBadge(
                      label: l10n.routineLibraryFromTalk,
                      color: colors.textSecondary,
                    ),
                  ),
                if (isSentToday)
                  Positioned(
                    right: -space.xs.w / 2,
                    bottom: -space.xs.w / 2,
                    child: LibrarySentBadge(size: badgeSize.w),
                  ),
              ],
            ),
            SizedBox(height: space.xs.h),
            // 이름은 두 줄까지 (넘치면 …), 낱말 단위로 줄바꿈 (큰 글자에서 `등교 준 / 비` 로 꺾이지 않게, 일과 언어 기준, #1169)
            ContentLocale(
              language: routine.language,
              child: Text(
                keepWords(
                  routine.displayTitle,
                  locale: contentLocaleOf(routine.language),
                ),
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: context.typo.libraryTileLabel.copyWith(
                  color: colors.libraryTileLabel,
                ),
              ),
            ),
            if (scheduleSummary != null) ...[
              SizedBox(height: _titleToScheduleGap.h),
              Text(
                scheduleSummary,
                maxLines: 1,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: scheduleLineStyleOf(context).copyWith(color: colors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 그림 모서리 알약: `새 일과`(민트, 시안 1931:6929) · `이야기에서`(회색). 흰 글자 10
class _TileBadge extends StatelessWidget {
  const _TileBadge({required this.label, required this.color});

  final String label;
  final Color color;

  static const _paddingH = 6.0;
  static const _paddingV = 4.0;
  static const _radius = 10.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: _paddingH.w,
        vertical: _paddingV.h,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(_radius.r),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.typo.libraryNewChipLabel.copyWith(color: colors.surface),
      ),
    );
  }
}

/// 둥근 정사각형 칸에 담은 일과 첫 카드 그림 (일과관리 격자, 묶음 시트 줄, 홈 일과 줄 공통)
/// 크기·모서리는 시안 값 그대로 받아 폭 배율(.w)로 맞춤
class RoutineThumbnailBox extends StatelessWidget {
  const RoutineThumbnailBox({
    super.key,
    required this.routine,
    required this.size,
    required this.radius,
  });

  final Routine routine;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // 정사각형 — 가로세로 모두 .w
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius.w),
      child: SizedBox.square(
        dimension: size.w,
        child: LibraryRoutineThumbnail(routine: routine),
      ),
    );
  }
}

/// 일과 첫 카드 그림. 카드가 없거나 그림이 없으면 기본 그림 칸 (격자 칸 · 폴더 미리보기 · 묶음 목록 · 홈 일과 줄 공통)
class LibraryRoutineThumbnail extends StatelessWidget {
  const LibraryRoutineThumbnail({super.key, required this.routine});

  final Routine routine;

  @override
  Widget build(BuildContext context) {
    final steps = routine.steps;
    if (steps.isEmpty) return const _NoPictureThumbnail();
    final first = steps.first;
    return CardImage(
      routineId: routine.id,
      stepId: first.id,
      imagePath: first.imagePath,
      pictogramId: first.pictogramId,
      exampleImageId: first.exampleImageId,
      pictogramLabel: first.title,
      emptyBuilder: (_) => const _NoPictureThumbnail(),
    );
  }
}

/// 그림 없는 일과 칸: 단계 줄 바탕색 + 가운데 그림 아이콘 (빈 칸으로 보이지 않게)
class _NoPictureThumbnail extends StatelessWidget {
  const _NoPictureThumbnail();

  /// 칸 대비 아이콘 비율
  static const _iconFraction = 0.4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.editChipBg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = constraints.biggest.shortestSide * _iconFraction;
          return Center(
            child: SvgPicture.asset(
              AppAssets.iconPicture,
              width: iconSize,
              height: iconSize,
              excludeFromSemantics: true,
              colorFilter: ColorFilter.mode(colors.rewardEmptyLabel, BlendMode.srcIn),
            ),
          );
        },
      ),
    );
  }
}

/// 오늘 보냄 ✓ (민트 원 + 흰 체크, 바탕색 테두리로 그림과 떨어뜨린다)
class LibrarySentBadge extends StatelessWidget {
  const LibrarySentBadge({super.key, required this.size});

  final double size;

  /// 원 안 체크 비율 (시안 원 20 안 10.91×8.13, `ElumCheckCircle` 과 같다)
  static const _markWidthRatio = 10.91 / 20;
  static const _markHeightRatio = 8.13 / 20;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      // 원 바탕은 앱 체크와 같은 입체 민트, 바탕색 테두리로 그림과 떨어뜨림
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.background, width: 2),
      ),
      decoration: ElumCheckCircle.checkedDecoration(colors, size),
      // 앱 체크와 같은 에셋 (`ElumCheckCircle` 원 안 비율)
      child: Center(
        child: SvgPicture.asset(
          AppAssets.iconCheckMark,
          width: size * _markWidthRatio,
          height: size * _markHeightRatio,
          excludeFromSemantics: true,
          colorFilter: ColorFilter.mode(colors.surface, BlendMode.srcIn),
        ),
      ),
    );
  }
}
