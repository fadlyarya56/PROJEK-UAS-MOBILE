import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/app_routes.dart';
import 'package:projek_uas_mobile/core/app_theme.dart';
import 'package:projek_uas_mobile/features/products/product_controller.dart';
import 'package:projek_uas_mobile/models/product.dart';

/// Halaman tambah atau ubah data produk.
class ProductFormPage extends StatefulWidget {
  const ProductFormPage({
    super.key,
    this.product,
    this.initialBarcode,
  });

  /// Diisi jika membuka halaman dalam mode ubah produk.
  final Product? product;

  /// Barcode awal jika dibuka setelah scan barcode yang belum terdaftar.
  final String? initialBarcode;

  bool get isEditing => product != null;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _barcodeController;
  late final ProductController _controller;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<ProductController>();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product != null ? product.price.toString() : '',
    );
    _stockController = TextEditingController(
      text: product != null ? product.stock.toString() : '0',
    );
    _barcodeController = TextEditingController(
      text: product?.barcode ?? widget.initialBarcode ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _scanBarcode() async {
    final scannedCode = await Get.toNamed<dynamic>(AppRoutes.scanner);
    if (scannedCode is String && scannedCode.isNotEmpty && mounted) {
      setState(() {
        _barcodeController.text = scannedCode;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final name = _nameController.text.trim();
    final price = int.parse(_priceController.text.trim());
    final stock = int.parse(_stockController.text.trim());
    final barcode = Product.normalizeBarcode(_barcodeController.text);

    final bool success;
    if (widget.isEditing) {
      final updated = widget.product!.copyWith(
        name: name,
        price: price,
        stock: stock,
        barcode: barcode,
        clearBarcode: barcode == null,
      );
      success = await _controller.updateProduct(updated);
    } else {
      final created = Product(
        name: name,
        price: price,
        stock: stock,
        barcode: barcode,
      );
      success = await _controller.addProduct(created);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Get.back(result: true);
    } else {
      final message =
          _controller.errorMessage.value ?? 'Gagal menyimpan produk.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final product = widget.product;
    if (product?.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${product!.name}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppTheme.dangerColor),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    final success = await _controller.deleteProduct(product!.id!);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      Get.back(result: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(_controller.errorMessage.value ?? 'Gagal menghapus produk.'),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Ubah Produk' : 'Tambah Produk'),
        actions: [
          if (widget.isEditing)
            IconButton(
              tooltip: 'Hapus Produk',
              icon: const Icon(Icons.delete_outline),
              onPressed: _isSaving ? null : _confirmDelete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Produk *',
                hintText: 'Contoh: Indomie Goreng',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama produk wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Harga Jual (Rp) *',
                hintText: 'Contoh: 3500',
                prefixText: 'Rp ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Harga wajib diisi';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Harga harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Stok *',
                hintText: 'Contoh: 24',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Stok wajib diisi';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null || parsed < 0) {
                  return 'Stok tidak boleh kurang dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _barcodeController,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Barcode (Opsional)',
                hintText: 'Ketik atau scan barcode',
                suffixIcon: IconButton(
                  tooltip: 'Scan Barcode',
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: _isSaving ? null : _scanBarcode,
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    )
                  : Text(widget.isEditing ? 'Simpan Perubahan' : 'Simpan Produk'),
            ),
          ],
        ),
      ),
    );
  }
}
