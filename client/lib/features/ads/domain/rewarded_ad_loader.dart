/// 보상형 광고 한 번이 어떻게 끝났나.
enum RewardedAdEnd {
  /// 끝까지 봐서 SDK 가 보상을 인정했다. **지급은 아니다** — 지급은 서버 SSV 가 정한다.
  earned,

  /// 보다가 닫았다. 보상 없음.
  dismissed,

  /// 광고 없음(no fill)·오프라인·SDK 오류·시간 초과·표시 실패.
  loadFailed,
}

/// 보상형 광고를 불러와 보여 준다. 테스트는 이것을 가짜로 바꿔 SDK 를 띄우지 않는다.
abstract interface class RewardedAdLoader {
  /// 광고 단위가 있는가. 릴리스인데 `.env` 가 비어 있으면 false — 버튼 자체를 숨긴다.
  bool get isConfigured;

  /// 광고 미리 불러 두기 > 준비됐으면 true (이미 불러 둔 것 · 불러오는 중이면 그것을 기다림)
  /// **예외를 던지지 않는다** — 실패 · 단위 없음은 false
  Future<bool> preload();

  /// [nonce] 를 SSV customData 로 실어 광고를 보여 주고 끝날 때까지 기다린다.
  /// **예외를 던지지 않는다** — 실패는 [RewardedAdEnd.loadFailed] 다.
  Future<RewardedAdEnd> showFor(String nonce);
}
