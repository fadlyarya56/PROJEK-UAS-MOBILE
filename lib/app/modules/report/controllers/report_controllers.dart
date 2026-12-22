import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/local_db_services.dart';

class ReportController extends GetxController {
  final LocalDbService _dbService = LocalDbService();

  var selectedDate = DateTime.now().obs;
  var transactions = <TransactionModel>[].obs;
  var isLoading = false.obs;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String formatRupiah(int amount) => currencyFormatter.format(amount);

  String get formattedDateQuery =>
      DateFormat('yyyy-MM-dd').format(selectedDate.value);

  String get formattedDateDisplay =>
      DateFormat('dd MMMM yyyy').format(selectedDate.value);

  int get totalRevenue =>
      transactions.fold(0, (sum, trx) => sum + trx.totalAmount);

  int get totalTransactions => transactions.length;

  @override
  void onInit() {
    super.onInit();
    fetchDailyReport();
  }

  Future<void> fetchDailyReport() async {
    isLoading.value = true;
    try {
      final data = await _dbService.getTransactions(
        datePrefix: formattedDateQuery,
      );
      transactions.assignAll(data);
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