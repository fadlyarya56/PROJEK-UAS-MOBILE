import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:projek_uas_mobile/models/sale.dart';
import 'package:projek_uas_mobile/repositories/transaction_repository.dart';

/// Controller GetX untuk Laporan Harian (F6).
class ReportController extends GetxController {
  ReportController({TransactionRepository? transactionRepository})
      : _transactionRepository =
            transactionRepository ?? TransactionRepository();

  final TransactionRepository _transactionRepository;

  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxList<Sale> sales = <Sale>[].obs;
  final RxBool isLoading = false.obs;

  String get formattedDateDisplay =>
      DateFormat('dd MMMM yyyy').format(selectedDate.value);

  int get totalRevenue => sales.fold<int>(0, (sum, sale) => sum + sale.total);

  int get totalTransactions => sales.length;

  /// Mengembalikan nama dan jumlah barang terlaris pada tanggal terpilih.
  String get topSellingLabel {
    final counts = <String, int>{};
    for (final sale in sales) {
      for (final item in sale.items) {
        counts[item.productName] = (counts[item.productName] ?? 0) + item.qty;
      }
    }
    if (counts.isEmpty) return '-';

    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final best = sorted.first;
    return '${best.key} (${best.value} terjual)';
  }

  @override
  void onInit() {
    super.onInit();
    fetchDailyReport();
  }

  Future<void> fetchDailyReport() async {
    isLoading.value = true;
    try {
      final data =
          await _transactionRepository.getSalesByDate(selectedDate.value);
      sales.assignAll(data);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat laporan harian: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != selectedDate.value) {
      selectedDate.value = picked;
      await fetchDailyReport();
    }
  }
}
