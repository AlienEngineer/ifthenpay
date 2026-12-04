part of '../ifthenpay.dart';

/// Status codes from payment initiation, not from payment status lookup.
enum MbWayInitiationStatus {
  pending('000'),
  initializationNotCompleted('100'),
  declined('122'),
  initializationError('999'),
  unknown(null);

  const MbWayInitiationStatus(this.code);

  final String? code;

  static MbWayInitiationStatus _fromCode(String code) =>
      values.firstWhere((value) => value.code == code, orElse: () => unknown);
}

/// Status codes from status lookup.
enum MbWayPaymentStatus_ {
  confirmed('000'),
  rejected('020'),
  expired('101'),
  declined('122'),
  unknown(null);

  const MbWayPaymentStatus_(this.code);

  final String? code;

  static MbWayPaymentStatus_ _fromCode(String code) =>
      values.firstWhere((value) => value.code == code, orElse: () => unknown);
}

/// The result of initiating a payment.
///
/// Store [requestId] to look up this transaction later. Except for [statusCode],
/// response properties are optional in the published schema.
final class MbWayPaymentResponse_ {
  MbWayPaymentResponse_._({required this.statusCode, this.amount, this.message, this.orderId, this.requestId});

  /// Parses the API's case-sensitive response keys.
  ///
  /// Throws [FormatException] for missing/non-string Status or mistyped fields.
  factory MbWayPaymentResponse_.fromJson(Map<String, dynamic> json) {
    final amount = json['Amount'];
    if (amount != null && amount is! num) {
      throw const FormatException('Invalid MB WAY amount field.');
    }
    return MbWayPaymentResponse_._(
      statusCode: _statusCode(json),
      amount: (amount as num?)?.toDouble(),
      message: _optionalString(json, 'Message'),
      orderId: _optionalString(json, 'orderId'),
      requestId: _optionalString(json, 'RequestId'),
    );
  }

  final String statusCode;
  final double? amount;
  final String? message;
  final String? orderId;
  final String? requestId;

  MbWayInitiationStatus get status => MbWayInitiationStatus._fromCode(statusCode);
}

/// The result of looking up a payment.
final class MbWayStatusResponse {
  MbWayStatusResponse._({required this.statusCode, this.message, this.requestId, this.createdAt, this.updatedAt});

  /// Parses the API's case-sensitive keys, including its `UpdateAt` spelling.
  ///
  /// Throws [FormatException] for missing/non-string Status or mistyped fields.
  factory MbWayStatusResponse.fromJson(Map<String, dynamic> json) => MbWayStatusResponse._(
    statusCode: _statusCode(json),
    message: _optionalString(json, 'Message'),
    requestId: _optionalString(json, 'RequestId'),
    createdAt: _optionalString(json, 'CreatedAt'),
    updatedAt: _optionalString(json, 'UpdateAt'),
  );

  final String statusCode;
  final String? message;
  final String? requestId;

  /// Raw API datetime (e.g. `03-01-2024 15:15:06`), with no declared timezone.
  final String? createdAt;

  /// Raw `UpdateAt` datetime; no timezone or date ordering is inferred.
  final String? updatedAt;

  MbWayPaymentStatus_ get status => MbWayPaymentStatus_._fromCode(statusCode);
}

String _statusCode(Map<String, dynamic> json) {
  final value = json['Status'];
  if (value is! String || value.isEmpty) {
    throw const FormatException('Invalid MB WAY status field.');
  }
  return value;
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value != null && value is! String) {
    throw const FormatException('Invalid MB WAY string field.');
  }
  return value as String?;
}
