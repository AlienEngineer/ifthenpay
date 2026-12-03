part of '../ifthenpay.dart';

/// A failure communicating with Ifthenpay, distinct from an MB WAY status code.
///
/// Diagnostics deliberately exclude credentials, URLs, response bodies, and
/// underlying transport errors, any of which could contain the MB WAY key.
sealed class MbWayException implements Exception {
  const MbWayException();
}

/// The transport failed before a usable response was received.
final class MbWayTransportException extends MbWayException {
  const MbWayTransportException();

  @override
  String toString() => 'MbWayTransportException: Request failed.';
}

/// Ifthenpay returned a non-2xx HTTP status.
final class MbWayHttpException extends MbWayException {
  const MbWayHttpException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'MbWayHttpException: HTTP $statusCode.';
}

/// A successful HTTP response did not contain a valid MB WAY response object.
final class MbWayResponseException extends MbWayException {
  const MbWayResponseException();

  @override
  String toString() => 'MbWayResponseException: Invalid response.';
}
