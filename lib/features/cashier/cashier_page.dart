import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/app_theme.dart';
import 'package:projek_uas_mobile/core/currency_formatter.dart';
import 'package:projek_uas_mobile/features/cashier/cashier_controller.dart';
import 'package:projek_uas_mobile/features/products/product_controller.dart';

/// Halaman Kasir (Tab Kasir - F2, F3, F4).
class CashierPage extends StatefulWidget {
  const CashierPage({super.key});

  @override
  State<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends State<CashierPage> {
  final TextEditingController _payController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  late final CashierController _cashierController;
  late final ProductController _productController;

  @override
  void initState() {
    super.initState();
    _cashierController = Get.find<CashierController>();
    _productController = Get.find<ProductController>();
  }

  @override
  void dispose() {
    _payController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LarisManis • Kasir'),
        actions: [
          IconButton(
            tooltip: 'Scan Barcode',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _cashierController.scanBarcodeToCart,
          ),
          IconButton(
            tooltip: 'Kosongkan Keranjang',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () {
              _cashierController.clearCart();
              _payController.clear();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {});
                      _cashierController.searchQuery.value = value.trim();
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari produk untuk dipilih...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                                _cashierController.searchQuery.value = '';
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _cashierController.scanBarcodeToCart,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan'),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Obx(() {
              final query = _cashierController.searchQuery.value.toLowerCase();
              final filtered = _productController.products.where((p) {
                if (query.isEmpty) return true;
                return p.name.toLowerCase().contains(query) ||
                    (p.barcode?.toLowerCase().contains(query) ?? false);
              }).toList();

              if (_productController.products.isEmpty) {
                return const Center(
                  child: Text('Belum ada produk. Tambah di tab Produk dulu.'),
                );
              }
              if (filtered.isEmpty) {
                return const Center(
                  child: Text('Produk tidak ditemukan.'),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final product = filtered[index];
                  return Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      title: Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${CurrencyFormatter.format(product.price)} • Stok: ${product.stock}',
                      ),
                      trailing: FilledButton.tonalIcon(
                        onPressed: product.stock > 0
                            ? () => _cashierController.addToCart(product)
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
          const Divider(height: 1, thickness: 1.5),
          Expanded(
            flex: 6,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keranjang Belanja',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Obx(() {
                      if (_cashierController.cartItems.isEmpty) {
                        return Center(
                          child: Text(
                            'Keranjang masih kosong',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: _cashierController.cartItems.length,
                        itemBuilder: (context, index) {
                          final item = _cashierController.cartItems[index];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.product.name),
                            subtitle: Text(
                              '${item.qty} x ${CurrencyFormatter.format(item.product.price)} = ${CurrencyFormatter.format(item.subtotal)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () =>
                                      _cashierController.decrementQty(index),
                                ),
                                Text(
                                  '${item.qty}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () =>
                                      _cashierController.incrementQty(index),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }),
                  ),
                  const Divider(height: 12),
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(
                            _cashierController.totalAmount,
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _payController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: _cashierController.setPaidAmount,
                    decoration: const InputDecoration(
                      labelText: 'Uang Bayar (Rp)',
                      prefixText: 'Rp ',
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Kembalian'),
                        Text(
                          CurrencyFormatter.format(
                            _cashierController.changeAmount,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => ElevatedButton(
                      onPressed: _cashierController.isProcessing.value
                          ? null
                          : () async {
                              final ok = await _cashierController.checkout();
                              if (ok && mounted) {
                                _payController.clear();
                              }
                            },
                      child: _cashierController.isProcessing.value
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'BAYAR & CETAK STRUK',
                              style: TextStyle(fontWeight: FontWeight.bold),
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
