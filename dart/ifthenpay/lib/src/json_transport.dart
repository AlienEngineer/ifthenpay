part of '../ifthenpay.dart';

/// JSON request and response handling on top of raw HTTP.
///
/// Validates only UTF-8 and JSON object structure, not payment-specific schemas.
/// HTTP failures pass through; invalid bodies throw [_JsonResponseException].
final class _JsonTransport {
  _JsonTransport(http.Client Function() clientFactory)
    : _http = _HttpTransport(clientFactory);

  final _HttpTransport _http;

  Future<Map<String, dynamic>> post(Uri uri, Map<String, dynamic> body) =>
      _send(
        http.Request('POST', uri)
          ..headers.addAll({
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          })
          ..body = jsonEncode(body),
      );

  Future<Map<String, dynamic>> get(Uri uri) =>
      _send(http.Request('GET', uri)..headers['Accept'] = 'application/json');

  Future<Map<String, dynamic>> _send(http.Request request) async {
    final bytes = await _http.send(request);
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map<String, dynamic>) {
        throw const FormatException('Expected an object.');
      }
      return json;
    } on FormatException {
      throw const _JsonResponseException();
    }
  }
}
