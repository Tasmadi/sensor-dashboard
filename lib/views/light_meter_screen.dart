import 'dart:async';

import 'package:flutter/material.dart';

import '../services/service_locator.dart';
import '../utils/app_colors.dart';

class LightMeterScreen extends StatefulWidget {
  LightMeterScreen({super.key});

  @override
  State<LightMeterScreen> createState() {
    return _LightMeterScreenState();
  }
}

class _LightMeterScreenState extends State<LightMeterScreen> {
  double lightValue = 0;
  bool sensorAvailable = true;

  StreamSubscription<double>? lightSubscription;

  @override
  void initState() {
    super.initState();
    startLightMeter();
  }

  void startLightMeter() {
    lightSubscription =
        ServiceLocator.dashboardPresenter.getLightStream().listen(
      (value) {
        setState(() {
          lightValue = value;

          if (value < 0) {
            sensorAvailable = false;
          } else {
            sensorAvailable = true;
          }
        });
      },
      onError: (error) {
        setState(() {
          sensorAvailable = false;
        });
      },
    );
  }

  @override
  void dispose() {
    lightSubscription?.cancel();
    super.dispose();
  }

  String getLightStatus() {
    if (!sensorAvailable) {
      return 'سنسور نور در این دستگاه در دسترس نیست';
    }

    if (lightValue < 30) {
      return 'محیط تاریک';
    } else if (lightValue < 300) {
      return 'نور متوسط';
    } else {
      return 'محیط روشن';
    }
  }

  String getAutoThemeName() {
    if (!sensorAvailable) {
      return 'Sensor Not Available';
    }

    if (lightValue < 30) {
      return 'Auto Theme: Dark Mode';
    } else if (lightValue < 300) {
      return 'Auto Theme: Normal Mode';
    } else {
      return 'Auto Theme: Bright Mode';
    }
  }

  String getAutoThemeDescription() {
    if (!sensorAvailable) {
      return 'سنسور نور روی این دستگاه یا شبیه‌ساز در دسترس نیست، اما برنامه بدون crash این حالت را مدیریت می‌کند.';
    }

    if (lightValue < 30) {
      return 'نور محیط کم است؛ بنابراین صفحه با حالت تیره‌تر نمایش داده می‌شود.';
    } else if (lightValue < 300) {
      return 'نور محیط در حالت عادی است؛ بنابراین تم صفحه در حالت استاندارد قرار دارد.';
    } else {
      return 'نور محیط زیاد است؛ بنابراین صفحه با حالت روشن‌تر و رنگ گرم نمایش داده می‌شود.';
    }
  }

  Color getThemeColor() {
    if (!sensorAvailable) {
      return AppColors.textGrey;
    }

    if (lightValue < 30) {
      return Color(0xff111827);
    } else if (lightValue < 300) {
      return AppColors.primary;
    } else {
      return AppColors.warning;
    }
  }

  Color getPageBackgroundColor() {
    if (!sensorAvailable) {
      return AppColors.background;
    }

    if (lightValue < 30) {
      return Color(0xff0f172a);
    } else if (lightValue < 300) {
      return AppColors.background;
    } else {
      return Color(0xfffffbeb);
    }
  }

  Color getCardColor() {
    if (!sensorAvailable) {
      return Colors.white;
    }

    if (lightValue < 30) {
      return Color(0xff1f2937);
    } else {
      return Colors.white;
    }
  }

  Color getPrimaryTextColor() {
    if (!sensorAvailable) {
      return AppColors.textDark;
    }

    if (lightValue < 30) {
      return Colors.white;
    } else {
      return AppColors.textDark;
    }
  }

  Color getSecondaryTextColor() {
    if (!sensorAvailable) {
      return AppColors.textGrey;
    }

    if (lightValue < 30) {
      return Color(0xffd1d5db);
    } else {
      return AppColors.textGrey;
    }
  }

  IconData getLightIcon() {
    if (!sensorAvailable) {
      return Icons.sensors_off;
    }

    if (lightValue < 30) {
      return Icons.dark_mode;
    } else if (lightValue < 300) {
      return Icons.wb_twilight;
    } else {
      return Icons.light_mode;
    }
  }

  @override
  Widget build(BuildContext context) {
    Color themeColor = getThemeColor();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: getPageBackgroundColor(),
        appBar: AppBar(
          title: Text('سنجش نور محیط'),
          backgroundColor: themeColor,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(themeColor),
              SizedBox(height: 28),
              _buildLightCircle(themeColor),
              SizedBox(height: 28),
              _buildInfoCard(themeColor),
              SizedBox(height: 16),
              _buildThemePreview(themeColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color themeColor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: themeColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            getLightIcon(),
            color: Colors.white,
            size: 38,
          ),
          SizedBox(height: 14),
          Text(
            'Light Meter',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'در این صفحه مقدار نور محیط خوانده می‌شود و ظاهر صفحه بر اساس شدت نور تغییر می‌کند.',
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

  Widget _buildLightCircle(Color themeColor) {
    return Container(
      width: 230,
      height: 230,
      decoration: BoxDecoration(
        color: getCardColor(),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.25),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            getLightIcon(),
            color: themeColor,
            size: 70,
          ),
          SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              sensorAvailable ? '${lightValue.toStringAsFixed(1)} lx' : '--',
              style: TextStyle(
                color: themeColor,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            getLightStatus(),
            style: TextStyle(
              color: getSecondaryTextColor(),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(Color themeColor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: getCardColor(),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.palette,
                color: themeColor,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  getAutoThemeName(),
                  style: TextStyle(
                    color: getPrimaryTextColor(),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            getAutoThemeDescription(),
            style: TextStyle(
              color: getSecondaryTextColor(),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemePreview(Color themeColor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: getCardColor(),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: themeColor.withOpacity(0.35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: themeColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.auto_awesome,
              color: themeColor,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'این بخش نشان می‌دهد که ظاهر صفحه به صورت خودکار بر اساس مقدار lux تغییر می‌کند.',
              style: TextStyle(
                color: getSecondaryTextColor(),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
