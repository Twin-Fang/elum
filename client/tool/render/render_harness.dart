// 화면 렌더 도구 공통: 글꼴 싣기 > 실제 앱(라우터·화면)을 데모 데이터로 띄우기 > PNG · 배치 문제 수집
// 로그인·서버·기기 없이 `flutter test` 러너로 돌림 (앱 번들 밖)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:elum/app.dart';
import 'package:elum/app/dio_provider.dart';
import 'package:elum/core/state/provider_retry.dart';
import 'package:elum/core/storage/in_memory_storage.dart';
import 'package:elum/core/storage/local_storage.dart';
import 'package:elum/core/storage/token_store.dart';
import 'package:elum/features/ads/application/ad_gate.dart';
import 'package:elum/features/guardian/domain/guide_tip.dart';
import 'package:elum/features/notification/data/push_messaging_client.dart';
import 'package:elum/features/notification/domain/push_message.dart';
import 'package:elum/features/notification/domain/push_permission_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:yaml/yaml.dart';

import '../preview/fake_dio.dart';

/// 결과 폴더 (환경변수 RENDER_OUT)
final renderOutput = Directory(Platform.environment['RENDER_OUT'] ?? '/tmp/elum_render');

/// pubspec 글꼴 + CJK 대체 글꼴(일본어·중국어 두부 방지)
Future<void> loadRenderFonts() async {
  final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
  for (final family in (pubspec['flutter'] as YamlMap)['fonts'] as YamlList) {
    final loader = FontLoader(family['family'] as String);
    for (final font in family['fonts'] as YamlList) {
      loader.addFont(Future.value(ByteData.sublistView(File(font['asset'] as String).readAsBytesSync())));
    }
    await loader.load();
  }
  // 한자·가나까지 든 시스템 글꼴 하나
  final cjk = File('/System/Library/Fonts/Supplemental/Arial Unicode.ttf');
  if (cjk.existsSync()) {
    final loader = FontLoader('RenderCJK')..addFont(Future.value(ByteData.sublistView(cjk.readAsBytesSync())));
    await loader.load();
  }
}

/// 배치 문제 한 건
typedef LayoutIssue = ({String screen, String kind, String text});

/// 넘침 오류 모음 (화면 이름은 [currentScreen])
final renderOverflows = <LayoutIssue>[];
String currentScreen = '';

/// 넘침만 기록, 플러그인 없음 같은 러너 한계 오류는 무시 (pumpElumApp 이 설치 · 테스트 끝에 자동 복구)
void watchLayoutErrors(WidgetTester tester) {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.contains('overflowed')) {
      renderOverflows.add((screen: currentScreen, kind: '넘침', text: message.split('\n').first));
    }
  };
  addTearDown(() => FlutterError.onError = original);
}

/// 푸시 없이 뜨는 가짜 알림 클라이언트
class _NoPush implements PushMessagingClient {
  @override
  Future<String?> getToken() async => null;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Future<void> deleteToken() async {}
  @override
  Future<PushPermissionStatus> permissionStatus() async => PushPermissionStatus.granted;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Stream<PushMessage> get onForegroundMessage => const Stream.empty();
  @override
  Stream<PushMessage> get onMessageOpenedApp => const Stream.empty();
  @override
  Future<PushMessage?> getInitialMessage() async => null;
  @override
  Future<void> disableSystemForegroundPresentation() async {}
}

/// 로그인한 보호자 상태로 앱 띄우기 > 경로 이동
Future<void> pumpElumApp(
  WidgetTester tester, {
  required String route,
  required Locale locale,
  List<Override> overrides = const [],
  double width = 393,
  double height = 852,
  double textScale = 1,
  Map<String, Object?> routes = const {},
}) async {
  watchLayoutErrors(tester);
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(width * 2, height * 2);
  tester.platformDispatcher.localeTestValue = locale;
  tester.platformDispatcher.localesTestValue = [locale];
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  final storage = InMemoryStorage(onboardingCompleted: true, nickname: '하늘', character: 'cat', pin: '1234');
  await storage.setSelectedRole('guardian');
  await storage.setDismissedGuideTipSlugs([for (final tip in GuideTip.values) tip.slug]);
  await storage.setPushPermissionIntroSeen(true);
  await storage.setHomeCoachSeen(true);
  await tester.pumpWidget(
    RepaintBoundary(
      key: const ValueKey('render-root'),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontFamilyFallback: ['RenderCJK']),
        child: ProviderScope(
          retry: elumProviderRetry,
          overrides: [
            localStorageProvider.overrideWithValue(storage),
            adsEnabledProvider.overrideWithValue(false),
            pushMessagingClientProvider.overrideWithValue(_NoPush()),
            tokenStoreProvider.overrideWithValue(InMemoryTokenStore(accessToken: 'preview', refreshToken: 'preview')),
            dioProvider.overrideWithValue(Dio(BaseOptions(baseUrl: 'https://preview.local'))..httpClientAdapter = FakeAdapter(routes)),
            ...overrides,
          ],
          child: const ElumApp(),
        ),
      ),
    ),
  );
  await settle(tester);
  GoRouter.of(tester.element(find.byType(Navigator).first)).go(route);
  await settle(tester);
}

/// 끝나지 않는 반복 연출이 있어 pumpAndSettle 대신 정해진 시간만큼 프레임 진행
Future<void> settle(WidgetTester tester) async {
  for (var frame = 0; frame < 30; frame++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 화면 그림 파일 저장
Future<void> savePng(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('render-root')));
  await tester.runAsync(() async {
    // 그림 에셋 해독 대기
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    renderOutput.createSync(recursive: true);
    File('${renderOutput.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

/// 조작 글자(버튼·칩·탭) 줄 수 증가 · 말줄임 수집
List<LayoutIssue> collectTextIssues(WidgetTester tester, String screen) {
  final issues = <LayoutIssue>[];
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject;
    if (paragraph is! RenderParagraph || !paragraph.attached || paragraph.size.isEmpty) continue;
    final text = paragraph.text.toPlainText();
    if (text.trim().isEmpty) continue;
    var owner = '';
    element.visitAncestorElements((ancestor) {
      final type = ancestor.widget.runtimeType.toString();
      if (RegExp(r'Button|Chip|Tab|Badge|Pill|Segment|NavigationBar|Toggle').hasMatch(type)) {
        owner = type;
        return false;
      }
      return true;
    });
    if (paragraph.didExceedMaxLines) issues.add((screen: screen, kind: '말줄임', text: text));
    // 줄 수: 글꼴이 섞여 상자 높이가 달라도 세로 가운데가 반 줄 이상 벌어져야 다른 줄
    final boxes = paragraph.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length));
    final centers = boxes.map((box) => (box.top + box.bottom) / 2).toList()..sort();
    var lines = centers.isEmpty ? 0 : 1;
    for (var i = 1; i < centers.length; i++) {
      if (centers[i] - centers[i - 1] > (boxes.first.bottom - boxes.first.top) / 2) lines++;
    }
    if (owner.isNotEmpty && lines > 1) issues.add((screen: screen, kind: '$owner $lines줄', text: text));
  }
  return issues;
}
