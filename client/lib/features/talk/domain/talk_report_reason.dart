/// 신고 사유 4개 (서버 TalkReportReason 과 같은 이름)
enum TalkReportReason {
  personalInfo('PERSONAL_INFO'),
  offensive('OFFENSIVE'),
  advertising('ADVERTISING'),
  other('OTHER');

  const TalkReportReason(this.serverValue);

  final String serverValue;

  /// 서버 값 목록 > 사유 (모르는 값은 버림)
  static List<TalkReportReason> listFromServer(Object? values) => [
    if (values is List)
      for (final value in values)
        for (final reason in TalkReportReason.values)
          if (reason.serverValue == value) reason,
  ];
}
