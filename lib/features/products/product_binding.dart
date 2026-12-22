import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/products/product_controller.dart';
import 'package:projek_uas_mobile/repositories/product_repository.dart';

/// Binding GetX untuk mendaftarkan dependensi fitur Produk.
class ProductBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ProductRepository>()) {
      Get.lazyPut<ProductRepository>(() => ProductRepository(), fenix: true);
    }
    if (!Get.isRegistered<ProductController>()) {
      Get.lazyPut<ProductController>(
        () => ProductController(repository: Get.find<ProductRepository>()),
        fenix: true,
      );
    }
  }
}
