part of ifthenpay;

class MbWayPaymentRequest {
  final String requestId;
  final int orderId;
  final double amount;
  final MbWayRequestStatus status;

  MbWayPaymentRequest({
    required this.requestId,
    required this.orderId,
    required this.amount,
    required this.status,
  });
}
