import '../services/biometric_service.dart';

class BiometricPresenter {
  BiometricService biometricService;

  BiometricPresenter({
    required this.biometricService,
  });

  Future<bool> loginWithBiometric() async {
    bool available = await biometricService.isAvailable();

    if (!available) {
      return false;
    }

    bool result = await biometricService.authenticate();
    return result;
  }
}