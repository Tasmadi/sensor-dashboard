class SensorStatus {
  double accelerometerX;
  double accelerometerY;
  double accelerometerZ;

  double gyroscopeX;
  double gyroscopeY;
  double gyroscopeZ;

  bool shakeDetected;

  SensorStatus({
    required this.accelerometerX,
    required this.accelerometerY,
    required this.accelerometerZ,
    required this.gyroscopeX,
    required this.gyroscopeY,
    required this.gyroscopeZ,
    required this.shakeDetected,
  });

  factory SensorStatus.empty() {
    return SensorStatus(
      accelerometerX: 0,
      accelerometerY: 0,
      accelerometerZ: 0,
      gyroscopeX: 0,
      gyroscopeY: 0,
      gyroscopeZ: 0,
      shakeDetected: false,
    );
  }
}
