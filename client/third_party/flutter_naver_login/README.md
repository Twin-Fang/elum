# flutter_naver_login 2.1.1 (고친 사본)

원본: https://pub.dev/packages/flutter_naver_login/versions/2.1.1 (라이선스 `LICENSE`, 시험·예제·Gradle wrapper 는 뺌)

## 고친 곳

`ios/Classes/FlutterNaverLoginPlugin.swift` 한 파일. 로그인 중 앱이 백그라운드에 갔다 돌아오면
"Login cancelled by user" 를 보내고 결과 콜백을 버리던 알림 처리와 상태값을 뺌.
로그인 창 닫기·실패는 네이버 SDK 가 그대로 알려 줌.

## 없애는 때

Flutter 를 3.41 이상으로 올리면(https://github.com/Twin-Fang/elum/issues/1750) `flutter_naver_login` 2.2.0 으로 올리고
이 폴더와 `pubspec.yaml` 의 `dependency_overrides` 항목을 지움.
