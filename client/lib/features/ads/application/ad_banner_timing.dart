/// 광고 띠 배너의 기다림·재시도 시간 (애니메이션이 아닌 시간)
abstract final class AdBannerTiming {
  /// 테마 전환 애니메이션 중간 색마다 다시 요청하지 않게 기다리는 시간
  static const colorSettleDelay = Duration(milliseconds: 500);

  /// 요청이 실패한 뒤 다시 시도하는 간격 (1차, 2차)
  static const retryDelays = [Duration(seconds: 30), Duration(seconds: 60)];
}
