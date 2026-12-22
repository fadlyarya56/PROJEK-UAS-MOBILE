import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/currency_formatter.dart';
import 'package:projek_uas_mobile/core/theme_toggle_button.dart';
import 'package:projek_uas_mobile/features/receipt/receipt_controller.dart';

/// Halaman struk transaksi dan tombol bagikan PDF (F5).
class ReceiptPage extends GetView<ReceiptController> {
  const ReceiptPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Transaksi'),
        actions: const [ThemeToggleButton()],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.value != null) {
          return Center(child: Text(controller.errorMessage.value!));
        }

        final sale = controller.sale.value;
        if (sale == null) {
          return const Center(child: Text('Struk kosong.'));
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      children: [
                        const Center(
                          child: Text(
                            'LARISMANIS',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Center(child: Text('Transaksi #${sale.id ?? '-'}')),
                        Center(child: Text(sale.createdAt)),
                        const Divider(height: 24),
                        ...sale.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.productName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${item.qty} x ${CurrencyFormatter.format(item.price)}',
                                      ),
                                    ],
                                  ),
                                ),
                                Text(CurrencyFormatter.format(item.subtotal)),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        _summaryRow(
                          'Total',
                          CurrencyFormatter.format(sale.total),
                          true,
                        ),
                        _summaryRow(
                          'Bayar',
                          CurrencyFormatter.format(sale.paid),
                          false,
                        ),
                        _summaryRow(
                          'Kembalian',
                          CurrencyFormatter.format(sale.changeAmount),
                          true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => ElevatedButton.icon(
                  icon: const Icon(Icons.share),
                  label: Text(
                    controller.isSharing.value
                        ? 'Menyiapkan PDF...'
                        : 'Bagikan Struk PDF',
                  ),
                  onPressed:
                      controller.isSharing.value ? null : controller.sharePdf,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _summaryRow(String label, String value, bool bold) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
