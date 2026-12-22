import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/receipt/receipt_controller.dart';
import 'package:projek_uas_mobile/features/receipt/receipt_service.dart';
import 'package:projek_uas_mobile/repositories/transaction_repository.dart';

/// Binding GetX untuk halaman Struk.
class ReceiptBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<TransactionRepository>()) {
      Get.lazyPut<TransactionRepository>(
        () => TransactionRepository(),
        fenix: true,
      );
    }
    Get.lazyPut<ReceiptService>(() => ReceiptService());
    Get.lazyPut<ReceiptController>(
      () => ReceiptController(
        transactionRepository: Get.find<TransactionRepository>(),
        receiptService: Get.find<ReceiptService>(),
      ),
    );
  }
}
