import 'package:flutter_test/flutter_test.dart';
import 'package:ifthenpay/ifthenpay.dart';

import 'mbway_fake.dart';
import 'tester.dart';

void main() {
  test('requesting a new payment returns the request id', () async {
    final client = Tester.createClient();

    var response = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 1,
        phoneNumber: MbWayFake.success,
      ),
    );

    expect(response.requestId, '000');
  });

  test('requesting a new payment returns the request status', () async {
    final client = Tester.createClient();

    var response = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 1,
        phoneNumber: MbWayFake.success,
      ),
    );

    expect(response.status, MbWayRequestStatus.waitingForUser);
  });

  test('when the user declines the payment returns payment declined by user', () async {
    final client = Tester.createClient();

    var response = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 1,
        phoneNumber: MbWayFake.userDeclines,
      ),
    );

    expect(response.status, MbWayRequestStatus.declinedByUser);
  });

  test('when the server fails with unable to complete returns initialization failed (try again)', () async {
    final client = Tester.createClient();

    var response = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 1,
        phoneNumber: MbWayFake.unableToComplete,
      ),
    );

    expect(response.status, MbWayRequestStatus.unableToComplete);
  });

  test('when the server fails with error returns error initializing', () async {
    final client = Tester.createClient();

    var response = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 1,
        phoneNumber: MbWayFake.failed,
      ),
    );

    expect(response.status, MbWayRequestStatus.failed);
  });

  [
    (desc: 'success', phone: MbWayFake.success),
    (desc: 'failed', phone: MbWayFake.failed),
    (desc: 'userDeclines', phone: MbWayFake.userDeclines),
    (desc: 'unableToComplete', phone: MbWayFake.unableToComplete),
  ].forEach((testCase) {
    test('when a request is made it roundtrips orderId and amount [${testCase.desc}]', () async {
      final client = Tester.createClient();
      final orderId = Tester.generateOrderId();
      final amount = Tester.generateAmount();

      var response = await client.requestPayment(
        MbWayPayment(
          orderId: orderId,
          amount: amount,
          phoneNumber: testCase.phone,
        ),
      );

      expect(
        response.amount,
        amount,
        reason: 'The amount must be the same as the payment request.',
      );
      expect(
        response.orderId,
        orderId,
        reason: 'The orderId must be the same as the payment request.',
      );
    });
  });
}
