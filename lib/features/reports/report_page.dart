import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/app_routes.dart';
import 'package:projek_uas_mobile/core/app_theme.dart';
import 'package:projek_uas_mobile/core/currency_formatter.dart';
import 'package:projek_uas_mobile/features/auth/auth_controller.dart';
import 'package:projek_uas_mobile/features/reports/report_controller.dart';

/// Halaman Laporan Harian (Tab Laporan - F6).
class ReportPage extends GetView<ReportController> {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          if (Get.isRegistered<AuthController>())
            IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: () => Get.find<AuthController>().logout(),
            ),
        ],
      ),
      body: Column(
        children: [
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
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Omzet',
                              style: TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Obx(
                              () => Text(
                                CurrencyFormatter.format(
                                  controller.totalRevenue,
                                ),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.14),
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
                                  color: Colors.amber.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Obx(
                  () => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star_outline,
                          size: 18,
                          color: AppTheme.secondaryColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Barang terlaris: ${controller.topSellingLabel}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.sales.isEmpty) {
                return const Center(
                  child: Text('Belum ada transaksi pada tanggal ini.'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: controller.sales.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final sale = controller.sales[index];
                  final timeOnly = sale.createdAt.length >= 16
                      ? sale.createdAt.substring(11, 16)
                      : sale.createdAt;

                  return Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      onTap: () => Get.toNamed<dynamic>(
                        AppRoutes.receipt,
                        arguments: <String, dynamic>{'saleId': sale.id},
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.primaryColor.withValues(alpha: 0.1),
                        child: const Icon(
                          Icons.receipt_long,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      title: Text(
                        'Transaksi #${sale.id ?? '-'} (${sale.items.length} item)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Jam $timeOnly • Bayar: ${CurrencyFormatter.format(sale.paid)} • Kembali: ${CurrencyFormatter.format(sale.changeAmount)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        CurrencyFormatter.format(sale.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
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
