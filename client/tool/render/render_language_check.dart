// 언어·폭·글자 크기 배치 검사: 주요 화면 > 넘침 · 조작 글자 줄 수 증가 · 말줄임 표 (ko 기준으로 늘어난 것)
// 실행: RENDER_OUT=<폴더> [RENDER_SHOTS=1] [RENDER_SCREENS=home,me] flutter test tool/render/render_language_check.dart
import 'dart:io';

import 'package:elum/core/router/routes.dart';
import 'package:elum/features/guardian/application/routine_providers.dart';
import 'package:elum/features/member/application/member_providers.dart';
import 'package:elum/features/member/domain/member.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../preview/preview_demo_data.dart';
import 'render_harness.dart';

const screens = <String, String>{
  'home': Routes.guardian,
  'manage': Routes.guardianManage,
  'talk': Routes.guardianTalk,
  'me': Routes.guardianMyInfo,
  'settings': Routes.guardianSettings,
  'notifications': Routes.guardianNotifications,
  'noticeSettings': '/guardian/settings/notifications',
  'guides': Routes.guardianGuides,
  'aboutElum': Routes.guardianAboutElum,
  'weeklyPlan': Routes.guardianWeeklyPlan,
  'weeklyReport': Routes.guardianWeeklyReport,
  'feedback': Routes.guardianFeedback,
  'terms': Routes.guardianTerms,
  'people': Routes.guardianPeople,
  'linkStatus': Routes.guardianLinkStatus,
  'routineInput': Routes.routineInput,
  'myCredit': Routes.guardianMyCredit,
  'login': Routes.login,
  'consent': Routes.consent,
  'role': Routes.roleSelect,
  'obAba': Routes.onboardingAbaIntro,
  'obName': Routes.onboardingName,
  'obCategories': Routes.onboardingExampleCategories,
  'obCharacter': Routes.onboardingCharacter,
  'obStyle': Routes.onboardingImageStyle,
  'obPin': Routes.onboardingPin,
  'obLink': Routes.onboardingLinkDevice,
};

/// (폭, 높이, 글자 배율)
const sizes = {'360': (360.0, 780.0, 1.0), 'large': (393.0, 852.0, 1.3)};

void main() {
  setUpAll(loadRenderFonts);
  final found = <String, Set<String>>{};
  final wantsShots = Platform.environment['RENDER_SHOTS'] == '1';
  final languages = (Platform.environment['RENDER_LANGS'] ?? 'ko,en,ja,zh,es').split(',');
  final onlyScreens = (Platform.environment['RENDER_SCREENS'] ?? '').split(',').where((s) => s.isNotEmpty).toSet();
  for (final language in languages) {
    for (final size in sizes.entries) {
      for (final screen in screens.entries.where((entry) => onlyScreens.isEmpty || onlyScreens.contains(entry.key))) {
        testWidgets('$language ${size.key} ${screen.key}', (tester) async {
          final demo = toPreviewDemoData(language);
          renderOverflows.clear();
          currentScreen = screen.key;
          final (width, height, scale) = size.value;
          await pumpElumApp(
            tester,
            route: screen.value,
            locale: Locale(language),
            width: width,
            height: height,
            textScale: scale,
            overrides: [
              myRoutinesProvider.overrideWith((ref) async => demo.routines),
              todayRoutinesProvider.overrideWith((ref) async => demo.routines),
              pastRoutinesProvider.overrideWith((ref) async => const []),
              memberProvider.overrideWith((ref) async => Member(nickname: demo.nickname, totalStars: 15)),
            ],
          );
          final issues = [...renderOverflows, ...collectTextIssues(tester, screen.key)];
          for (final issue in issues) {
            found.putIfAbsent('$language|${size.key}|${screen.key}', () => {}).add('${issue.kind}: ${issue.text.replaceAll('\n', ' ')}');
          }
          if (wantsShots) await savePng(tester, '${language}_${size.key}_${screen.key}');
        });
      }
    }
  }
  tearDownAll(() {
    // ko 에서 같은 화면·크기에 이미 있던 종류는 제외 (번역 때문에 늘어난 것만)
    final rows = <String>[];
    for (final entry in found.entries) {
      final parts = entry.key.split('|');
      final baseline = found['ko|${parts[1]}|${parts[2]}'] ?? const <String>{};
      final baselineKinds = <String, int>{};
      for (final issue in baseline) {
        baselineKinds.update(issue.split(':').first, (v) => v + 1, ifAbsent: () => 1);
      }
      for (final issue in entry.value) {
        final kind = issue.split(':').first;
        if (parts[0] != 'ko' && (baselineKinds[kind] ?? 0) > 0) {
          baselineKinds[kind] = baselineKinds[kind]! - 1;
          continue;
        }
        rows.add('| ${parts[2]} | ${parts[0]} | ${parts[1]} | ${issue.replaceAll('|', '/')} |');
      }
    }
    rows.sort();
    renderOutput.createSync(recursive: true);
    File('${renderOutput.path}/language_check.md').writeAsStringSync('| 화면 | 언어 | 크기 | 문제 |\n|---|---|---|---|\n${rows.join('\n')}\n');
  });
}
