class LocationInfo {
  double latitude;
  double longitude;
  double accuracy;
  bool available;
  String message;

  LocationInfo({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.available,
    required this.message,
  });

  factory LocationInfo.fromMap(Map<dynamic, dynamic> map) {
    return LocationInfo(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0,
      available: map['available'] == true,
      message: map['message']?.toString() ?? '',
    );
  }

  factory LocationInfo.defaultLocation() {
    return LocationInfo(
      latitude: 35.7036,
      longitude: 51.3515,
      accuracy: 0,
      available: false,
      message: 'موقعیت فعلی در دسترس نیست؛ موقعیت پیش‌فرض نمایش داده می‌شود.',
    );
  }
}
