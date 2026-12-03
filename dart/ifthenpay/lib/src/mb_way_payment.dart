part of '../ifthenpay.dart';

/// Details of an MB WAY payment to initiate.
///
/// [amount] is a decimal string with `.` as separator (e.g. `10.99`).
/// [mobileNumber] includes the country code separated by `#`
/// (e.g. `351#912345678`). Values are validated when initiating a payment.
final class MbWayPayment_ {
  const MbWayPayment_({
    required this.orderId,
    required this.amount,
    required this.mobileNumber,
    this.email,
    this.description,
    this.notificationUrl,
  });

  final String orderId;
  final String amount;
  final String mobileNumber;
  final String? email;
  final String? description;
  final String? notificationUrl;

  Map<String, dynamic> _toJson(String mbWayKey) => {
    'mbWayKey': mbWayKey,
    'orderId': orderId,
    'amount': amount,
    'mobileNumber': mobileNumber,
    'email': ?email,
    'description': ?description,
    'notificationUrl': ?notificationUrl,
  };
}
