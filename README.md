# Sensor Dashboard

A Persian-language Flutter mobile dashboard for exploring device sensors and native Android APIs. Built as an educational mobile programming project at Sharif University of Technology.

## Features

- Biometric or device-credential lock, with a custom splash screen.
- Live motion dashboard using accelerometer, gyroscope and magnetometer streams.
- Compass, shake detection, light meter with automatic theme, and step counter.
- Proximity detection, pressure and estimated altitude.
- GPS location on an OpenStreetMap map, plus NFC availability and tag reading.
- Clear fallback messages when hardware, permissions or sensor data are unavailable.

## Screenshots

<p align="center">
  <img src="screenshots/q02_03_dashboard.png" width="220" alt="Dashboard">
  <img src="screenshots/q02_06_sensor_details_1.png" width="220" alt="Live sensor readings">
  <img src="screenshots/q02_08_light_meter_bright.png" width="220" alt="Light meter">
</p>
<p align="center">
  <img src="screenshots/q02_04_compass.png" width="220" alt="Compass fallback">
  <img src="screenshots/q02_09_step_counter.png" width="220" alt="Step counter">
  <img src="screenshots/q02_10_nfc_reader.png" width="220" alt="NFC reader">
</p>

## Architecture

| Layer | Responsibility |
| --- | --- |
| `lib/views/` | Screens and user interface |
| `lib/presenters/` | Presentation logic |
| `lib/services/` | Sensor streams, authentication, location and NFC |
| `lib/models/` | Sensor and location data |
| `lib/widgets/` | Reusable cards and UI elements |
| `android/app/src/main/kotlin/` | Android platform channels |

**Stack:** Flutter · Dart · Kotlin · sensors_plus · local_auth · flutter_map · latlong2 · Material UI

The Android native layer uses EventChannel for light, step, proximity and pressure sensor streams, and MethodChannel for location and NFC operations.

## Getting started

Install Flutter (Dart 3.4 or newer within the project's SDK constraint), Java 17, Android SDK 36 and the configured NDK. Connect an Android phone with the necessary sensors and enable the required permissions.

```bash
flutter pub get
flutter run
```

If needed on Linux/macOS, make the Gradle wrapper executable (`chmod +x android/gradlew`).

The physical device determines which sensors and biometric methods are available; an emulator may not provide every feature. Other platform scaffolds are included, but native hardware integrations target Android.

## Notes

Location is requested at runtime. Map tiles come from OpenStreetMap; a network connection is needed to load them. NFC and motion-related features depend on device hardware and permissions. This is a learning project, not a medical or safety-critical measuring instrument.
