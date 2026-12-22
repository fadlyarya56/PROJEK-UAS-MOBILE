import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/currency_formatter.dart';
import 'package:projek_uas_mobile/core/theme_toggle_button.dart';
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.storefront_rounded, size: 22),
            SizedBox(width: 10),
            Text('LarisManis'),
          ],
        ),
        actions: [
          const ThemeToggleButton(),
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
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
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
                      hintText: 'Cari produk atau barcode...',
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
                  icon: const Icon(Icons.qr_code_scanner, size: 18),
                  label: const Text('Scan'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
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
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 44,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada produk. Tambah di tab Produk dulu.',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }
              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    'Produk tidak ditemukan.',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final product = filtered[index];
                  final isOutOfStock = product.stock <= 0;
                  return Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      title: Text(
                        product.name,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${CurrencyFormatter.format(product.price)}  •  Stok: ${product.stock}',
                          style: TextStyle(
                            color: isOutOfStock
                                ? colorScheme.error
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      trailing: FilledButton.tonalIcon(
                        onPressed: isOutOfStock
                            ? null
                            : () => _cashierController.addToCart(product),
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        label: const Text('Pilih'),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Keranjang Belanja',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Obx(
                      () => Text(
                        '${_cashierController.cartItems.length} item',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 120,
                  child: Obx(() {
                    if (_cashierController.cartItems.isEmpty) {
                      return Center(
                        child: Text(
                          'Keranjang masih kosong',
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: _cashierController.cartItems.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _cashierController.cartItems[index];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            item.product.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${item.qty} x ${CurrencyFormatter.format(item.product.price)} = ${CurrencyFormatter.format(item.subtotal)}',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                            ),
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
                      Text(
                        'Total Belanja',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(
                          _cashierController.totalAmount,
                        ),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _payController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: _cashierController.setPaidAmount,
                        decoration: const InputDecoration(
                          labelText: 'Uang Bayar',
                          prefixText: 'Rp ',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Obx(
                      () => Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Kembalian',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(
                              _cashierController.changeAmount,
                            ),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Obx(
                  () => ElevatedButton.icon(
                    onPressed: _cashierController.isProcessing.value
                        ? null
                        : () async {
                            final ok = await _cashierController.checkout();
                            if (ok && mounted) {
                              _payController.clear();
                            }
                          },
                    icon: _cashierController.isProcessing.value
                        ? const SizedBox.shrink()
                        : const Icon(Icons.receipt_long_outlined),
                    label: _cashierController.isProcessing.value
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : const Text('BAYAR & CETAK STRUK'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
