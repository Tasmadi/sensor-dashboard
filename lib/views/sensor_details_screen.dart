import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../services/service_locator.dart';
import '../utils/app_colors.dart';
import '../widgets/sensor_value_card.dart';

class SensorDetailsScreen extends StatefulWidget {
  SensorDetailsScreen({super.key});

  @override
  State<SensorDetailsScreen> createState() {
    return _SensorDetailsScreenState();
  }
}

class _SensorDetailsScreenState extends State<SensorDetailsScreen> {
  double accelerometerX = 0;
  double accelerometerY = 0;
  double accelerometerZ = 0;

  double gyroscopeX = 0;
  double gyroscopeY = 0;
  double gyroscopeZ = 0;

  bool proximityAvailable = false;
  double proximityDistance = 0;
  double proximityMaxRange = 0;
  bool objectNear = false;
  String proximityMessage = '';

  bool pressureAvailable = false;
  double pressureValue = 0;
  double altitudeValue = 0;
  String pressureMessage = '';

  bool shakeDetected = false;

  StreamSubscription<AccelerometerEvent>? accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? gyroscopeSubscription;
  StreamSubscription<Map<String, dynamic>>? proximitySubscription;
  StreamSubscription<Map<String, dynamic>>? pressureSubscription;

  @override
  void initState() {
    super.initState();
    startSensors();
  }

  void startSensors() {
    accelerometerSubscription =
        ServiceLocator.dashboardPresenter.getAccelerometerStream().listen(
      (event) {
        bool shake = ServiceLocator.dashboardPresenter.checkShake(
          event.x,
          event.y,
          event.z,
        );

        setState(() {
          accelerometerX = event.x;
          accelerometerY = event.y;
          accelerometerZ = event.z;
          shakeDetected = shake;
        });
      },
      onError: (error) {},
    );

    gyroscopeSubscription =
        ServiceLocator.dashboardPresenter.getGyroscopeStream().listen(
      (event) {
        setState(() {
          gyroscopeX = event.x;
          gyroscopeY = event.y;
          gyroscopeZ = event.z;
        });
      },
      onError: (error) {},
    );

    proximitySubscription =
        ServiceLocator.dashboardPresenter.getProximityStream().listen(
      (data) {
        setState(() {
          proximityAvailable = data['available'] == true;
          proximityDistance = (data['distance'] as num?)?.toDouble() ?? 0;
          proximityMaxRange = (data['maxRange'] as num?)?.toDouble() ?? 0;
          objectNear = data['near'] == true;
          proximityMessage = data['message']?.toString() ?? '';
        });
      },
      onError: (error) {},
    );

    pressureSubscription =
        ServiceLocator.dashboardPresenter.getPressureStream().listen(
      (data) {
        setState(() {
          pressureAvailable = data['available'] == true;
          pressureValue = (data['pressure'] as num?)?.toDouble() ?? 0;
          altitudeValue = (data['altitude'] as num?)?.toDouble() ?? 0;
          pressureMessage = data['message']?.toString() ?? '';
        });
      },
      onError: (error) {},
    );
  }

  @override
  void dispose() {
    accelerometerSubscription?.cancel();
    gyroscopeSubscription?.cancel();
    proximitySubscription?.cancel();
    pressureSubscription?.cancel();
    super.dispose();
  }

  String formatValue(double value) {
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('جزئیات سنسورها'),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 18),
              Text(
                'Accelerometer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 12),
              SensorValueCard(
                title: 'محور X',
                value: formatValue(accelerometerX),
                icon: Icons.swap_horiz,
                color: AppColors.primary,
              ),
              SensorValueCard(
                title: 'محور Y',
                value: formatValue(accelerometerY),
                icon: Icons.swap_vert,
                color: AppColors.primary,
              ),
              SensorValueCard(
                title: 'محور Z',
                value: formatValue(accelerometerZ),
                icon: Icons.open_in_full,
                color: AppColors.primary,
              ),
              SizedBox(height: 18),
              Text(
                'Gyroscope',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 12),
              SensorValueCard(
                title: 'چرخش X',
                value: formatValue(gyroscopeX),
                icon: Icons.rotate_90_degrees_ccw,
                color: AppColors.success,
              ),
              SensorValueCard(
                title: 'چرخش Y',
                value: formatValue(gyroscopeY),
                icon: Icons.screen_rotation,
                color: AppColors.success,
              ),
              SensorValueCard(
                title: 'چرخش Z',
                value: formatValue(gyroscopeZ),
                icon: Icons.rotate_right,
                color: AppColors.success,
              ),
              SizedBox(height: 18),
              _buildShakeCard(),
              SizedBox(height: 18),
              Text(
                'Proximity & Barometer',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 12),
              SensorValueCard(
                title: 'Proximity',
                value: proximityAvailable
                    ? '${proximityDistance.toStringAsFixed(1)} cm'
                    : '--',
                icon: objectNear ? Icons.sensors : Icons.sensors_off,
                color: objectNear ? AppColors.warning : AppColors.primary,
              ),
              SensorValueCard(
                title: 'Pressure',
                value: pressureAvailable
                    ? '${pressureValue.toStringAsFixed(1)} hPa'
                    : '--',
                icon: Icons.compress,
                color: AppColors.success,
              ),
              SensorValueCard(
                title: 'Altitude',
                value: pressureAvailable
                    ? '${altitudeValue.toStringAsFixed(1)} m'
                    : '--',
                icon: Icons.terrain,
                color: AppColors.success,
              ),
              _buildExtraSensorNote(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.sensors,
            color: Colors.white,
            size: 36,
          ),
          SizedBox(height: 14),
          Text(
            'داده‌های زنده سنسورها',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'در این بخش مقدار شتاب‌سنج، ژیروسکوپ، تشخیص تکان، نزدیکی، فشار و ارتفاع نمایش داده می‌شود.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShakeCard() {
    Color cardColor =
        shakeDetected ? AppColors.warning : AppColors.primaryLight;
    Color iconColor = shakeDetected ? AppColors.warning : AppColors.primary;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: cardColor,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: cardColor.withOpacity(0.20),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.vibration,
              color: iconColor,
              size: 30,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shake Detection',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  shakeDetected
                      ? 'تکان شدید گوشی تشخیص داده شد.'
                      : 'تکان شدید تشخیص داده نشده است.',
                  style: TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtraSensorNote() {
    String proximityText = proximityAvailable
        ? '$proximityMessage\nMax Range: ${proximityMaxRange.toStringAsFixed(1)} cm'
        : 'Proximity sensor is not available on this device.';

    String pressureText = pressureAvailable
        ? pressureMessage
        : 'Barometer sensor is not available on this device.';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 6),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$proximityText\n$pressureText',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textGrey,
          fontSize: 13,
          height: 1.6,
        ),
      ),
    );
  }
}
