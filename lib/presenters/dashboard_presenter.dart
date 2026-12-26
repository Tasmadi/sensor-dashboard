import 'package:sensors_plus/sensors_plus.dart';

import '../services/sensor_service.dart';

class DashboardPresenter {
  SensorService sensorService;

  DashboardPresenter({
    required this.sensorService,
  });

  Stream<AccelerometerEvent> getAccelerometerStream() {
    return sensorService.getAccelerometerStream();
  }

  Stream<GyroscopeEvent> getGyroscopeStream() {
    return sensorService.getGyroscopeStream();
  }

  Stream<MagnetometerEvent> getMagnetometerStream() {
    return sensorService.getMagnetometerStream();
  }

  Stream<double> getLightStream() {
    return sensorService.getLightStream();
  }

  Stream<double> getStepStream() {
    return sensorService.getStepStream();
  }

  bool checkShake(double x, double y, double z) {
    return sensorService.isShake(x, y, z);
  }

  Stream<Map<String, dynamic>> getProximityStream() {
    return sensorService.getProximityStream();
  }

  Stream<Map<String, dynamic>> getPressureStream() {
    return sensorService.getPressureStream();
  }
}
