import 'package:flutter/material.dart';

import '../services/service_locator.dart';
import '../utils/app_colors.dart';

class NfcReaderScreen extends StatefulWidget {
  NfcReaderScreen({super.key});

  @override
  State<NfcReaderScreen> createState() {
    return _NfcReaderScreenState();
  }
}

class _NfcReaderScreenState extends State<NfcReaderScreen> {
  bool isLoading = true;
  bool isScanning = false;

  bool available = false;
  bool enabled = false;
  bool scanned = false;

  String tagId = '';
  String content = '';
  String technologies = '';

  @override
  void initState() {
    super.initState();
    checkNfc();
  }

  Future<void> checkNfc() async {
    setState(() {
      isLoading = true;
    });

    Map<String, dynamic> result =
        await ServiceLocator.nfcService.checkAvailability();

    setState(() {
      available = result['available'] == true;
      enabled = result['enabled'] == true;
      scanned = result['scanned'] == true;
      tagId = result['id']?.toString() ?? '';
      content = result['content']?.toString() ?? '';
      technologies = result['technologies']?.toString() ?? '';
      isLoading = false;
    });
  }

  Future<void> startScan() async {
    setState(() {
      isScanning = true;
      scanned = false;
      content = 'تگ NFC را به پشت گوشی نزدیک کنید...';
    });

    Map<String, dynamic> result = await ServiceLocator.nfcService.startScan();

    setState(() {
      available = result['available'] == true;
      enabled = result['enabled'] == true;
      scanned = result['scanned'] == true;
      tagId = result['id']?.toString() ?? '';
      content = result['content']?.toString() ?? '';
      technologies = result['technologies']?.toString() ?? '';
      isScanning = false;
    });
  }

  String getStatusText() {
    if (isLoading) {
      return 'در حال بررسی NFC...';
    }

    if (!available) {
      return 'این دستگاه NFC ندارد';
    }

    if (!enabled) {
      return 'NFC خاموش است';
    }

    if (scanned) {
      return 'تگ NFC خوانده شد';
    }

    if (isScanning) {
      return 'در حال اسکن...';
    }

    return 'NFC آماده است';
  }

  Color getStatusColor() {
    if (!available || !enabled) {
      return AppColors.warning;
    }

    if (scanned) {
      return AppColors.success;
    }

    return AppColors.primary;
  }

  IconData getStatusIcon() {
    if (!available || !enabled) {
      return Icons.nfc_outlined;
    }

    if (scanned) {
      return Icons.check_circle;
    }

    return Icons.nfc;
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor = getStatusColor();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('خواندن NFC'),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              _buildHeader(statusColor),
              SizedBox(height: 28),
              _buildNfcCircle(statusColor),
              SizedBox(height: 22),
              _buildScanButton(),
              SizedBox(height: 18),
              _buildResultCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color statusColor) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: statusColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            getStatusIcon(),
            color: Colors.white,
            size: 38,
          ),
          SizedBox(height: 14),
          Text(
            'NFC Reader',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'در این صفحه وضعیت NFC بررسی می‌شود و در صورت وجود تگ، شناسه و محتوای آن نمایش داده می‌شود.',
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

  Widget _buildNfcCircle(Color statusColor) {
    return Container(
      width: 225,
      height: 225,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.22),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          isLoading || isScanning
              ? CircularProgressIndicator(
                  color: statusColor,
                )
              : Icon(
                  getStatusIcon(),
                  color: statusColor,
                  size: 76,
                ),
          SizedBox(height: 18),
          Text(
            getStatusText(),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: available && enabled && !isScanning ? startScan : null,
        icon: Icon(Icons.nfc),
        label: Text(
          isScanning ? 'در حال اسکن...' : 'شروع خواندن NFC',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.textGrey.withOpacity(0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildResultRow(
            title: 'وضعیت',
            value: getStatusText(),
          ),
          _buildResultRow(
            title: 'Tag ID',
            value: tagId.isEmpty ? '--' : tagId,
          ),
          _buildResultRow(
            title: 'Technologies',
            value: technologies.isEmpty ? '--' : technologies,
          ),
          SizedBox(height: 12),
          Text(
            'Content',
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              content.isEmpty ? '--' : content,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow({
    required String title,
    required String value,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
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
          SizedBox(width: 12),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                textAlign: TextAlign.left,
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
