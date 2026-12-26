import 'dart:async';

import 'package:flutter/material.dart';

import '../services/service_locator.dart';
import '../utils/app_colors.dart';

class StepCounterScreen extends StatefulWidget {
  StepCounterScreen({super.key});

  @override
  State<StepCounterScreen> createState() {
    return _StepCounterScreenState();
  }
}

class _StepCounterScreenState extends State<StepCounterScreen> {
  double stepCount = 0;
  bool sensorAvailable = true;
  bool waitingForData = true;

  StreamSubscription<double>? stepSubscription;
  Timer? noDataTimer;

  @override
  void initState() {
    super.initState();
    startStepCounter();
  }

  void startStepCounter() {
    noDataTimer = Timer(Duration(seconds: 5), () {
      if (waitingForData && mounted) {
        setState(() {
          waitingForData = false;
        });
      }
    });

    stepSubscription = ServiceLocator.dashboardPresenter.getStepStream().listen(
      (value) {
        setState(() {
          waitingForData = false;

          if (value < 0) {
            sensorAvailable = false;
          } else {
            sensorAvailable = true;
            stepCount = value;
          }
        });
      },
      onError: (error) {
        setState(() {
          waitingForData = false;
          sensorAvailable = false;
        });
      },
    );
  }

  @override
  void dispose() {
    noDataTimer?.cancel();
    stepSubscription?.cancel();
    super.dispose();
  }

  int getSteps() {
    if (!sensorAvailable) {
      return 0;
    }

    return stepCount.toInt();
  }

  double getDistance() {
    return getSteps() * 0.75 / 1000;
  }

  double getCalories() {
    return getSteps() * 0.04;
  }

  String getStepStatusText() {
    if (!sensorAvailable) {
      return 'سنسور قدم‌شمار در دسترس نیست';
    }

    if (waitingForData) {
      return 'در حال دریافت داده قدم‌شمار...';
    }

    if (getSteps() == 0) {
      return 'هنوز قدمی تشخیص داده نشده است';
    }

    return 'قدم';
  }

  String getStepNoteText() {
    if (!sensorAvailable) {
      return 'سنسور قدم‌شمار روی این دستگاه پشتیبانی نمی‌شود یا دسترسی Physical Activity برای برنامه فعال نیست. برای شمارش قدم‌ها، گوشی باید Step Counter یا Step Detector داشته باشد.';
    }

    if (waitingForData) {
      return 'اگر مقدار قدم‌ها هنوز نمایش داده نشده، چند قدم راه بروید و مطمئن شوید دسترسی Physical Activity برای برنامه فعال است.';
    }

    if (getSteps() == 0) {
      return 'سنسور قدم‌شمار فعال است، اما هنوز قدمی ثبت نشده است. چند قدم راه بروید تا مقدار قدم‌شمار به‌روزرسانی شود.';
    }

    return 'عدد قدم‌ها از سنسور قدم‌شمار دستگاه خوانده می‌شود و با حرکت کاربر به‌روزرسانی می‌شود.';
  }

  Color getMainColor() {
    if (!sensorAvailable) {
      return AppColors.warning;
    }

    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    Color mainColor = getMainColor();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('قدم‌شمار'),
          backgroundColor: mainColor,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(mainColor),
              SizedBox(height: 28),
              _buildStepCircle(mainColor),
              SizedBox(height: 24),
              _buildStats(mainColor),
              SizedBox(height: 18),
              _buildNoteCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color mainColor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: mainColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            sensorAvailable ? Icons.directions_walk : Icons.sensors_off,
            color: Colors.white,
            size: 38,
          ),
          SizedBox(height: 14),
          Text(
            sensorAvailable ? 'Step Counter' : 'قدم‌شمار پشتیبانی نمی‌شود',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            sensorAvailable
                ? 'در این صفحه تعداد قدم‌های کاربر با استفاده از سنسور قدم‌شمار دستگاه نمایش داده می‌شود.'
                : 'برای شمارش قدم‌ها، دستگاه باید Step Counter یا Step Detector داشته باشد و دسترسی فعالیت بدنی فعال باشد.',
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

  Widget _buildStepCircle(Color mainColor) {
    return Container(
      width: 235,
      height: 235,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: mainColor.withOpacity(0.22),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            sensorAvailable ? Icons.directions_walk : Icons.sensors_off,
            color: mainColor,
            size: 72,
          ),
          SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              sensorAvailable ? '${getSteps()}' : '--',
              style: TextStyle(
                color: mainColor,
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            getStepStatusText(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(Color mainColor) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'مسافت',
            value: sensorAvailable
                ? '${getDistance().toStringAsFixed(2)} km'
                : '--',
            icon: Icons.route,
            color: mainColor,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'کالری',
            value: sensorAvailable
                ? '${getCalories().toStringAsFixed(1)} kcal'
                : '--',
            icon: Icons.local_fire_department,
            color: mainColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 30,
          ),
          SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        getStepNoteText(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.primaryDark,
          fontSize: 13,
          height: 1.6,
        ),
      ),
    );
  }
}
