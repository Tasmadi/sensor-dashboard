import '../utils/app_routes.dart';

class SplashPresenter {
  Future<String> getNextRoute() async {
    await Future.delayed(Duration(seconds: 2));
    return AppRoutes.biometric;
  }
}