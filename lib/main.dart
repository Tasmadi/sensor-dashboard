import 'package:flutter/material.dart';

import 'utils/app_routes.dart';
import 'utils/app_strings.dart';
import 'views/biometric_lock_screen.dart';
import 'views/compass_screen.dart';
import 'views/dashboard_screen.dart';
import 'views/light_meter_screen.dart';
import 'views/map_screen.dart';
import 'views/nfc_reader_screen.dart';
import 'views/sensor_details_screen.dart';
import 'views/splash_screen.dart';
import 'views/step_counter_screen.dart';

void main() {
  runApp(SensorDashboardApp());
}

class SensorDashboardApp extends StatelessWidget {
  SensorDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Ray',
        scaffoldBackgroundColor: Color(0xfff5f7fb),
        primaryColor: Color(0xff2563eb),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xff2563eb),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (context) => SplashScreen(),
        AppRoutes.biometric: (context) => BiometricLockScreen(),
        AppRoutes.dashboard: (context) => DashboardScreen(),
        AppRoutes.compass: (context) => CompassScreen(),
        AppRoutes.map: (context) => MapScreen(),
        AppRoutes.lightMeter: (context) => LightMeterScreen(),
        AppRoutes.stepCounter: (context) => StepCounterScreen(),
        AppRoutes.nfcReader: (context) => NfcReaderScreen(),
        AppRoutes.sensorDetails: (context) => SensorDetailsScreen(),
      },
    );
  }
}
