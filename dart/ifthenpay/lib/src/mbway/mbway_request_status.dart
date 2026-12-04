part of ifthenpay;

enum MbWayRequestStatus {
  waitingForUser._('000'),
  declinedByUser._('122'),
  unableToComplete._('100'),
  failed._('');

  const MbWayRequestStatus._(this._code);

  final String _code;

  static MbWayRequestStatus _fromCode(String code) =>
      values.firstWhere((value) => value._code == code, orElse: () => failed);
}
