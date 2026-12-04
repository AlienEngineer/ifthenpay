part of ifthenpay;

abstract class HttpClient {
  Future<Map<String, dynamic>> post({
    required Uri uri,
    required Map<String, dynamic> body,
  });

  Future<Map<String, dynamic>> get({
    required Uri uri,
    required Map<String, String> params,
  });
}
