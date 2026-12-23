import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/ump_consent.dart';

/// 광고 개인정보 옵션: 진입점 필요 여부(EEA 등 대상 지역), 동의 양식 다시 열기 (#1727)
/// 휴대폰이 아니면 false
final isAdPrivacyOptionsRequiredProvider = FutureProvider<bool>(
  (ref) async =>
      (Platform.isAndroid || Platform.isIOS) &&
      await UmpConsent.isPrivacyOptionsRequired(),
);

/// 동의를 다시 고르는 양식 열기
Future<void> showAdPrivacyOptions() => UmpConsent.showPrivacyOptions();
