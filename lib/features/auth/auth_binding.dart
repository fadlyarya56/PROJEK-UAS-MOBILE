import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/theme_controller.dart';
import 'package:projek_uas_mobile/features/auth/auth_controller.dart';

/// Binding GetX untuk fitur Autentikasi dan Tema aplikasi.
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ThemeController>()) {
      Get.put<ThemeController>(ThemeController(), permanent: true);
    }
    if (!Get.isRegistered<AuthController>()) {
      Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    }
  }
}
