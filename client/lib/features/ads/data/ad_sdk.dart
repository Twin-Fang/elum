import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ump_consent.dart';

/// 광고 SDK 설정·요청 — 띠·배너·보상형이 함께 쓴다.
///
/// 이룸이(당사자)에게는 나이 제한이 없어 어린이가 광고를 볼 수 있다고 본다 (#1736):
/// 모든 요청 비개인화, 전체이용가(G), 아동 대상 처리.
///
/// **처음 광고를 요청할 때 한 번만** 한다. 이룸이 전용 휴대폰은 보호자 화면을 열지
/// 않으므로 SDK 가 시작되지도 않는다. 실패하면 다음 요청에서 다시 시도할 수 있게
/// 캐시한 Future 를 비운다.
abstract final class AdSdk {
  static Future<void>? _init;

  /// 모든 광고 요청 (비개인화). 이룸이·보호자 정보는 넘기지 않는다
  static const request = AdRequest(nonPersonalizedAds: true);

  static Future<void> ensureInitialized() => _init ??= () async {
    try {
      // EEA 동의 전 광고 요청 금지. 앱 시작이 아니라 여기서 물어 이룸이 화면에는 양식이 뜨지 않음
      await UmpConsent.gather();
      if (!await UmpConsent.canRequestAds()) {
        throw StateError('ads not allowed without consent');
      }
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          // 보호자 화면이라도 어린 이룸이가 볼 수 있다: 전체이용가 + 아동 대상 처리
          maxAdContentRating: MaxAdContentRating.g,
          tagForChildDirectedTreatment: TagForChildDirectedTreatment.yes,
        ),
      );
      await MobileAds.instance.initialize();
    } catch (_) {
      _init = null;
      rethrow;
    }
  }();
}
