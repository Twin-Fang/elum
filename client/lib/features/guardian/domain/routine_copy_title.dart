/// 복사본 이름: `{원래 이름} (2)` 부터 목록에 없는 첫 번호 (같은 이름 두 줄로 헷갈리지 않게, #1536)
/// 글자 수 상한을 넘으면 원래 이름 끝을 줄여 번호 자리를 남김. 이미 `(n)` 이 붙은 이름은 그 번호를 이어 셈
String nextRoutineCopyTitle(String title, Iterable<String> existingTitles, {required int maxLength}) {
  final existing = {for (final existingTitle in existingTitles) existingTitle.trim()};
  final trimmed = title.trim();
  // 끝의 ` (n)` 은 떼고 셈 (복사본을 또 복사해도 `이름 (2) (2)` 가 되지 않게)
  final numbered = _trailingNumberPattern.firstMatch(trimmed);
  final base = numbered == null ? trimmed : trimmed.substring(0, numbered.start);
  for (var copyNumber = _firstCopyNumber; ; copyNumber++) {
    final suffix = ' ($copyNumber)';
    final room = maxLength - suffix.length;
    final shortenedBase = base.length > room ? base.substring(0, room < 0 ? 0 : room).trimRight() : base;
    final candidate = '$shortenedBase$suffix';
    if (!existing.contains(candidate)) return candidate;
  }
}

/// 복사본 첫 번호 (원래 일과가 1번)
const _firstCopyNumber = 2;

/// 이름 끝 ` (숫자)` (예: `아침 준비 (3)`)
final _trailingNumberPattern = RegExp(r'\s\((\d+)\)$');
