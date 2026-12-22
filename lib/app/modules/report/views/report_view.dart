import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/report_controllers.dart';

class ReportView extends GetView<ReportController> {
  const ReportView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Laporan Harian'),
        actions: [
          IconButton(
            tooltip: 'Pilih Tanggal',
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () => controller.pickDate(context),
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: controller.fetchDailyReport,
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Tanggal & Ringkasan Omzet
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tanggal Laporan',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      TextButton.icon(
                        onPressed: () => controller.pickDate(context),
                        icon: const Icon(Icons.date_range, size: 18),
                        label: Text(
                          controller.formattedDateDisplay,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Card Total Pendapatan
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Pendapatan',
                              style: TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Obx(
                              () => Text(
                                controller.formatRupiah(controller.totalRevenue),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Card Jumlah Transaksi
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Transaksi',
                              style: TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Obx(
                              () => Text(
                                '${controller.totalTransactions} Transaksi',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Daftar Riwayat Transaksi
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.transactions.isEmpty) {
                return const Center(
                  child: Text('Belum ada transaksi pada tanggal ini.'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.transactions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final trx = controller.transactions[index];
                  final timeOnly = trx.date.length >= 16
                      ? trx.date.substring(11, 16)
                      : trx.date;

                  return Card(
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        child: const Icon(Icons.receipt_long, color: Colors.blue),
                      ),
                      title: Text(
                        'Transaksi #${trx.id ?? '-'}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Jam $timeOnly • Bayar: ${controller.formatRupiah(trx.paidAmount)} • Kembali: ${controller.formatRupiah(trx.changeAmount)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        controller.formatRupiah(trx.totalAmount),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}