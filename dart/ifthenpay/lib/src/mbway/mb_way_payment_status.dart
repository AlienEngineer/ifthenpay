part of ifthenpay;

enum MbWayPaymentStatus {
  failed._(''),
  notFound._('123'),
  declinedByUser._('020'),
  rejectedByUser._('122'),
  transactionExpired._('101'),
  success._('000');

  const MbWayPaymentStatus._(this._code);

  final String _code;

  static MbWayPaymentStatus _fromCode(String code) =>
      values.firstWhere((value) => value._code == code, orElse: () => failed);
}
