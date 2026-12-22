import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/modules/products/controllers/product_controller.dart';
import '../app/modules/cashier/controllers/kasir_controller.dart';

class KasirView extends GetView<KasirController> {
  KasirView({super.key});

  final ProductController productC = Get.find<ProductController>();
  final TextEditingController payC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan Keranjang',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () {
              controller.clearCart();
              payC.clear();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Bagian Atas: Pilih Produk dari Katalog SQLite
          Expanded(
            flex: 5,
            child: Obx(() {
              if (productC.products.isEmpty) {
                return const Center(
                  child: Text('Belum ada produk. Tambah di Katalog dulu.'),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: productC.products.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final product = productC.products[index];
                  return Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      title: Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${controller.formatRupiah(product.price)} • Stok: ${product.stock}',
                      ),
                      trailing: ElevatedButton.icon(
                        onPressed: product.stock > 0
                            ? () => controller.addToCart(product)
                            : null,
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        label: const Text('Pilih'),
                      ),
                    ),
                  );
                },
              );
            }),
          ),

          const Divider(height: 1, thickness: 2),

          // 2. Bagian Bawah: Keranjang Belanja & Checkout
          Expanded(
            flex: 6,
            child: Container(
              color: Colors.grey.shade50,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keranjang Belanja',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Obx(() {
                      if (controller.cartItems.isEmpty) {
                        return const Center(
                          child: Text('Keranjang masih kosong'),
                        );
                      }
                      return ListView.builder(
                        itemCount: controller.cartItems.length,
                        itemBuilder: (context, index) {
                          final item = controller.cartItems[index];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.product.name),
                            subtitle:
                                Text(controller.formatRupiah(item.subtotal)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () =>
                                      controller.decrementQty(index),
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () =>
                                      controller.incrementQty(index),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),
                  ),
                  const Divider(),
                  // Total Belanja
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          controller.formatRupiah(controller.totalAmount),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Input Nominal Bayar
                  TextField(
                    controller: payC,
                    keyboardType: TextInputType.number,
                    onChanged: controller.setPaidAmount,
                    decoration: const InputDecoration(
                      labelText: 'Uang Bayar (Rp)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Kembalian
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kembalian'),
                        Text(
                          controller.formatRupiah(controller.changeAmount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Tombol Proses Bayar
                  SizedBox(
                    width: double.infinity,
                    child: Obx(
                      () => ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: controller.isProcessing.value
                            ? null
                            : () async {
                                await controller.checkout();
                                if (controller.cartItems.isEmpty) {
                                  payC.clear();
                                }
                              },
                        child: controller.isProcessing.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text(
                                'PROSES TRANSAKSI',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}