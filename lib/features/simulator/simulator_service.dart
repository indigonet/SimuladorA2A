import 'package:flutter/services.dart';

class SimulatorService {
  static const MethodChannel _channel =
      MethodChannel('app2app_channel');

  Future<String> startSale() async {
    try {
      final result = await _channel.invokeMethod('startSale', {
        "amount": 1200,
        "ticketNumber": "12345",
        "printOnPos": true,
      });

      return result;
    } on PlatformException catch (e) {
      return "ERROR: ${e.message}";
    }
  }
}
