import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ifthenpay/ifthenpay.dart';

const fakeMbWayKey = 'secret+key&?#';

/// A deterministic, preconfigured MB WAY service, with no network or test
/// assertions. Each instance owns its fixtures and creates fresh HTTP clients.
///
/// Exact payment payloads identify transactions; lookups use only request IDs.
/// Transactions are preloaded, so neither operation depends on call order.
/// The fixture IDs and payload-to-outcome mapping are simulation choices, not
/// rules of the real API. In particular, unknown IDs return a *simulated* HTTP
/// 404; the published schema does not specify a not-found business code.
/// Every reply includes RequestId. When none is available, the simulation-only
/// placeholder `simulation-only-no-request-id` is used, not a provider ID.
final class FakeMbWayServer {
  FakeMbWayServer() : _payments = _fixtures();

  final List<_Payment> _payments;

  http.Client Function() get clientFactory =>
      () => MockClient(_route);

  Future<http.Response> _route(http.Request request) async {
    switch ((request.method, request.url.path)) {
      case ('POST', '/spg/payment/mbway'):
        final Object? body;
        try {
          body = jsonDecode(request.body);
        } on FormatException {
          return _reply({'Message': 'Simulated invalid payment body.'}, 400);
        }
        if (body is! Map<String, dynamic>) {
          return _reply({'Message': 'Simulated invalid payment body.'}, 400);
        }
        if (body['mbWayKey'] != fakeMbWayKey) {
          return _reply({'Message': 'Simulated unauthorized merchant.'}, 401);
        }
        for (final payment in _payments) {
          if (payment.matches(body)) {
            return _reply({
              'Amount': num.parse(payment.details.amount),
              'Message': switch (payment.initiation['Status']) {
                '000' => 'Pending',
                '100' => 'Initialization not completed',
                '122' => 'Payment declined',
                '999' => 'Initialization error',
                _ => 'Unknown initiation status',
              },
              'orderId': payment.details.orderId,
              'FutureField': true,
              ...payment.initiation,
              'RequestId': payment.requestId,
            });
          }
        }
        return _reply({'Message': 'Simulated unsupported payment.'}, 422);
      case ('GET', '/spg/payment/mbway/status'):
        if (request.url.queryParameters['mbWayKey'] != fakeMbWayKey) {
          return _reply({'Message': 'Simulated unauthorized merchant.'}, 401);
        }
        final requestId = request.url.queryParameters['requestId'];
        for (final payment in _payments) {
          if (payment.requestId == requestId) {
            return _reply({
              'Message': switch (payment.status['Status']) {
                '000' => 'Success',
                '020' => 'Payment rejected',
                '101' => 'Payment expired',
                '122' => 'Payment declined',
                _ => 'Unknown payment status',
              },
              'CreatedAt': '03-01-2024 15:15:06',
              'UpdateAt': '03-01-2024 15:15:16',
              'FutureField': true,
              ...payment.status,
              'RequestId': payment.requestId,
            });
          }
        }
        return _reply({
          'Message': 'Simulated payment not found.',
          'RequestId': requestId,
        }, 404);
      default:
        return _reply({'Message': 'Simulated route not found.'}, 404);
    }
  }
}

http.Response _reply(Map<String, Object?> body, [int statusCode = 200]) {
  final requestId = body['RequestId'];
  return http.Response(
    jsonEncode({
      ...body,
      'RequestId': requestId is String && requestId.isNotEmpty ? requestId : 'simulation-only-no-request-id',
    }),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

final class _Payment {
  const _Payment({
    required this.details,
    required this.requestId,
    this.initiation = const {'Status': '000'},
    this.status = const {'Status': '000'},
  });

  final MbWayPayment_ details;
  final String requestId;
  final Map<String, Object?> initiation;
  final Map<String, Object?> status;

  bool matches(Map<String, dynamic> body) {
    final expected = <String, Object?>{
      'mbWayKey': fakeMbWayKey,
      'orderId': details.orderId,
      'amount': details.amount,
      'mobileNumber': details.mobileNumber,
      if (details.email != null) 'email': details.email,
      if (details.description != null) 'description': details.description,
      if (details.notificationUrl != null) 'notificationUrl': details.notificationUrl,
    };
    return body.length == expected.length && expected.entries.every((entry) => body[entry.key] == entry.value);
  }
}

List<_Payment> _fixtures() {
  // Documented initiation: 000, 100, 122, 999.
  // Documented lookup: 000, 020, 101, 122. Other codes are intentionally unknown.
  const outcomes = [
    (id: '1', mobile: '912345678', initiation: '000', status: '000'),
    (id: '3', mobile: '912345679', initiation: '100', status: '020'),
    (id: '4', mobile: '912345680', initiation: '122', status: '101'),
    (id: '5', mobile: '912345681', initiation: '999', status: '122'),
    (id: '6', mobile: '912345682', initiation: 'future', status: '100'),
    (id: '7', mobile: '912345683', initiation: '000', status: 'future'),
  ];

  // Malformed *domain schemas*, not malformed HTTP/UTF-8/JSON. Every fixture
  // still carries a request ID, even when its business status is a failure.
  const invalidInitiations = <Map<String, Object?>>[
    {},
    {'status': '000'},
    {'Status': null},
    {'Status': 0},
    {'Status': ''},
    {'Status': '000', 'Message': 123},
    {'Status': '000', 'Amount': false},
    {'Status': '000', 'orderId': false},
  ];
  const invalidStatuses = <Map<String, Object?>>[
    {},
    {'status': '000'},
    {'Status': null},
    {'Status': 0},
    {'Status': ''},
    {'Status': '000', 'Message': 123},
    {'Status': '000', 'CreatedAt': false},
    {'Status': '000', 'UpdateAt': false},
  ];

  return List.unmodifiable([
    for (final outcome in outcomes)
      _Payment(
        details: MbWayPayment_(
          orderId: 'order-1',
          amount: '10.99',
          mobileNumber: '351#${outcome.mobile}',
        ),
        requestId: outcome.id,
        initiation: Map.unmodifiable({'Status': outcome.initiation}),
        status: Map.unmodifiable({'Status': outcome.status}),
      ),
    const _Payment(
      details: MbWayPayment_(
        orderId: ' order ',
        amount: '001.00',
        mobileNumber: '351#00123',
        email: '',
        description: '',
        notificationUrl: '',
      ),
      requestId: '8',
    ),
    const _Payment(
      details: MbWayPayment_(
        orderId: 'order-1',
        amount: '10',
        mobileNumber: '351#912345678',
        email: 'merchant@example.com',
        description: 'Payment café',
        notificationUrl: 'https://example.com/notify?x=1&y=2',
      ),
      requestId: '9',
    ),
    const _Payment(
      details: MbWayPayment_(
        orderId: 'order-special',
        amount: '10.99',
        mobileNumber: '351#912345678',
      ),
      requestId: 'request +&?#',
    ),
    const _Payment(
      details: MbWayPayment_(
        orderId: 'order-null',
        amount: '10.99',
        mobileNumber: '351#912345678',
      ),
      requestId: '10',
      initiation: {
        'Status': '000',
        'Amount': null,
        'Message': null,
        'orderId': null,
      },
      status: {
        'Status': '000',
        'Message': null,
        'CreatedAt': null,
        'UpdateAt': null,
      },
    ),
    _Payment(
      details: MbWayPayment_(
        orderId: 'a' * 15,
        amount: '10.99',
        mobileNumber: '351#912345678',
        email: 'a' * 100,
        description: 'a' * 100,
        notificationUrl: 'a' * 500,
      ),
      requestId: '11',
    ),
    const _Payment(
      details: MbWayPayment_(
        orderId: ' order ',
        amount: '001.00',
        mobileNumber: '351#00123',
      ),
      requestId: '12',
    ),
    const _Payment(
      details: MbWayPayment_(
        orderId: 'order-1',
        amount: '10.99',
        mobileNumber: '351#912345678',
        email: '',
        description: '',
        notificationUrl: '',
      ),
      requestId: '13',
    ),
    const _Payment(
      details: MbWayPayment_(
        orderId: 'order-1',
        amount: '10.99',
        mobileNumber: '351#912345678',
        email: 'merchant@example.com',
        description: 'Payment café',
        notificationUrl: 'https://example.com/notify?x=1&y=2',
      ),
      requestId: '14',
    ),
    const _Payment(
      details: MbWayPayment_(
        orderId: 'order-1',
        amount: '10',
        mobileNumber: '351#912345678',
      ),
      requestId: '15',
    ),
    for (var index = 0; index < invalidInitiations.length; index++)
      _Payment(
        details: MbWayPayment_(
          orderId: 'invalid-${index + 1}',
          amount: '10.99',
          mobileNumber: '351#912345678',
        ),
        requestId: 'invalid-${index + 1}',
        initiation: invalidInitiations[index],
        status: invalidStatuses[index],
      ),
  ]);
}
