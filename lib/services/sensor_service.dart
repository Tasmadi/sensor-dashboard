import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SensorService {
  EventChannel lightChannel = EventChannel('sensor_dashboard/light');
  EventChannel stepChannel = EventChannel('sensor_dashboard/steps');
  EventChannel proximityChannel = EventChannel('sensor_dashboard/proximity');
  EventChannel pressureChannel = EventChannel('sensor_dashboard/pressure');

  Stream<AccelerometerEvent> getAccelerometerStream() {
    return accelerometerEventStream();
  }

  Stream<GyroscopeEvent> getGyroscopeStream() {
    return gyroscopeEventStream();
  }

  Stream<MagnetometerEvent> getMagnetometerStream() {
    return magnetometerEventStream();
  }

  Stream<double> getLightStream() {
    return lightChannel.receiveBroadcastStream().map(
      (event) {
        return (event as num).toDouble();
      },
    );
  }

  Stream<double> getStepStream() {
    return stepChannel.receiveBroadcastStream().map(
      (event) {
        return (event as num).toDouble();
      },
    );
  }

  Stream<Map<String, dynamic>> getProximityStream() {
    return proximityChannel.receiveBroadcastStream().map(
      (event) {
        return Map<String, dynamic>.from(event as Map);
      },
    );
  }

  Stream<Map<String, dynamic>> getPressureStream() {
    return pressureChannel.receiveBroadcastStream().map(
      (event) {
        return Map<String, dynamic>.from(event as Map);
      },
    );
  }

  bool isShake(double x, double y, double z) {
    double force = x.abs() + y.abs() + z.abs();

    if (force > 30) {
      return true;
    }

    return false;
  }
}
