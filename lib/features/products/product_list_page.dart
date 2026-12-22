import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/app_routes.dart';
import 'package:projek_uas_mobile/core/currency_formatter.dart';
import 'package:projek_uas_mobile/core/theme_toggle_button.dart';
import 'package:projek_uas_mobile/features/products/product_controller.dart';
import 'package:projek_uas_mobile/models/product.dart';

/// Halaman daftar dan pencarian katalog produk (Tab Produk - F1).
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final TextEditingController _searchController = TextEditingController();
  late final ProductController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ProductController>();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({Product? product, String? initialBarcode}) async {
    await Get.toNamed(
      AppRoutes.productForm,
      arguments: <String, dynamic>{
        'product': product,
        'initialBarcode': initialBarcode,
      },
    );
  }

  Future<void> _scanAndFindOrCreate() async {
    final code = await Get.toNamed<dynamic>(AppRoutes.scanner);
    if (code is! String || code.isEmpty || !mounted) return;

    final existing = await _controller.findByBarcode(code);
    if (!mounted) return;

    if (existing != null) {
      await _openForm(product: existing);
    } else {
      await _openForm(initialBarcode: code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Produk'),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: 'Scan Barcode',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _scanAndFindOrCreate,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {});
                _controller.loadProducts(query: value);
              },
              decoration: InputDecoration(
                hintText: 'Cari nama atau barcode...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                          _controller.loadProducts(query: '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (_controller.isLoading.value && _controller.products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (_controller.products.isEmpty) {
                final isSearching =
                    _controller.searchQuery.value.trim().isNotEmpty;
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSearching
                              ? Icons.search_off
                              : Icons.inventory_2_outlined,
                          size: 56,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isSearching
                              ? 'Produk tidak ditemukan'
                              : 'Belum ada produk di katalog',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isSearching
                              ? 'Coba kata kunci lain atau scan barcode baru.'
                              : 'Tekan tombol Tambah untuk mulai mengisi barang.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => _controller.loadProducts(syncRemote: true),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: _controller.products.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final product = _controller.products[index];
                    return _ProductCard(
                      product: product,
                      onTap: () => _openForm(product: product),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isOutOfStock = product.stock <= 0;
    final badgeColor = isOutOfStock ? colorScheme.error : colorScheme.primary;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      CurrencyFormatter.format(product.price),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                    if (product.barcode != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.qr_code,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            product.barcode!,
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Stok: ${product.stock}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
