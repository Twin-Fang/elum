// 주간 리포트 렌더: Pro 리포트 · 첫 주 · 빈 주 · Free · 내보낸 A4 한 장
// 실행: RENDER_OUT=<폴더> [RENDER_LANG=ko] flutter test tool/render/render_weekly_report.dart
import 'dart:io';

import 'package:elum/core/router/routes.dart';
import 'package:elum/features/guardian/application/weekly_report_providers.dart';
import 'package:elum/features/guardian/domain/weekly_report.dart';
import 'package:elum/features/guardian/presentation/weekly_report/weekly_report_share_page.dart';
import 'package:elum/features/member/application/plan_access.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'render_harness.dart';
import 'weekly_report_samples.dart';

void main() {
  setUpAll(loadRenderFonts);
  final language = Platform.environment['RENDER_LANG'] ?? 'ko';
  final scale = double.parse(Platform.environment['RENDER_SCALE'] ?? '1');
  final cases = <String, (PlanAccess, WeeklyReport)>{
    'pro': (PlanAccess.pro, sampleReport(language)),
    'firstweek': (PlanAccess.pro, sampleReport(language, firstWeek: true)),
    'empty': (PlanAccess.pro, sampleReport(language, empty: true)),
    'free': (PlanAccess.free, sampleReport(language)),
    'freesell': (PlanAccess.free.withCanPurchasePro(true), sampleReport(language)),
  };
  for (final entry in cases.entries) {
    testWidgets('weekly ${entry.key}', (tester) async {
      await pumpElumApp(
        tester,
        route: Routes.guardianWeeklyReport,
        locale: Locale(language),
        height: entry.key == 'pro' || entry.key == 'firstweek' ? 1700 * scale : 852,
        textScale: scale,
        overrides: [
          planAccessProvider.overrideWithValue(entry.value.$1),
          weeklyReportProvider.overrideWith((ref, week) async => entry.value.$2),
        ],
      );
      await savePng(tester, 'weekly_${entry.key}_$language');
    });
  }
  testWidgets('weekly share page', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(595 * 2, 842 * 2);
    await pumpElumApp(tester, route: Routes.guardianWeeklyReport, locale: Locale(language), width: 595, height: 842,
        overrides: [planAccessProvider.overrideWithValue(PlanAccess.pro), weeklyReportProvider.overrideWith((ref, week) async => sampleReport(language))]);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.push(PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => Material(child: WeeklyReportSharePage(report: sampleReport(language), elumiName: '하늘', hasWatermark: false)),
    ));
    await settle(tester);
    await savePng(tester, 'weekly_share_$language');
  });
}
