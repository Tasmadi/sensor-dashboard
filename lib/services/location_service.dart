import 'package:flutter/services.dart';

import '../models/location_info.dart';

class LocationService {
  MethodChannel locationChannel = MethodChannel('sensor_dashboard/location');

  Future<LocationInfo> getCurrentLocation() async {
    try {
      Object? result = await locationChannel.invokeMethod(
        'getCurrentLocation',
      );

      if (result is Map) {
        return LocationInfo.fromMap(
          Map<dynamic, dynamic>.from(result),
        );
      }

      return LocationInfo.defaultLocation();
    } catch (error) {
      return LocationInfo.defaultLocation();
    }
  }
}
