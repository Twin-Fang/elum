// 주간 리포트 견본 값 (렌더 도구 전용)
import 'package:elum/features/guardian/domain/weekly_report.dart';
import 'package:elum/features/guardian/domain/weekly_report_insights.dart';

/// 지난 주 견본: firstWeek 는 이틀만 기록, empty 는 보낸 일과 0
WeeklyReport sampleReport(String language, {bool firstWeek = false, bool empty = false}) {
  final monday = weekStartOf(DateTime.now().subtract(const Duration(days: 7)));
  final sent = empty ? <int>[0, 0, 0, 0, 0, 0, 0] : firstWeek ? [0, 0, 0, 0, 0, 1, 1] : [3, 3, 2, 3, 3, 1, 1];
  final done = empty ? <int>[0, 0, 0, 0, 0, 0, 0] : firstWeek ? [0, 0, 0, 0, 0, 1, 1] : [3, 2, 2, 3, 3, 0, 1];
  int sum(List<int> values) => values.fold(0, (a, b) => a + b);
  final total = sum(sent), completed = sum(done);
  final titles = switch (language) {
    'en' => ['Getting ready in the morning', 'Washing hands', 'Getting ready for bed', 'Put on socks'],
    'ja' => ['朝のしたく', '手を洗う', 'ねる準備', 'くつしたをはく'],
    'zh' => ['早上的准备', '洗手', '睡前准备', '穿袜子'],
    'es' => ['Prepararse por la mañana', 'Lavarse las manos', 'Prepararse para dormir', 'Ponerse los calcetines'],
    _ => ['아침 준비', '손 씻기', '잘 준비', '양말 신기'],
  };
  return WeeklyReport(
    weekStart: monday,
    weekEnd: monday.add(const Duration(days: 6)),
    isCurrentWeek: false,
    sentRoutineCount: total,
    completedRoutineCount: completed,
    completionPercent: total == 0 ? 0 : (completed * 100 / total).round(),
    starsEarned: completed * 4,
    rewardReachedCount: completed ~/ 3,
    longestCompletedDayStreak: firstWeek ? 2 : empty ? 0 : 5,
    days: [for (var i = 0; i < 7; i++) WeeklyReportDay(date: monday.add(Duration(days: i)), sentCount: sent[i], completedCount: done[i])],
    routines: empty ? const [] : [
      WeeklyReportRoutine(title: titles[0], sentCount: firstWeek ? 2 : 6, completedCount: firstWeek ? 2 : 6),
      if (!firstWeek) ...[
        WeeklyReportRoutine(title: titles[1], sentCount: 5, completedCount: 4),
        WeeklyReportRoutine(title: titles[2], sentCount: 5, completedCount: 3),
      ],
    ],
    remainingSteps: empty || firstWeek ? const [] : [
      WeeklyReportRemainingStep(routineTitle: titles[2], stepTitle: titles[3], remainingCount: 2),
    ],
    summary: empty || firstWeek ? null : WeeklyReportSummary(lines: switch (language) {
      'en' => ['Haneul finished the morning routine every time this week.', 'Bedtime had two cards left over.'],
      'ja' => ['ハヌルは今週、朝のしたくを毎回やりとげました。', 'ねる準備はカードが2枚残りました。'],
      'zh' => ['本周天空每次都完成了早上的准备。', '睡前准备还剩下两张卡片。'],
      'es' => ['Haneul terminó la rutina de la mañana todas las veces.', 'Al prepararse para dormir quedaron dos tarjetas.'],
      _ => ['이번 주 하늘이는 아침 준비를 매번 끝까지 했어요.', '잘 준비에서는 카드 2장이 남았어요.'],
    }),
    insights: empty ? null : WeeklyReportInsights(
      highlight: WeeklyReportHighlight(kind: WeeklyReportHighlightKind.everyTimeCompleted, routineTitle: titles[0], completedCount: firstWeek ? 2 : 6, streakDays: 0),
    ),
  );
}
