import 'weekly_report.dart';
import 'weekly_report_insights.dart';

/// 리포트 첫 화면의 분위기: 많이 끝낸 주 / 보통 주 / 거의 못 한 주 / 지난주 기록이 없는 첫 주
enum WeeklyReportMood { great, steady, quiet, first }

/// 완료율 경계 (%): 이상이면 많이 끝낸 주 · 미만이면 거의 못 한 주
const weeklyReportGreatPercent = 80;
const weeklyReportQuietPercent = 40;

/// 잘 된 요일을 이름 대신 개수로 적기 시작하는 수
const weeklyReportBestDayCountFrom = 5;

/// 리포트 한 주에서 화면·저장물이 함께 쓰는 판단 (좋게 꾸미지 않고 있는 수만)
class WeeklyReportStory {
  WeeklyReportStory(this.report);

  final WeeklyReport report;

  WeeklyReportMood get mood {
    if (report.completionPercent < weeklyReportQuietPercent) return WeeklyReportMood.quiet;
    if (report.insights?.trend == null) return WeeklyReportMood.first;
    return report.completionPercent >= weeklyReportGreatPercent ? WeeklyReportMood.great : WeeklyReportMood.steady;
  }

  /// 지난주보다 줄었는가 (줄었으면 비교 줄과 추이 그래프를 두지 않음)
  bool get isDecreased {
    final trend = report.insights?.trend;
    return trend != null && trend.currentCompletedCount < trend.previousCompletedCount;
  }

  /// 비교 줄에 쓸 지난주 기록: 끝낸 것이 있고 줄지 않았을 때만
  WeeklyReportTrend? get comparison {
    final trend = report.insights?.trend;
    return isDecreased || trend == null || trend.currentCompletedCount == 0 ? null : trend;
  }

  /// 가장 많이 끝낸 일과 (끝낸 것이 없으면 null)
  WeeklyReportRoutine? get mostCompletedRoutine {
    WeeklyReportRoutine? best;
    for (final routine in report.routines) {
      if (routine.completedCount > (best?.completedCount ?? 0)) best = routine;
    }
    return best;
  }

  /// 보낸 일과를 다 끝낸 날 (월 > 일 순)
  List<WeeklyReportDay> get allDoneDays =>
      [for (final day in report.days) if (day.sentCount > 0 && day.completedCount >= day.sentCount) day];

  /// 보낸 일과가 있는 날 수 (`7일 중 5일` 의 분모)
  int get sentDayCount => report.days.where((day) => day.sentCount > 0).length;

  /// 가장 많이 끝낸 날 (다 끝낸 날이 없을 때 씀). 같은 수면 함께, 끝낸 것이 없으면 빈 목록
  List<WeeklyReportDay> get mostCompletedDays {
    var best = 0;
    for (final day in report.days) {
      if (day.completedCount > best) best = day.completedCount;
    }
    return best == 0 ? const [] : [for (final day in report.days) if (day.completedCount == best) day];
  }

  /// `다음 주에 해볼 것` 아래에 함께 적을 그 밖의 남은 카드
  List<WeeklyReportRemainingStep> get otherRemainingSteps {
    final stuck = report.insights?.stuck;
    return [
      for (final step in report.remainingSteps)
        if (stuck == null || step.routineTitle != stuck.routineTitle || step.stepTitle != stuck.stepTitle) step,
    ];
  }
}
