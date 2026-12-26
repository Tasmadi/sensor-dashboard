import 'package:local_auth/local_auth.dart';

class BiometricService {
  LocalAuthentication auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      bool supported = await auth.isDeviceSupported();
      bool canCheck = await auth.canCheckBiometrics;

      if (supported || canCheck) {
        return true;
      }

      return false;
    } catch (error) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      bool result = await auth.authenticate(
        localizedReason: 'برای ورود به داشبورد سنسورها احراز هویت کنید',
        options: AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      return result;
    } catch (error) {
      return false;
    }
  }
}