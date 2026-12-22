import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/reports/report_controller.dart';
import 'package:projek_uas_mobile/repositories/transaction_repository.dart';

/// Binding GetX untuk fitur Laporan Harian.
class ReportBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TransactionRepository>()) {
      Get.lazyPut<TransactionRepository>(
        () => TransactionRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<ReportController>()) {
      Get.lazyPut<ReportController>(
        () => ReportController(
          transactionRepository: Get.find<TransactionRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
