import 'dart:math';
import 'package:ifthenpay/ifthenpay.dart';
import 'mbway_fake.dart';

class Tester {
  static int generateOrderId() => Random().nextInt(10000);
  static double generateAmount() => Random().nextDouble();
  static MbWayClient createClient() => MbWayClient(http: MbWayFake());
}
