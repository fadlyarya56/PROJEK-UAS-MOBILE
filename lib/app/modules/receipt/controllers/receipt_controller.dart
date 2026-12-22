import 'package:get/get.dart';
import '../../../data/services/receipt_service.dart';

class ReceiptController extends GetxController {
  final ReceiptService _service = ReceiptService();

  late final String trxCode;
  late final String dateText;
  late final int total;
  late final int paid;
  late final int change;
  late final List> items;

  final isSharing = false.obs;

  @override
  void onInit() {
    super.onInit();
    final data = (Get.arguments as Map?) ?? {};

    trxCode = (data['trxCode'] ?? 'TRX-01').toString();
    dateText =
        (data['dateText'] ?? DateTime.now().toString().substring(0, 16))
            .toString();
    total = (data['total'] as int?) ?? 0;
    paid = (data['paid'] as int?) ?? 0;
    change = (data['change'] as int?) ?? (paid - total);
    items = ((data['items'] as List?) ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> sharePdf() async {
    try {
      isSharing.value = true;
      await _service.sharePdf(
        trxCode: trxCode,
        dateText: dateText,
        items: items,
        total: total,
        paid: paid,
        change: change,
      );
    } catch (e) {
      Get.snackbar('Gagal', 'Tidak bisa membagikan PDF: $e');
    } finally {
      isSharing.value = false;
    }
  }
}