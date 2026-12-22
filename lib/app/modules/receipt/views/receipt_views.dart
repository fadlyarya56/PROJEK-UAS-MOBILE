import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/receipt_controller.dart';

class ReceiptView extends GetView<ReceiptController> {
  ReceiptView({super.key});

  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Struk Transaksi')),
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
                            'WARUNG BERKAH',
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
                                        '${item.qty} x ${_rupiah.format(item.price)}',
                                      ),
                                    ],
                                  ),
                                ),
                                Text(_rupiah.format(item.subtotal)),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        _summaryRow('Total', _rupiah.format(sale.total), true),
                        _summaryRow('Bayar', _rupiah.format(sale.paid), false),
                        _summaryRow(
                          'Kembalian',
                          _rupiah.format(sale.changeAmount),
                          true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Obx(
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