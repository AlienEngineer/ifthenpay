part of '../ifthenpay.dart';

/// Raw HTTP mechanics shared by payment methods.
///
/// Returns bytes only for 2xx responses. Redirects are never followed.
/// Throws [_RequestFailedException] for request or response stream failures,
/// or [_HttpStatusException] for a complete non-2xx response.
final class _HttpTransport {
  _HttpTransport(this._clientFactory);

  final http.Client Function() _clientFactory;

  Future<List<int>> send(http.Request request) async {
    request.followRedirects = false;
    http.Client client = _clientFactory();
    try {
      final http.Response response;
      try {
        response = await http.Response.fromStream(await client.send(request));
      } catch (_) {
        // Transport exceptions can include the complete credential-bearing URI.
        throw const _RequestFailedException();
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _HttpStatusException(response.statusCode);
      }
      return response.bodyBytes;
    } finally {
      client.close();
    }
  }
}
