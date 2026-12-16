import '../../l10n/app_localizations.dart';

/// 이룸이 정보 `함께 돌보기` 줄까지 가는 길 안내: 내 정보 → 이룸이 정보 → 줄 이름 (#1634)
/// 화면 위치가 바뀌면 여기만 고침. 줄 이름은 화면이 쓰는 문구를 그대로 받음
String elumiCarePath(AppLocalizations l10n, String rowLabel) =>
    [l10n.guardianTabMe, l10n.elumiInfoTitle(l10n.commonElumiName), rowLabel].join(' → ');
