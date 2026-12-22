import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/product_model.dart';
import '../controllers/product_controller.dart';

class ProductView extends GetView<ProductController> {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Katalog Produk'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Kolom Pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: controller.onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter Kategori
          // ✅ KODE BARU (Sudah Diperbaiki)
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: controller.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = controller.categories[index];
                  return Obx(() {
                    final isSelected = controller.selectedCategory.value == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: isSelected,
                      onSelected: (_) => controller.onCategorySelected(cat),
                    );
                  });
                },
              ),
            ),

          const SizedBox(height: 8),

          // Grid Card Katalog
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.filteredProducts.isEmpty) {
                return const Center(
                  child: Text('Belum ada produk di katalog.'),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: controller.filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = controller.filteredProducts[index];
                  return _buildProductCard(context, product);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductFormDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Produk'),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, ProductModel product) {
    final isLowStock = product.stock <= 5;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showDetailBottomSheet(context, product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Area Gambar / Placeholder + Badge Kategori
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.blueGrey.shade50,
                child: Stack(
                  children: [
                    Center(
                      child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                          ? Image.network(
                              product.imageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                            )
                          : Icon(
                              Icons.inventory_2_outlined,
                              size: 48,
                              color: Colors.blueGrey.shade300,
                            ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.category,
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Area Info Harga, Nama, dan Stok
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    controller.formatRupiah(product.price),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Stok: ${product.stock}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isLowStock ? Colors.red : Colors.green.shade700,
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Sheet Detail Produk
  void _showDetailBottomSheet(BuildContext context, ProductModel product) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Wrap(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(label: Text(product.category)),
                    Text(
                      'Stok: ${product.stock}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: product.stock <= 5 ? Colors.red : Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.formatRupiah(product.price),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  (product.description == null || product.description!.isEmpty)
                      ? 'Tidak ada deskripsi tambahan.'
                      : product.description!,
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Get.back();
                          _showProductFormDialog(context, product: product);
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Get.back();
                          if (product.id != null) {
                            controller.deleteProduct(product.id!, product.name);
                          }
                        },
                        icon: const Icon(Icons.delete),
                        label: const Text('Hapus'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Form Dialog Tambah / Edit Produk
  void _showProductFormDialog(BuildContext context, {ProductModel? product}) {
    final isEdit = product != null;
    final nameC = TextEditingController(text: product?.name ?? '');
    final priceC = TextEditingController(text: product?.price.toString() ?? '');
    final stockC = TextEditingController(text: product?.stock.toString() ?? '');
    final descC = TextEditingController(text: product?.description ?? '');
    final selectedCat = (product?.category ?? 'Makanan').obs;

    Get.defaultDialog(
      title: isEdit ? 'Edit Produk' : 'Tambah Produk',
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: 'Nama Produk'),
            ),
            TextField(
              controller: priceC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga (Rp)'),
            ),
            TextField(
              controller: stockC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: selectedCat.value,
                items: ['Makanan', 'Minuman', 'Snack', 'Umum']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => selectedCat.value = val ?? 'Umum',
                decoration: const InputDecoration(labelText: 'Kategori'),
              ),
            ),
            TextField(
              controller: descC,
              decoration: const InputDecoration(labelText: 'Deskripsi (Opsional)'),
            ),
          ],
        ),
      ),
      textConfirm: isEdit ? 'Simpan' : 'Tambah',
      textCancel: 'Batal',
      onConfirm: () {
        final name = nameC.text.trim();
        final price = int.tryParse(priceC.text.trim()) ?? 0;
        final stock = int.tryParse(stockC.text.trim()) ?? 0;
        if (name.isEmpty || price <= 0) {
          Get.snackbar('Validasi', 'Nama dan harga wajib diisi dengan benar');
          return;
        }

        final newProduct = ProductModel(
          id: product?.id,
          name: name,
          category: selectedCat.value,
          price: price,
          stock: stock,
          description: descC.text.trim(),
        );

        Get.back();
        if (isEdit) {
          controller.updateProduct(newProduct);
        } else {
          controller.addProduct(newProduct);
        }
      },
    );
  }
}