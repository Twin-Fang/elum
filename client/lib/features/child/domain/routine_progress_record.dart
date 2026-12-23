/// 일과 하나의 로컬 진행 기록: 아직 못 보낸 체크·해제([changes])만 서버 값보다 우선 (#1743)
///
/// Freezed를 쓰지 않는 이유: 필드 몇 개짜리 값 객체라 코드 생성이 더 비싸다.
class RoutineProgressRecord {
  const RoutineProgressRecord({
    this.completed = const {},
    this.rewarded = const {},
    this.changes,
  });

  /// 아직 서버에 못 보낸 카드별 체크(true)·해제(false)
  /// null 이면 이전 버전이 저장한 기록: [completed] 집합 전체가 기준
  final Map<String, bool>? changes;

  /// 완료로 표시한 카드 id. 해제하면 빠진다.
  final Set<String> completed;

  /// 보상을 이미 보여준 카드 id. **해제해도 남는다** — 재체크 때 또 축하하지 않는다.
  final Set<String> rewarded;

  RoutineProgressRecord copyWith({
    Set<String>? completed,
    Set<String>? rewarded,
    Map<String, bool>? changes,
  }) {
    return RoutineProgressRecord(
      completed: completed ?? this.completed,
      rewarded: rewarded ?? this.rewarded,
      changes: changes ?? this.changes,
    );
  }

  Map<String, dynamic> toJson() => {
    'completed': completed.toList(),
    'rewarded': rewarded.toList(),
    'changes': ?changes,
  };

  /// 저장소가 깨져 있어도 죽지 않는다 — 필드가 없으면 빈 집합.
  factory RoutineProgressRecord.fromJson(Map<String, dynamic> json) {
    return RoutineProgressRecord(
      completed: _stringSet(json['completed']),
      rewarded: _stringSet(json['rewarded']),
      changes: switch (json['changes']) {
        final Map<String, dynamic> map => {
          for (final entry in map.entries) entry.key: entry.value == true,
        },
        _ => null,
      },
    );
  }

  static Set<String> _stringSet(Object? value) => switch (value) {
    final List<dynamic> list => list.map((e) => e.toString()).toSet(),
    _ => const {},
  };
}
