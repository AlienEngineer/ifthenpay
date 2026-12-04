part of ifthenpay;

/// Defines a phone number with country code.
class PhoneNumber {
  final int number;
  final int countryCode;

  PhoneNumber({
    /// The phone number
    required this.number,
    // The country code
    required this.countryCode,
  });

  @override
  String toString() => '$countryCode/$number';
}
