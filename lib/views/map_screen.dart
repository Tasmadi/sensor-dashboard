import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/location_info.dart';
import '../services/service_locator.dart';
import '../utils/app_colors.dart';

class MapScreen extends StatefulWidget {
  MapScreen({super.key});

  @override
  State<MapScreen> createState() {
    return _MapScreenState();
  }
}

class _MapScreenState extends State<MapScreen> {
  LocationInfo locationInfo = LocationInfo.defaultLocation();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadLocation();
  }

  Future<void> loadLocation() async {
    setState(() {
      isLoading = true;
    });

    LocationInfo result =
        await ServiceLocator.locationService.getCurrentLocation();

    setState(() {
      locationInfo = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    LatLng point = LatLng(
      locationInfo.latitude,
      locationInfo.longitude,
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('نقشه و موقعیت مکانی'),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(18),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: 18),
              _buildMap(point),
              SizedBox(height: 18),
              _buildInfoCard(),
              SizedBox(height: 12),
              _buildRefreshButton(),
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
            Icons.location_on,
            color: Colors.white,
            size: 38,
          ),
          SizedBox(height: 14),
          Text(
            'GPS Location',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'در این صفحه موقعیت مکانی دستگاه دریافت و روی نقشه نمایش داده می‌شود.',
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

  Widget _buildMap(LatLng point) {
    return Container(
      height: 330,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : FlutterMap(
              options: MapOptions(
                initialCenter: point,
                initialZoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                      'ir.sharifmp.sensor_dashboard',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 60,
                      height: 60,
                      child: Icon(
                        Icons.location_pin,
                        color: AppColors.danger,
                        size: 46,
                      ),
                    ),
                  ],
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
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                locationInfo.available ? Icons.gps_fixed : Icons.gps_off,
                color: locationInfo.available
                    ? AppColors.success
                    : AppColors.warning,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  locationInfo.available
                      ? 'موقعیت فعلی دریافت شد'
                      : 'موقعیت پیش‌فرض نمایش داده می‌شود',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildLocationRow(
            title: 'Latitude',
            value: locationInfo.latitude.toStringAsFixed(6),
          ),
          _buildLocationRow(
            title: 'Longitude',
            value: locationInfo.longitude.toStringAsFixed(6),
          ),
          _buildLocationRow(
            title: 'Accuracy',
            value: '${locationInfo.accuracy.toStringAsFixed(1)} m',
          ),
          SizedBox(height: 8),
          Text(
            locationInfo.message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow({
    required String title,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 13,
              ),
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textDark,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: loadLocation,
        icon: Icon(Icons.refresh),
        label: Text('دریافت مجدد موقعیت'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
