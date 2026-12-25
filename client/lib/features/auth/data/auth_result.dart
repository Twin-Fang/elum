import '../../../core/network/app_failure.dart';

/// 로그인 결과. 화면이 다음 목적지를 정하는 데 쓴다.
enum AuthOutcome {
  /// 약관 동의를 받지 않은 계정 — 동의 화면부터.
  ///
  /// 동의 없이는 서비스를 쓸 수 없으므로 아이 정보를 입력받기 전에 먼저 받는다.
  /// 온보딩을 다 하고 나서 동의를 거부하면 입력한 것이 전부 버려진다.
  consentRequired,

  /// 동의는 마쳤고 아이 정보가 없는 계정 — 온보딩을 진행한다
  onboarding,

  /// 전부 마친 계정 — 보호자 홈으로 바로 간다
  home,

  /// 사용자가 제공자 화면을 닫았다. **오류가 아니다.**
  /// 스스로 닫은 것에 에러를 띄우면 뭘 잘못한 줄 안다
  cancelled,

  /// 같은 이메일이 이미 다른 방법으로 가입돼 있다
  emailConflict,

  /// 암호 찾기에서 쓰던 계정과 다른 계정으로 로그인 (암호·로그인 상태 유지)
  otherAccount,

  /// 인증 실패 — 화면에 에러 코드와 함께 재시도를 안내한다.
  ///
  /// **갈래를 나눠 둔 이유는 제보를 받았을 때 어디서 터졌는지 가리기 위해서다.**
  /// 사용자에게는 넷 다 "로그인하지 못했어요"로 같지만, 붙는 코드가 달라
  /// 스크린샷 한 장으로 원인을 좁힐 수 있다. 특히 [failedSdk]는 스토어로 받은
  /// 빌드에서만 나기 쉽다 — Play 가 앱을 다시 서명하므로 앱 서명 키의
  /// SHA-1·키해시를 제공자에 등록하지 않으면 그 빌드에서만 깨진다.
  ///
  /// 소셜 SDK 자체가 실패했다 (`E-AUTH-SDK`).
  failedSdk,

  /// 서버가 응답은 줬는데 토큰이 비어 있다 (`E-AUTH-TOKEN`).
  failedToken,

  /// 토큰 교환 API 가 오프라인도 409 도 아닌 오류를 냈다 (`E-AUTH-API`).
  failedApi,

  /// 위 어느 것도 아닌 예외 (`E-AUTH`).
  failed,

  /// 서버에 닿지 못했다 (DNS·연결 실패·타임아웃).
  ///
  /// [failed]와 나눠둔 이유는 보여줄 문구가 다르기 때문이다. 네트워크가 끊긴 건데
  /// "다시 로그인해 주세요"라고 하면 사용자는 로그인만 계속 누르게 된다
  offline,
}

/// 로그인 한 번의 결과 — 갈래와 **그 실패가 무엇이었는지**를 함께 돌려준다.
///
/// **실패는 그 호출의 결과지 저장소의 상태가 아니다** — 저장소 필드에 담아 두면
/// 요청이 겹칠 때 엉뚱한 실패를 보여줄 수 있어 결과에 실어 돌려준다.
class AuthResult {
  const AuthResult(this.outcome, {this.failure});

  final AuthOutcome outcome;

  /// 실패했을 때 서버·네트워크가 알려준 것. 성공이면 null.
  ///
  /// 화면은 이것을 [AppFailure.messageOr] 에 넘겨 **서버 문구를 그대로** 띄운다.
  final AppFailure? failure;
}

/// 서버에 닿지 못한 실패인가. 응답 자체를 못 받은 경우가 여기에 해당한다.
bool isOfflineFailure(AppFailure f) =>
    f.fault == NetworkFault.offline ||
    f.fault == NetworkFault.timeout ||
    f.fault == NetworkFault.badCertificate;
