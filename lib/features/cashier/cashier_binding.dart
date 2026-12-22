import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/cashier/cashier_controller.dart';
import 'package:projek_uas_mobile/repositories/transaction_repository.dart';

/// Binding GetX untuk fitur Kasir.
class CashierBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TransactionRepository>()) {
      Get.lazyPut<TransactionRepository>(
        () => TransactionRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<CashierController>()) {
      Get.lazyPut<CashierController>(
        () => CashierController(
          transactionRepository: Get.find<TransactionRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
