import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../services/service_locator.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import '../utils/app_strings.dart';
import '../widgets/dashboard_card.dart';

class DashboardScreen extends StatefulWidget {
  DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() {
    return _DashboardScreenState();
  }
}

class _DashboardScreenState extends State<DashboardScreen> {
  double parallaxX = 0;
  double parallaxY = 0;

  StreamSubscription<AccelerometerEvent>? accelerometerSubscription;

  @override
  void initState() {
    super.initState();
    startParallax();
  }

  void startParallax() {
    accelerometerSubscription =
        ServiceLocator.dashboardPresenter.getAccelerometerStream().listen(
      (event) {
        setState(() {
          parallaxX = event.x * 3;
          parallaxY = event.y * 3;
        });
      },
      onError: (error) {},
    );
  }

  @override
  void dispose() {
    accelerometerSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            _buildParallaxBackground(),
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          SizedBox(height: 20),
                          Text(
                            'سنسورهای برنامه',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          SizedBox(height: 14),
                          _buildCards(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParallaxBackground() {
    return Positioned.fill(
      child: Transform.translate(
        offset: Offset(parallaxX, parallaxY),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xffdbeafe),
                Color(0xfff5f7fb),
                Color(0xffeef2ff),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 70,
                right: -50,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    color: Color(0x552563eb),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                left: -60,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: Color(0x3316a34a),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 8,
        bottom: 10,
      ),
      child: Row(
        children: [
          Icon(
            Icons.sensors,
            color: AppColors.primary,
            size: 30,
          ),
          Expanded(
            child: Text(
              AppStrings.dashboardTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Icon(
            Icons.motion_photos_on,
            color: AppColors.primary,
            size: 28,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.dashboard,
            color: Colors.white,
            size: 38,
          ),
          SizedBox(height: 18),
          Text(
            'داشبورد زنده سنسورها',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'پس‌زمینه این صفحه با حرکت گوشی تغییر می‌کند و داده‌های سنسورها به‌صورت زنده نمایش داده می‌شوند.',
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

  Widget _buildCards(BuildContext context) {
    return Column(
      children: [
        DashboardCard(
          title: 'قطب‌نما',
          description: 'نمایش جهت گوشی و درجه لحظه‌ای',
          icon: Icons.explore,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.compass);
          },
        ),
        DashboardCard(
          title: 'موقعیت مکانی و نقشه',
          description: 'دریافت GPS و نمایش موقعیت روی نقشه',
          icon: Icons.map,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.map);
          },
        ),
        DashboardCard(
          title: 'نور محیط',
          description: 'نمایش وضعیت نور و تغییر Theme',
          icon: Icons.light_mode,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.lightMeter);
          },
        ),
        DashboardCard(
          title: 'قدم‌شمار',
          description: 'نمایش تعداد قدم‌های کاربر',
          icon: Icons.directions_walk,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.stepCounter);
          },
        ),
        DashboardCard(
          title: 'خواندن NFC',
          description: 'خواندن تگ NFC و نمایش اطلاعات',
          icon: Icons.nfc,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.nfcReader);
          },
        ),
        DashboardCard(
          title: 'جزئیات سنسورها',
          description: 'نمایش سنسورهای حرکتی، نزدیکی، فشار و Shake',
          icon: Icons.sensors,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.sensorDetails);
          },
        ),
      ],
    );
  }
}
