import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ifthenpay/ifthenpay.dart';

class MbWayClient {
  MbWayResponse requestPayment(MbWayPayment mbWayPayment) {
    return MbWayResponse(
      requestId: '1',
      orderId: mbWayPayment.orderId,
    );
  }
}

class MbWayResponse {
  final String requestId;
  final int orderId;

  MbWayResponse({
    required this.requestId,
    required this.orderId,
  });
}

void main() {
  test('requesting a new payment returns the request id', () {
    MbWayClient client = _createClient();

    var response = client.requestPayment(
      MbWayPayment(
        orderId: 1,
        amount: 1,
        phoneNumber: PhoneNumber(
          number: 9,
          countryCode: 351,
        ),
      ),
    );

    expect(response.requestId, '1');
  });

  test('requesting a new payment roundtrips the orderId', () {
    MbWayClient client = _createClient();

    final orderId = Random().nextInt(10000);
    var response = client.requestPayment(
      MbWayPayment(
        orderId: orderId,
        amount: 1,
        phoneNumber: PhoneNumber(
          number: 9,
          countryCode: 351,
        ),
      ),
    );

    expect(
      response.orderId,
      orderId,
      reason: 'The orderId must be the same as the payment request.',
    );
  });
}

MbWayClient _createClient() => MbWayClient();

/*
amount
Type:string
required
Example
decimal separator "."

mbWayKey
Type:string
required
Example
assigned by ifthenpay

mobileNumber
Type:string
required
Example
place the country code before the mobile number without any spaces (use '#'' to separate the country code from the mobile number - p.e. 351#912345678)

orderId
Type:string
max length:  
15
required
Example
payment identifier defined by the client (e.g., invoice number, order number, etc.)
maximum length of 15 characters

description
Type:string
max length:  
100
Example
maximum length of 100

email
Type:string
max length:  
100
Example
maximum length of 100 characters

notificationUrl
Type:string
max length:  
500
Example
optional URL that will receive a POST notification with the final status of the payment (paid, declined by the user or expired)
maximum length of 500 characters
for the request format and how to validate it, refer to the guide at https://ifthenpay.com/docs/en/guides/callback/

*/
