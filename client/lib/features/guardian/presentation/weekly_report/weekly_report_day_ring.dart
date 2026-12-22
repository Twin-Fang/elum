import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/date_labels.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_animated_fraction.dart';
import '../../domain/weekly_report.dart';
import 'weekly_report_donut_painter.dart';

/// 하루 고리: 끝낸 비율만큼 참 (다 끝낸 날은 체크) > 요일 > `끝낸/보낸`
class WeeklyReportDayRing extends StatelessWidget {
  const WeeklyReportDayRing({super.key, required this.day, required this.index, required this.isToday, this.isPrint = false});

  /// 종이에 구울 때: 기기 배율·움직임 없이 고정 크기
  final bool isPrint;

  final WeeklyReportDay day;

  /// 요일 순번 (왼쪽부터 차례로 참)
  final int index;
  final bool isToday;

  static const _size = 34.0;
  static const _stroke = 4.0;
  static const _checkSize = 14.0;
  static const _ringToLabel = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final weekday = l10n.weekdayShortOf(day.date);
    final hasSent = day.sentCount > 0;
    final isAllDone = hasSent && day.completedCount >= day.sentCount;
    final size = isPrint ? _size : _size.w;
    final ratio = day.completionRatio.clamp(0.0, 1.0);
    final checkMark = isAllDone
        ? Center(
            child: SvgPicture.asset(
              AppAssets.iconCheckMark,
              width: isPrint ? _checkSize : _checkSize.w,
              height: isPrint ? _checkSize : _checkSize.w,
              colorFilter: ColorFilter.mode(colors.routineRingProgress, BlendMode.srcIn),
            ),
          )
        : null;
    CustomPaint ringAt(double fraction) => CustomPaint(
      painter: WeeklyReportDonutPainter(
        progress: fraction,
        trackColor: colors.routineTileBg,
        fillColor: colors.routineRingProgress,
        strokeWidth: isPrint ? _stroke : _stroke.w,
      ),
      child: checkMark,
    );
    final caption = isPrint ? context.typo.printFooter : context.typo.creditCaption;
    return Semantics(
      container: true,
      label: hasSent
          ? l10n.weeklyReportDayBarSemantics(weekday, day.sentCount, day.completedCount)
          : l10n.weeklyReportDayBarEmptySemantics(weekday),
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              width: size,
              height: size,
              child: isPrint
                  ? ringAt(ratio)
                  : AppAnimatedFraction(
                      value: ratio,
                      delay: AppMotion.staggerDelayOf(index),
                      builder: (context, fraction) => ringAt(fraction),
                    ),
            ),
            SizedBox(height: isPrint ? _ringToLabel : _ringToLabel.h),
            Text(
              weekday,
              maxLines: 1,
              // 굵기만 달리함 (글자 높이가 달라지면 오늘 칸만 어긋남)
              style: caption.copyWith(
                color: isToday ? colors.textPrimary : colors.textSecondary,
                fontWeight: isToday ? FontWeight.w800 : null,
              ),
            ),
            // 글자 배율이 커져도 칸 폭 안에 한 줄
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                hasSent ? l10n.weeklyReportDayCount(day.completedCount, day.sentCount) : l10n.weeklyReportDayNone,
                maxLines: 1,
                style: caption.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
