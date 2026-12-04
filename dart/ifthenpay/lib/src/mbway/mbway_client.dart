part of ifthenpay;

class MbWayClient {
  final HttpClient http;

  MbWayClient({required this.http});

  Future<MbWayPaymentRequest> requestPayment(MbWayPayment payment) async {
    var response = await http.post(
      uri: Uri.parse('https://api.ifthenpay.com/spg/payment/mbway'),
      body: payment.toMap(),
    );

    return MbWayPaymentRequest(
      requestId: response['requestId'],
      orderId: response['orderId'],
      amount: response['amount'],
      status: MbWayRequestStatus._fromCode(response['status']),
    );
  }

  Future<MbWayPaymentResponse> checkStatus(MbWayPaymentRequest payment) async {
    var uri = Uri.parse('https://api.ifthenpay.com/spg/payment/mbway/status').replace(
      queryParameters: {
        'requestId': payment.requestId,
      },
    );

    final response = await http.get(
      uri: uri,
      params: {
        //'mbwaykey': payment.mbWayKey,
        'requestId': payment.requestId,
      },
    );

    var requestId = response['requestId'];
    return MbWayPaymentResponse(
      status: MbWayPaymentStatus._fromCode(response['status']),
      requestId: requestId,
    );
  }
}
