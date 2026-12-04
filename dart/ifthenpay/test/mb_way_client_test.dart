import 'package:flutter_test/flutter_test.dart';
import 'package:ifthenpay/ifthenpay.dart';

import 'helpers/fake_mb_way_server.dart';

MbWayPayment_ _payment({
  String orderId = 'order-1',
  String amount = '10.99',
  String mobileNumber = '351#912345678',
  String? email,
  String? description,
  String? notificationUrl,
}) => MbWayPayment_(
  orderId: orderId,
  amount: amount,
  mobileNumber: mobileNumber,
  email: email,
  description: description,
  notificationUrl: notificationUrl,
);

void main() {
  test('accepts payment values without changing them', () async {
    final client = _makeClient();

    final response = await client.initiatePayment(
      _payment(
        orderId: ' order ',
        amount: '001.00',
        mobileNumber: '351#00123',
      ),
    );

    expect(response.status, MbWayInitiationStatus.pending);
    expect(response.requestId, '12');
    expect(response.orderId, ' order ');
    expect(response.amount, 1.0);
  });

  test('accepts empty optional fields', () async {
    final client = _makeClient();

    final response = await client.initiatePayment(
      _payment(email: '', description: '', notificationUrl: ''),
    );

    expect(response.status, MbWayInitiationStatus.pending);
    expect(response.requestId, '13');
  });

  test('initiates a pending payment with request ID 1', () async {
    final client = _makeClient();

    final response = await client.initiatePayment(_payment());

    expect(response.amount, 10.99);
    expect(response.message, 'Pending');
    expect(response.orderId, 'order-1');
    expect(response.requestId, '1');
    expect(response.statusCode, '000');
    expect(response.status, MbWayInitiationStatus.pending);
  });

  test('accepts optional payment details', () async {
    final client = _makeClient();

    final response = await client.initiatePayment(
      _payment(
        email: 'merchant@example.com',
        description: 'Payment café',
        notificationUrl: 'https://example.com/notify?x=1&y=2',
      ),
    );

    expect(response.requestId, '14');
    expect(response.status, MbWayInitiationStatus.pending);
  });

  test('accepts an integer payment amount', () async {
    final client = _makeClient();

    final response = await client.initiatePayment(_payment(amount: '10'));

    expect(response.amount, 10.0);
    expect(response.amount, isA<double>());
    expect(response.requestId, '15');
    expect(response.status, MbWayInitiationStatus.pending);
  });

  test('initiates a payment with a special-character ID', () async {
    final client = _makeClient();

    final payment = await client.initiatePayment(
      _payment(orderId: 'order-special'),
    );
    expect(payment.requestId, 'request +&?#');
  });

  test('looks up special-character IDs', () async {
    final client = _makeClient();

    final payment = await client.initiatePayment(
      _payment(orderId: 'order-special'),
    );

    final response = await client.getPaymentStatus(
      requestId: payment.requestId!,
    );
    expect(response.statusCode, '000');
    expect(response.status, MbWayPaymentStatus_.confirmed);
    expect(response.message, 'Success');
    expect(response.requestId, 'request +&?#');
  });

  test('preserves raw status datetimes', () async {
    final client = _makeClient();

    final response = await client.getPaymentStatus(requestId: '1');

    expect(response.createdAt, '03-01-2024 15:15:06');
    expect(response.updatedAt, '03-01-2024 15:15:16');
  });

  test('initiates a pending payment for a confirmation lookup', () async {
    final client = _makeClient();

    final payment = await client.initiatePayment(_payment());

    expect(payment.requestId, '1');
    expect(payment.status, MbWayInitiationStatus.pending);
  });

  test('uses initiation request ID to look up payment confirmation', () async {
    final client = _makeClient();

    final payment = await client.initiatePayment(_payment());
    final status = await client.getPaymentStatus(requestId: payment.requestId!);

    expect(status.status, MbWayPaymentStatus_.confirmed);
    expect(status.requestId, '1');
  });

  test('request ID 2 is not found (simulated HTTP 404)', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: '2'),
      throwsA(
        isA<MbWayHttpException>()
            .having((error) => error.statusCode, 'statusCode', 404)
            .having(
              (error) => '$error',
              'diagnostic',
              isNot(contains(fakeMbWayKey)),
            ),
      ),
    );
  });

  test('allows a successful lookup after a simulated HTTP 404', () async {
    final client = _makeClient();
    try {
      await client.getPaymentStatus(requestId: '2');
    } on MbWayHttpException {
      // The standalone 404 test covers the prerequisite failure itself.
    }

    final status = await client.getPaymentStatus(requestId: '1');
    expect(status.requestId, '1');
    expect(status.status, MbWayPaymentStatus_.confirmed);
  });

  for (final entry in [
    (
      mobile: '912345678',
      requestId: '1',
      code: '000',
      status: MbWayInitiationStatus.pending,
      message: 'Pending',
    ),
    (
      mobile: '912345679',
      requestId: '3',
      code: '100',
      status: MbWayInitiationStatus.initializationNotCompleted,
      message: 'Initialization not completed',
    ),
    (
      mobile: '912345680',
      requestId: '4',
      code: '122',
      status: MbWayInitiationStatus.declined,
      message: 'Payment declined',
    ),
    (
      mobile: '912345681',
      requestId: '5',
      code: '999',
      status: MbWayInitiationStatus.initializationError,
      message: 'Initialization error',
    ),
    (
      mobile: '912345682',
      requestId: '6',
      code: 'future',
      status: MbWayInitiationStatus.unknown,
      message: 'Unknown initiation status',
    ),
  ]) {
    test('initiation preserves response for ${entry.code}', () async {
      final client = _makeClient();

      final response = await client.initiatePayment(
        _payment(mobileNumber: '351#${entry.mobile}'),
      );

      expect(response.statusCode, entry.code);
      expect(response.message, entry.message);
      expect(response.requestId, entry.requestId);
      expect(response.orderId, 'order-1');
      expect(response.amount, 10.99);
    });

    test('initiation maps status ${entry.code}', () async {
      final client = _makeClient();

      final response = await client.initiatePayment(
        _payment(mobileNumber: '351#${entry.mobile}'),
      );

      expect(response.status, entry.status);
    });
  }

  for (final entry in [
    (
      requestId: '1',
      code: '000',
      status: MbWayPaymentStatus_.confirmed,
      message: 'Success',
    ),
    (
      requestId: '3',
      code: '020',
      status: MbWayPaymentStatus_.rejected,
      message: 'Payment rejected',
    ),
    (
      requestId: '4',
      code: '101',
      status: MbWayPaymentStatus_.expired,
      message: 'Payment expired',
    ),
    (
      requestId: '5',
      code: '122',
      status: MbWayPaymentStatus_.declined,
      message: 'Payment declined',
    ),
    // Not documented as pending by the status endpoint.
    (
      requestId: '6',
      code: '100',
      status: MbWayPaymentStatus_.unknown,
      message: 'Unknown payment status',
    ),
    (
      requestId: '7',
      code: 'future',
      status: MbWayPaymentStatus_.unknown,
      message: 'Unknown payment status',
    ),
  ]) {
    test('status lookup preserves response for ${entry.code}', () async {
      final client = _makeClient();
      final response = await client.getPaymentStatus(
        requestId: entry.requestId,
      );
      expect(response.statusCode, entry.code);
      expect(response.message, entry.message);
      expect(response.requestId, entry.requestId);
    });

    test('status lookup maps status ${entry.code}', () async {
      final client = _makeClient();
      final response = await client.getPaymentStatus(
        requestId: entry.requestId,
      );
      expect(response.status, entry.status);
    });
  }

  test('initiation returns a declined result first', () async {
    final client = _makeClient();
    final declined = await client.initiatePayment(
      _payment(mobileNumber: '351#912345680'),
    );
    expect(declined.status, MbWayInitiationStatus.declined);
    expect(declined.requestId, '4');
  });

  test('initiation returns pending after a declined result', () async {
    final client = _makeClient();
    await client.initiatePayment(_payment(mobileNumber: '351#912345680'));
    final pending = await client.initiatePayment(_payment());
    expect(pending.status, MbWayInitiationStatus.pending);
    expect(pending.requestId, '1');
  });

  test('initiation repeats a result after a different payload', () async {
    final client = _makeClient();
    await client.initiatePayment(_payment(mobileNumber: '351#912345680'));
    await client.initiatePayment(_payment());
    final repeated = await client.initiatePayment(
      _payment(mobileNumber: '351#912345680'),
    );
    expect(repeated.status, MbWayInitiationStatus.declined);
    expect(repeated.requestId, '4');
  });

  test('lookup 4 without previous lookups', () async {
    final client = _makeClient();
    final status = await client.getPaymentStatus(requestId: '4');
    expect(status.requestId, '4');
    expect(status.status, MbWayPaymentStatus_.expired);
  });

  test('lookup 1 after lookup 4', () async {
    final client = _makeClient();
    await client.getPaymentStatus(requestId: '4');
    final status = await client.getPaymentStatus(requestId: '1');
    expect(status.requestId, '1');
    expect(status.status, MbWayPaymentStatus_.confirmed);
  });

  test('lookup 4 after lookups 4 and 1', () async {
    final client = _makeClient();
    await client.getPaymentStatus(requestId: '4');
    await client.getPaymentStatus(requestId: '1');
    final status = await client.getPaymentStatus(requestId: '4');
    expect(status.requestId, '4');
    expect(status.status, MbWayPaymentStatus_.expired);
  });

  test('accepts null optional initiation response fields', () async {
    final client = _makeClient();
    final payment = await client.initiatePayment(
      _payment(orderId: 'order-null'),
    );
    expect(payment.status, MbWayInitiationStatus.pending);
    expect(payment.requestId, '10');
    expect(payment.amount, isNull);
    expect(payment.message, isNull);
    expect(payment.orderId, isNull);
  });

  test('accepts null optional status response fields', () async {
    final client = _makeClient();

    final status = await client.getPaymentStatus(requestId: '10');

    expect(status.status, MbWayPaymentStatus_.confirmed);
    expect(status.requestId, '10');
    expect(status.message, isNull);
    expect(status.createdAt, isNull);
    expect(status.updatedAt, isNull);
  });

  test('initiation rejects missing status', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-1')),
      _invalidResponse,
    );
  });

  test('initiation rejects incorrectly cased status', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-2')),
      _invalidResponse,
    );
  });

  test('initiation rejects null status', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-3')),
      _invalidResponse,
    );
  });

  test('initiation rejects numeric status', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-4')),
      _invalidResponse,
    );
  });

  test('initiation rejects empty status', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-5')),
      _invalidResponse,
    );
  });

  test('initiation rejects non-text message', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-6')),
      _invalidResponse,
    );
  });

  test('initiation rejects non-numeric amount', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-7')),
      _invalidResponse,
    );
  });

  test('initiation rejects non-text order ID', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'invalid-8')),
      _invalidResponse,
    );
  });

  test('lookup rejects missing status', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-1'),
      _invalidResponse,
    );
  });

  test('lookup rejects incorrectly cased status', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-2'),
      _invalidResponse,
    );
  });

  test('lookup rejects null status', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-3'),
      _invalidResponse,
    );
  });

  test('lookup rejects numeric status', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-4'),
      _invalidResponse,
    );
  });

  test('lookup rejects empty status', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-5'),
      _invalidResponse,
    );
  });

  test('lookup rejects non-text message', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-6'),
      _invalidResponse,
    );
  });

  test('lookup rejects non-text creation time', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-7'),
      _invalidResponse,
    );
  });

  test('lookup rejects non-text update time', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: 'invalid-8'),
      _invalidResponse,
    );
  });

  test('rejects empty order ID', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: '')),
      throwsArgumentError,
    );
  });

  test('rejects whitespace order ID', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: ' \t ')),
      throwsArgumentError,
    );
  });

  test('rejects overlong order ID', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(orderId: 'a' * 16)),
      throwsArgumentError,
    );
  });

  test('rejects empty amount', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(amount: '')),
      throwsArgumentError,
    );
  });

  test('rejects comma decimal amount', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(amount: '10,99')),
      throwsArgumentError,
    );
  });

  test('rejects negative amount', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(amount: '-10')),
      throwsArgumentError,
    );
  });

  test('rejects NaN amount', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(amount: 'NaN')),
      throwsArgumentError,
    );
  });

  test('rejects exponent amount', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(amount: '1e2')),
      throwsArgumentError,
    );
  });

  test('rejects whitespace-padded amount', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(amount: ' 10.99 ')),
      throwsArgumentError,
    );
  });

  test('rejects empty mobile number', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(mobileNumber: '')),
      throwsArgumentError,
    );
  });

  test('rejects mobile number without separator', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(mobileNumber: '351 912345678')),
      throwsArgumentError,
    );
  });

  test('rejects mobile number without country code', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(mobileNumber: '#912345678')),
      throwsArgumentError,
    );
  });

  test('rejects mobile number without local number', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(mobileNumber: '351#')),
      throwsArgumentError,
    );
  });

  test('rejects overlong email', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(email: 'a' * 101)),
      throwsArgumentError,
    );
  });

  test('rejects overlong description', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(description: 'a' * 101)),
      throwsArgumentError,
    );
  });

  test('rejects overlong notification URL', () async {
    final client = _makeClient();
    await expectLater(
      client.initiatePayment(_payment(notificationUrl: 'a' * 501)),
      throwsArgumentError,
    );
  });

  test('rejects empty request ID', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: ''),
      throwsArgumentError,
    );
  });

  test('rejects whitespace request ID', () async {
    final client = _makeClient();
    await expectLater(
      client.getPaymentStatus(requestId: ' '),
      throwsArgumentError,
    );
  });

  test('accepts text fields at schema length limits', () async {
    final client = _makeClient();
    final response = await client.initiatePayment(
      _payment(
        orderId: 'a' * 15,
        email: 'a' * 100,
        description: 'a' * 100,
        notificationUrl: 'a' * 500,
      ),
    );
    expect(response.status, MbWayInitiationStatus.pending);
    expect(response.orderId, 'a' * 15);
    expect(response.requestId, '11');
  });

  test('requires a nonempty key (empty)', () {
    expect(
      () => _makeClient(mbWayKey: ''),
      throwsA(
        isA<ArgumentError>().having(
          (error) => error.invalidValue,
          'invalidValue',
          isNull,
        ),
      ),
    );
  });

  test('requires a nonempty key (whitespace)', () {
    expect(
      () => _makeClient(mbWayKey: ' \t '),
      throwsA(
        isA<ArgumentError>().having(
          (error) => error.invalidValue,
          'invalidValue',
          isNull,
        ),
      ),
    );
  });
}

final _invalidResponse = throwsA(
  isA<MbWayResponseException>().having(
    (error) => '$error',
    'diagnostic',
    isNot(contains(fakeMbWayKey)),
  ),
);

MbWayClient_ _makeClient({String mbWayKey = fakeMbWayKey}) {
  final client = MbWayClient_(
    mbWayKey: mbWayKey,
    httpClientFactory: FakeMbWayServer().clientFactory,
  );
  return client;
}
