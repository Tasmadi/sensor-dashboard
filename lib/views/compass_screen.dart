import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../services/service_locator.dart';
import '../utils/app_colors.dart';

class CompassScreen extends StatefulWidget {
  CompassScreen({super.key});

  @override
  State<CompassScreen> createState() {
    return _CompassScreenState();
  }
}

class _CompassScreenState extends State<CompassScreen> {
  double degree = 0;
  String direction = 'North';

  bool sensorAvailable = true;
  bool hasReceivedData = false;

  StreamSubscription<MagnetometerEvent>? magnetometerSubscription;
  Timer? noDataTimer;

  @override
  void initState() {
    super.initState();
    startCompass();
  }

  void startCompass() {
    noDataTimer = Timer(Duration(seconds: 3), () {
      if (!hasReceivedData && mounted) {
        setState(() {
          sensorAvailable = false;
        });
      }
    });

    magnetometerSubscription =
        ServiceLocator.dashboardPresenter.getMagnetometerStream().listen(
      (event) {
        double angle = atan2(event.y, event.x);
        double calculatedDegree = angle * 180 / pi;

        if (calculatedDegree < 0) {
          calculatedDegree = calculatedDegree + 360;
        }

        setState(() {
          hasReceivedData = true;
          sensorAvailable = true;
          degree = calculatedDegree;
          direction = getDirection(calculatedDegree);
        });
      },
      onError: (error) {
        setState(() {
          sensorAvailable = false;
        });
      },
    );
  }

  String getDirection(double degree) {
    if (degree >= 315 || degree < 45) {
      return 'North';
    } else if (degree >= 45 && degree < 135) {
      return 'East';
    } else if (degree >= 135 && degree < 225) {
      return 'South';
    } else {
      return 'West';
    }
  }

  String getPersianDirection(String direction) {
    if (direction == 'North') {
      return 'شمال';
    } else if (direction == 'East') {
      return 'شرق';
    } else if (direction == 'South') {
      return 'جنوب';
    } else {
      return 'غرب';
    }
  }

  @override
  void dispose() {
    noDataTimer?.cancel();
    magnetometerSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('قطب‌نما'),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: 35),
              _buildCompass(),
              SizedBox(height: 30),
              _buildInfoCard(),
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
        color: sensorAvailable ? AppColors.primary : AppColors.warning,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            sensorAvailable ? Icons.explore : Icons.sensors_off,
            color: Colors.white,
            size: 36,
          ),
          SizedBox(height: 14),
          Text(
            sensorAvailable ? 'قطب‌نمای زنده' : 'قطب‌نما پشتیبانی نمی‌شود',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            sensorAvailable
                ? 'جهت گوشی با استفاده از سنسور مغناطیسی محاسبه و نمایش داده می‌شود.'
                : 'برای نمایش جهت واقعی، گوشی باید سنسور مغناطیس‌سنج یا Compass داشته باشد.',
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

  Widget _buildCompass() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: sensorAvailable ? _buildCompassBody() : _buildUnsupportedBody(),
    );
  }

  Widget _buildCompassBody() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 18,
          child: Text(
            'N',
            style: TextStyle(
              color: AppColors.danger,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Positioned(
          bottom: 18,
          child: Text(
            'S',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Positioned(
          right: 22,
          child: Text(
            'E',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Positioned(
          left: 22,
          child: Text(
            'W',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Transform.rotate(
          angle: degree * pi / 180,
          child: Icon(
            Icons.navigation,
            size: 95,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildUnsupportedBody() {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sensors_off,
            color: AppColors.warning,
            size: 70,
          ),
          SizedBox(height: 16),
          Text(
            'سنسور قطب‌نما در این دستگاه وجود ندارد.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: sensorAvailable ? _buildCompassInfo() : _buildUnsupportedInfo(),
    );
  }

  Widget _buildCompassInfo() {
    return Column(
      children: [
        Text(
          getPersianDirection(direction),
          style: TextStyle(
            color: AppColors.primaryDark,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            'Degree: ${degree.toStringAsFixed(0)}°',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(height: 12),
        Text(
          direction,
          style: TextStyle(
            color: AppColors.textGrey,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildUnsupportedInfo() {
    return Text(
      'قطب‌نما روی این دستگاه پشتیبانی نمی‌شود. برای نمایش جهت واقعی، گوشی باید سنسور مغناطیس‌سنج یا Compass داشته باشد. برنامه این حالت را بدون crash مدیریت می‌کند.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.textGrey,
        fontSize: 13,
        height: 1.7,
      ),
    );
  }
}
