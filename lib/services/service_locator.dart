import '../presenters/biometric_presenter.dart';
import '../presenters/dashboard_presenter.dart';
import '../presenters/splash_presenter.dart';
import 'biometric_service.dart';
import 'location_service.dart';
import 'sensor_service.dart';
import 'nfc_service.dart';

class ServiceLocator {
  static BiometricService biometricService = BiometricService();
  static SensorService sensorService = SensorService();
  static LocationService locationService = LocationService();

  static SplashPresenter splashPresenter = SplashPresenter();

  static NfcService nfcService = NfcService();

  static BiometricPresenter biometricPresenter = BiometricPresenter(
    biometricService: biometricService,
  );

  static DashboardPresenter dashboardPresenter = DashboardPresenter(
    sensorService: sensorService,
  );
}
