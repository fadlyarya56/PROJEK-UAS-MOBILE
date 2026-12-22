import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/products/product_binding.dart';
import 'package:projek_uas_mobile/features/products/product_form_page.dart';
import 'package:projek_uas_mobile/features/products/product_list_page.dart';
import 'package:projek_uas_mobile/features/scanner/scanner_page.dart';
import 'package:projek_uas_mobile/main.dart';
import 'package:projek_uas_mobile/models/product.dart';

/// Daftar nama route GetX aplikasi Kasir Warung.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String products = '/products';
  static const String productForm = '/product-form';
  static const String scanner = '/scanner';
}

/// Konfigurasi halaman dan binding GetX.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.home,
      page: () => const MainShell(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: AppRoutes.products,
      page: () => const ProductListPage(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: AppRoutes.productForm,
      page: () {
        final args = Get.arguments;
        if (args is Map<String, dynamic>) {
          return ProductFormPage(
            product: args['product'] as Product?,
            initialBarcode: args['initialBarcode'] as String?,
          );
        }
        return const ProductFormPage();
      },
      binding: ProductBinding(),
    ),
    GetPage(
      name: AppRoutes.scanner,
      page: () => const ScannerPage(),
    ),
  ];
}
