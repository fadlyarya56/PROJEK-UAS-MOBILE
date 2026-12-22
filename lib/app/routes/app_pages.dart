import 'package:get/get.dart';
import '../modules/products/bindings/product_bindings.dart';
import '../modules/products/views/product_view.dart';
import '../modules/report/bindings/report_binding.dart';
import '../modules/report/views/report_view.dart';
import 'app_routes.dart';
import '../modules/cashier/bindings/kasir_binding.dart'; 
import '../modules/cashier/views/kasir_view.dart';

class AppPages {
  static const initial = Routes.products;

  static final routes = [
    GetPage(
      name: Routes.products,
      page: () => const ProductView(),
      binding: ProductBinding(),
    ),
    GetPage(
      name: Routes.report,
      page: () => const ReportView(),
      binding: ReportBinding(),
    ),
    GetPage(
      name: Routes.cashier,
      page: () => KasirView(),
      binding: KasirBinding(),
    ),
  ];
}