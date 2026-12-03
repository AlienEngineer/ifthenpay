part of '../ifthenpay.dart';

/// Payment-neutral failures translated by each payment client's boundary.
///
/// Never retain URLs, bodies, or underlying errors: they can hold credentials.
sealed class _TransportException implements Exception {
  const _TransportException();
}

/// A request or its response stream failed before a usable response arrived.
final class _RequestFailedException extends _TransportException {
  const _RequestFailedException();

  @override
  String toString() => 'Request failed.';
}

/// A complete HTTP response had a non-2xx status.
final class _HttpStatusException extends _TransportException {
  const _HttpStatusException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'HTTP $statusCode.';
}

/// A successful HTTP response was not a UTF-8 JSON object.
final class _JsonResponseException extends _TransportException {
  const _JsonResponseException();

  @override
  String toString() => 'Invalid JSON response.';
}
