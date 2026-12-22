import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/auth/auth_binding.dart';
import 'package:projek_uas_mobile/features/auth/login_page.dart';
import 'package:projek_uas_mobile/features/cashier/cashier_binding.dart';
import 'package:projek_uas_mobile/features/products/product_binding.dart';
import 'package:projek_uas_mobile/features/products/product_form_page.dart';
import 'package:projek_uas_mobile/features/products/product_list_page.dart';
import 'package:projek_uas_mobile/features/receipt/receipt_binding.dart';
import 'package:projek_uas_mobile/features/receipt/receipt_page.dart';
import 'package:projek_uas_mobile/features/reports/report_binding.dart';
import 'package:projek_uas_mobile/features/scanner/scanner_page.dart';
import 'package:projek_uas_mobile/main.dart';
import 'package:projek_uas_mobile/models/product.dart';

/// Daftar nama route GetX aplikasi LarisManis.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String home = '/';
  static const String products = '/products';
  static const String productForm = '/product-form';
  static const String scanner = '/scanner';
  static const String receipt = '/receipt';
}

/// Konfigurasi halaman dan binding GetX.
class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainShell(),
      bindings: [
        AuthBinding(),
        ProductBinding(),
        CashierBinding(),
        ReportBinding(),
      ],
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
    GetPage(
      name: AppRoutes.receipt,
      page: () => const ReceiptPage(),
      binding: ReceiptBinding(),
    ),
  ];
}
