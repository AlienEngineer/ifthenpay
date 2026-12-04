import 'package:flutter_test/flutter_test.dart';
import 'package:ifthenpay/ifthenpay.dart';

import 'mbway_fake.dart';
import 'tester.dart';

void main() {
  test('check status of a unknown request id returns not found', () async {
    final client = Tester.createClient();

    var response = await client.checkStatus(
      MbWayPaymentRequest(
        requestId: 'non existent',
        orderId: 1,
        amount: 1,
        status: MbWayRequestStatus.waitingForUser,
      ),
    );

    expect(response.status, MbWayPaymentStatus.notFound);
  });

  test('check status of a request returns success', () async {
    final client = Tester.createClient();

    var request = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 12.25,
        phoneNumber: MbWayFake.success,
      ),
    );

    var response = await client.checkStatus(request);

    expect(response.status, MbWayPaymentStatus.success);
  });

  test('check status of a request declined by user returns declined by user', () async {
    final client = Tester.createClient();

    var request = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 12.25,
        phoneNumber: MbWayFake.userDeclines,
      ),
    );

    var response = await client.checkStatus(request);

    expect(response.status, MbWayPaymentStatus.declinedByUser);
  });

  test('check status of a request that timedout returns transaction expired', () async {
    final client = Tester.createClient();

    var request = await client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 12.25,
        phoneNumber: MbWayFake.timeout,
      ),
    );

    var response = await client.checkStatus(request);

    expect(response.status, MbWayPaymentStatus.transactionExpired);
  });

  test('check status of a unknown request id roundtrips the request id', () async {
    final client = Tester.createClient();

    var response = await client.checkStatus(
      MbWayPaymentRequest(
        requestId: 'non existent',
        orderId: 1,
        amount: 1,
        status: MbWayRequestStatus.waitingForUser,
      ),
    );

    expect(response.status, MbWayPaymentStatus.notFound);
    expect(response.requestId, 'non existent');
  });
}
