part of ifthenpay;

class MbWayPaymentResponse {
  final MbWayPaymentStatus status;
  final String requestId;

  MbWayPaymentResponse({
    required this.status,
    required this.requestId,
  });
}
