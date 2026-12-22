import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/auth/auth_controller.dart';

/// Binding GetX untuk fitur Autentikasi.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<AuthController>()) {
      Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    }
  }
}
