part of '../ifthenpay.dart';

/// Client for the Ifthenpay MB WAY REST API.
///
/// Implements the [official OpenAPI specification](
/// https://www.ifthenpay.com/docs/en/api/mbway/openapi.yaml).
///
/// Merchant credentials embedded in Flutter/web apps can be extracted. Prefer
/// calling this client from a trusted backend, never from an untrusted app.
/// The status endpoint sends the key in its query string, as required by the
/// API: redact query strings in any transport, proxy, or application logs.
///
/// Each request creates and closes its own HTTP client. A custom
/// [httpClientFactory] must return a fresh client for each request.
/// No request is automatically retried:
/// a failed initiation may already have created a payment on the server.
/// Redirects are not followed. Native transports report them as
/// [MbWayHttpException]; browser transports may report them as a sanitized
/// [MbWayTransportException].
final class MbWayClient_ {
  MbWayClient_({
    required String mbWayKey,
    http.Client Function()? httpClientFactory,
  }) : _mbWayKey = mbWayKey,
       _transport = _JsonTransport(httpClientFactory ?? http.Client.new) {
    if (mbWayKey.trim().isEmpty) {
      throw ArgumentError('Must not be empty.', 'mbWayKey');
    }
  }

  static final Uri _baseUri = Uri.parse(
    'https://api.ifthenpay.com/spg/payment/',
  );

  final String _mbWayKey;
  final _JsonTransport _transport;

  /// Initiates a payment. `000` means pending acceptance, not paid.
  ///
  /// See [MbWayPayment_] for the required and optional payment details.
  ///
  /// Documented business failures are returned as response statuses.
  /// Throws [ArgumentError] for invalid input or [MbWayException] for
  /// transport, HTTP, or response-format failures.
  Future<MbWayPaymentResponse_> initiatePayment(MbWayPayment_ payment) async {
    _validateText(payment.orderId, 'orderId', maxLength: 15);
    if (!RegExp(r'^[0-9]+(?:\.[0-9]+)?$').hasMatch(payment.amount)) {
      throw ArgumentError('Must be a decimal string.', 'amount');
    }
    if (!RegExp(r'^[0-9]+#[0-9]+$').hasMatch(payment.mobileNumber)) {
      throw ArgumentError('Must use countryCode#number.', 'mobileNumber');
    }
    _validateOptional(payment.email, 'email', 100);
    _validateOptional(payment.description, 'description', 100);
    _validateOptional(payment.notificationUrl, 'notificationUrl', 500);

    final response = _transport.post(
      _baseUri.resolve('mbway'),
      payment._toJson(_mbWayKey),
    );
    return _decode(response, MbWayPaymentResponse_.fromJson);
  }

  /// Looks up a payment by the request ID returned during initiation.
  ///
  /// Here `000` means confirmed. Unknown codes remain available as raw strings.
  /// Errors follow the same contract as [initiatePayment].
  Future<MbWayStatusResponse> getPaymentStatus({
    required String requestId,
  }) async {
    _validateText(requestId, 'requestId');
    final response = _transport.get(
      _baseUri
          .resolve('mbway/status')
          .replace(
            queryParameters: {'mbWayKey': _mbWayKey, 'requestId': requestId},
          ),
    );
    return _decode(response, MbWayStatusResponse.fromJson);
  }

  Future<T> _decode<T>(
    Future<Map<String, dynamic>> response,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      return parse(await response);
    } on _TransportException catch (error) {
      throw switch (error) {
        _RequestFailedException() => const MbWayTransportException(),
        _HttpStatusException(:final statusCode) => MbWayHttpException(
          statusCode,
        ),
        _JsonResponseException() => const MbWayResponseException(),
      };
    } on FormatException {
      throw const MbWayResponseException();
    }
  }

  /// No longer needed: internally owned HTTP clients are closed per request.
  ///
  /// This compatibility method does nothing and does not prevent later calls.
  void close() {}
}

void _validateText(String value, String name, {int? maxLength}) {
  if (value.trim().isEmpty || (maxLength != null && value.runes.length > maxLength)) {
    throw ArgumentError('Must be non-empty and within the schema limit.', name);
  }
}

void _validateOptional(String? value, String name, int maxLength) {
  if (value != null && value.runes.length > maxLength) {
    throw ArgumentError('Exceeds the schema length limit.', name);
  }
}
