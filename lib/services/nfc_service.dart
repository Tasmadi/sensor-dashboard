import 'package:flutter/services.dart';

class NfcService {
  MethodChannel nfcChannel = MethodChannel('sensor_dashboard/nfc');

  Future<Map<String, dynamic>> checkAvailability() async {
    try {
      Object? result = await nfcChannel.invokeMethod('isNfcAvailable');

      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }

      return getDefaultResult();
    } catch (error) {
      return getDefaultResult();
    }
  }

  Future<Map<String, dynamic>> startScan() async {
    try {
      Object? result = await nfcChannel.invokeMethod('startNfcScan');

      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }

      return getDefaultResult();
    } catch (error) {
      return getDefaultResult();
    }
  }

  Map<String, dynamic> getDefaultResult() {
    return {
      'available': false,
      'enabled': false,
      'scanned': false,
      'id': '',
      'content': 'NFC is not available.',
      'technologies': '',
    };
  }
}
