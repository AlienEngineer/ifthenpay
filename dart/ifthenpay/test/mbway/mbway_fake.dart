import 'package:ifthenpay/ifthenpay.dart';

class MbWayFake implements HttpClient {
  static PhoneNumber userDeclines = PhoneNumber(number: 123, countryCode: 351);

  static PhoneNumber unableToComplete = PhoneNumber(number: 321, countryCode: 351);

  static PhoneNumber failed = PhoneNumber(number: 1258, countryCode: 351);

  static PhoneNumber success = PhoneNumber(number: 1, countryCode: 351);

  static PhoneNumber timeout = PhoneNumber(number: 12558, countryCode: 351);

  String _mapRequestId(String phone) {
    if (timeout.toString() == phone) return '101';
    if (unableToComplete.toString() == phone) return '100';
    if (userDeclines.toString() == phone) return '122';
    if (failed.toString() == phone) return '999';
    return '000';
  }

  String _mapStatus(String phone) {
    if (unableToComplete.toString() == phone) {
      return '100';
    }
    if (userDeclines.toString() == phone) {
      return '122';
    }
    if (failed.toString() == phone) {
      return '999';
    }
    return '000';
  }

  @override
  Future<Map<String, dynamic>> post({required Uri uri, required Map<String, dynamic> body}) async {
    if (Uri.parse('https://api.ifthenpay.com/spg/payment/mbway') == uri) {
      return {
        'requestId': _mapRequestId(body['phoneNumber']),
        'orderId': body['orderId'],
        'amount': body['amount'],
        'status': _mapStatus(body['phoneNumber']),
      };
    }
    throw Error();
  }

  @override
  Future<Map<String, dynamic>> get({required Uri uri, required Map<String, String> params}) async {
    final parameters = uri.queryParameters;
    return {
      'requestId': parameters['requestId'] ?? '',
      'status': _mapPaymentStatus(parameters['requestId']),
    };
  }

  String _mapPaymentStatus(String? requestId) {
    if (requestId == '000') return '000';
    if (requestId == '122') return '020';
    if (requestId == '101') return '101';
    return '123';
  }
}
