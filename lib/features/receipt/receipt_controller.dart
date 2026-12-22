import 'package:get/get.dart';
import 'package:projek_uas_mobile/features/receipt/receipt_service.dart';
import 'package:projek_uas_mobile/models/sale.dart';
import 'package:projek_uas_mobile/repositories/transaction_repository.dart';

/// Controller GetX untuk menampilkan dan membagikan struk transaksi (F5).
class ReceiptController extends GetxController {
  ReceiptController({
    TransactionRepository? transactionRepository,
    ReceiptService? receiptService,
  })  : _transactionRepository =
            transactionRepository ?? TransactionRepository(),
        _receiptService = receiptService ?? ReceiptService();

  final TransactionRepository _transactionRepository;
  final ReceiptService _receiptService;

  final Rxn<Sale> sale = Rxn<Sale>();
  final RxBool isLoading = true.obs;
  final RxBool isSharing = false.obs;
  final RxnString errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    final saleId = args is Map<String, dynamic> ? args['saleId'] as int? : null;
    if (saleId == null) {
      errorMessage.value = 'ID transaksi tidak ditemukan.';
      isLoading.value = false;
      return;
    }
    loadSale(saleId);
  }

  Future<void> loadSale(int saleId) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      sale.value = await _transactionRepository.getSale(saleId);
    } catch (e) {
      errorMessage.value = 'Gagal memuat struk: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sharePdf() async {
    final currentSale = sale.value;
    if (currentSale == null) return;

    isSharing.value = true;
    try {
      await _receiptService.sharePdf(currentSale);
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak bisa membagikan PDF: $e');
    } finally {
      isSharing.value = false;
    }
  }
}
