import 'package:flutter/foundation.dart';

import '../../../core/l10n/current_l10n.dart';
import '../../../core/l10n/date_labels.dart';
import '../../../core/network/server_error_code.dart';
import 'credit_breakdown.dart';
import 'credit_period_unit.dart';

/// 진행 중인 생성 작업 한 건 — `inProgress[]`.
@immutable
class CreditJob {
  const CreditJob({required this.jobId, required this.kind, this.startedAt});

  final String jobId;

  /// `ROUTINE_CREATE` · `CARD_IMAGE` · `IMAGE_REGENERATE`
  final String kind;
  final DateTime? startedAt;
}

/// 이번 주 AI 크레딧 — 서버 `GET /api/credits/me`.
///
/// **모르는 값을 0 으로 채우지 않는다.** 잔액·지급량·초기화 시각이 빠지면
/// [FormatException] 을 던지고, 저장소가 실패로 바꿔 화면이 `다시 하기`를 띄운다.
/// 0 을 그리면 보호자는 크레딧을 다 썼다고 믿는다 (Review Focus 5).
///
/// 보조 값(보너스·사용·예약·단가·최대 카드 수)은 없으면 서버 기본값으로 읽는다 —
/// 그 값들이 틀려도 "남은 양" 이라는 핵심을 속이지는 않는다.
@immutable
class CreditSummary {
  const CreditSummary({
    required this.enabled,
    this.available = 0,
    this.weeklyGrant = 0,
    this.bonus = 0,
    this.used = 0,
    this.reserved = 0,
    this.periodStart,
    this.nextResetAt,
    this.routineTextCost = 1,
    this.cardImageCost = 1,
    this.imageRegenerateCost = 1,
    this.freeImageRegeneratesLeftToday = 0,
    this.freeImageRegenerateDailyCap = 0,
    this.maxCardsPerRoutine = defaultMaxCardsPerRoutine,
    this.inProgress = const [],
    this.canStartRoutine = true,
    this.canGenerateImage = true,
    this.periodUnit = CreditPeriodUnit.week,
    this.breakdown = const [],
  });

  /// 크레딧 정책이 꺼져 있다 — 설정 카드를 그리지 않고 홈도 막지 않는다.
  const CreditSummary.disabled() : this(enabled: false);

  final bool enabled;
  final int available;
  final int weeklyGrant;

  /// 주간이 아닌 유효 적립(관리자 보너스 등)의 남은 양.
  final int bonus;
  final int used;
  final int reserved;
  final DateTime? periodStart;
  final DateTime? nextResetAt;
  final int routineTextCost;
  final int cardImageCost;

  /// 카드 그림 다시 그리기 1장 단가 (무료 횟수가 남았으면 서버가 0 으로 예약)
  final int imageRegenerateCost;

  /// 오늘 남은 무료 다시 그리기 횟수 (Pro 권한, 하루 한도). 0 이면 [imageRegenerateCost] 만큼 듦
  final int freeImageRegeneratesLeftToday;

  /// 무료 다시 그리기 하루 한도 (서버 설정값, 요금제와 무관). 0 이면 모름 · 무료 없음
  final int freeImageRegenerateDailyCap;
  /// 일과 하나의 최대 카드 수 (서버가 안 보내면 서버 기본값과 같은 10)
  static const defaultMaxCardsPerRoutine = 10;
  final int maxCardsPerRoutine;
  final List<CreditJob> inProgress;
  final bool canStartRoutine;
  final bool canGenerateImage;

  /// 다시 채워지는 주기 (서버가 안 주면 주)
  final CreditPeriodUnit periodUnit;

  /// 종류별 줄 (서버가 안 주면 빈 목록 > [breakdownLines] 가 주기 한 줄로 채움)
  final List<CreditBreakdownLine> breakdown;

  factory CreditSummary.fromJson(Map<String, dynamic> json) {
    final enabled = json['enabled'];
    if (enabled is! bool) throw const FormatException('enabled 가 없다');
    // 꺼져 있으면 나머지는 볼 일이 없다 — 서버가 비워 보내도 된다.
    if (!enabled) return const CreditSummary.disabled();

    final costs = json['costs'];
    return CreditSummary(
      enabled: true,
      available: _requireInt(json, 'available'),
      weeklyGrant: _requireInt(json, 'weeklyGrant'),
      bonus: _optionalInt(json['bonus'], 0),
      used: _optionalInt(json['used'], 0),
      reserved: _optionalInt(json['reserved'], 0),
      periodStart: DateTime.tryParse(json['periodStart']?.toString() ?? ''),
      // 시간대가 있는 값을 먼저 쓰고 기기 시간대로 바꾼다. 시간대 없는 값만 오면
      // 그대로 읽는다(한국 기기에서는 맞고 해외에서만 어긋난다).
      nextResetAt:
          DateTime.tryParse(
            json['nextResetAtOffset']?.toString() ?? '',
          )?.toLocal() ??
          _requireDate(json, 'nextResetAt'),
      routineTextCost: _optionalInt(
        costs is Map ? costs['routineText'] : null,
        1,
      ),
      cardImageCost: _optionalInt(costs is Map ? costs['cardImage'] : null, 1),
      imageRegenerateCost: _optionalInt(
        costs is Map ? costs['imageRegenerate'] : null,
        1,
      ),
      freeImageRegeneratesLeftToday: _optionalInt(
        json['freeImageRegeneratesLeftToday'],
        0,
      ),
      freeImageRegenerateDailyCap: _optionalInt(json['freeImageRegenerateDailyCap'], 0),
      maxCardsPerRoutine: _optionalInt(json['maxCardsPerRoutine'], defaultMaxCardsPerRoutine),
      inProgress: switch (json['inProgress']) {
        final List<dynamic> list => [
          for (final item in list)
            if (item is Map && item['kind'] != null)
              CreditJob(
                jobId: item['jobId']?.toString() ?? '',
                kind: item['kind'].toString(),
                startedAt: DateTime.tryParse(
                  item['startedAt']?.toString() ?? '',
                ),
              ),
        ],
        _ => const [],
      },
      canStartRoutine: _requireBool(json, 'canStartRoutine'),
      canGenerateImage: json['canGenerateImage'] is bool
          ? json['canGenerateImage'] as bool
          : true,
      periodUnit: CreditPeriodUnit.fromWire(json['periodUnit']),
      breakdown: switch (json['breakdown']) {
        final List<dynamic> list => list.map(CreditBreakdownLine.tryParse).whereType<CreditBreakdownLine>().toList(),
        _ => const [],
      },
    );
  }

  bool get isExhausted => available <= 0;

  /// 화면이 그릴 종류별 줄: 서버 줄 중 남은 게 있는 것(주기는 0이어도 둠), 없으면 `available` + 주기 지급량으로 주기 한 줄
  List<CreditBreakdownLine> get breakdownLines {
    final lines = [
      for (final line in breakdown)
        if (line.remaining > 0 || line.kind == CreditKind.periodic) line,
    ];
    if (lines.isNotEmpty) return lines;
    return [CreditBreakdownLine(kind: CreditKind.periodic, remaining: available, granted: weeklyGrant, expiresAt: nextResetAt)];
  }

  /// 지금 일과를 만들고 있다 — 설정 카드에 한 줄로 알린다.
  bool get isGeneratingRoutine =>
      inProgress.any((job) => job.kind == 'ROUTINE_CREATE');

  /// 막대 길이. 분모는 화면 숫자(`N / 50`)와 같은 주간 지급량이다 — 보너스를 분모에
  /// 넣으면 `50 / 50` 인데 막대가 덜 찬다. 보너스로 넘치면 가득 찬 것으로 본다.
  double get remainingRatio {
    final total = weeklyGrant;
    if (total <= 0) return 0;
    return (available / total).clamp(0.0, 1.0);
  }

  /// `9월 28일(월) 0시` — 초기화 줄과 홈 막기 팝업이 함께 쓴다.
  String get resetLabel {
    final at = nextResetAt;
    if (at == null) return periodUnit.resetFallback(appL10n);
    return appL10n.resetAt(at);
  }

  static int _requireInt(Map<String, dynamic> json, String key) {
    final value = _asInt(json[key]);
    if (value == null) throw FormatException('$key 가 정수가 아니다', json[key]);
    return value;
  }

  static int _optionalInt(Object? raw, int fallback) => _asInt(raw) ?? fallback;

  static int? _asInt(Object? raw) => switch (raw) {
    final int v => v,
    final num v when v == v.roundToDouble() => v.toInt(),
    _ => null,
  };

  static DateTime _requireDate(Map<String, dynamic> json, String key) {
    final value = DateTime.tryParse(json[key]?.toString() ?? '');
    if (value == null) throw FormatException('$key 가 날짜가 아니다', json[key]);
    return value;
  }

  static bool _requireBool(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! bool) throw FormatException('$key 가 없다', value);
    return value;
  }
}

/// 다시 해도 풀리지 않는 크레딧 실패 — 생성 실패 화면이 `다시 하기` 대신 `홈으로`를 둔다.
///
/// 장부 오류(`AI_CREDIT_UNAVAILABLE`)는 빠진다 — 잠시 뒤에 다시 하면 된다.
/// [code] 는 흐름 상태의 에러 배지(`AppFailure.badgeOr`) 값이다.
bool isCreditBlockingCode(String? code) => const {
  ServerErrorCode.aiCreditInsufficient,
  ServerErrorCode.aiCreditJobInProgress,
  ServerErrorCode.aiCreditAccountFrozen,
}.any((c) => c.wire == code);
