part of ifthenpay;

/// Defines a phone number with country code.
///
/// [countryCode] must be filled without any prefix (e.g. +)
class PhoneNumber {
  final String number;
  final String countryCode;

  PhoneNumber({
    /// The phone number
    required this.number,
    // The country code without any + prefix
    required this.countryCode,
  });
}

/// Defines an MbWay Payment
///
/// Required: [orderId], [amount], [phoneNumber]
///
/// Optionally, a [notificationUrl] can be set to be called
/// when the payment is complete (changed to the final state).
/// The final state, can be: paid, declined by the user or expired.
class MbWayPayment {
  final int orderId;
  final double amount;
  final PhoneNumber phoneNumber;
  final String? email;
  final String? description;
  final Uri? notificationUrl;

  const MbWayPayment({
    required this.orderId,
    required this.amount,
    required this.phoneNumber,
    this.email,
    this.description,
    this.notificationUrl,
  });
}
