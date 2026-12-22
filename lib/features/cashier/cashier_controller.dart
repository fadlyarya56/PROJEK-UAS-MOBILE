import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/app_routes.dart';
import 'package:projek_uas_mobile/features/products/product_controller.dart';
import 'package:projek_uas_mobile/features/reports/report_controller.dart';
import 'package:projek_uas_mobile/models/cart_item.dart';
import 'package:projek_uas_mobile/models/product.dart';
import 'package:projek_uas_mobile/repositories/transaction_repository.dart';

/// Controller GetX untuk fitur Kasir & Transaksi (F3, F4).
class CashierController extends GetxController {
  CashierController({TransactionRepository? transactionRepository})
      : _transactionRepository =
            transactionRepository ?? TransactionRepository();

  final TransactionRepository _transactionRepository;

  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final RxInt paidAmount = 0.obs;
  final RxBool isProcessing = false.obs;
  final RxString searchQuery = ''.obs;

  int get totalAmount =>
      cartItems.fold<int>(0, (sum, item) => sum + item.subtotal);

  int get changeAmount =>
      paidAmount.value >= totalAmount ? paidAmount.value - totalAmount : 0;

  void addToCart(Product product) {
    final index = cartItems.indexWhere((e) => e.product.id == product.id);
    if (index != -1) {
      if (cartItems[index].qty < product.stock) {
        cartItems[index].qty++;
        cartItems.refresh();
      } else {
        Get.snackbar(
          'Stok Terbatas',
          'Stok ${product.name} hanya tersisa ${product.stock}',
        );
      }
    } else {
      if (product.stock > 0) {
        cartItems.add(CartItem(product: product, qty: 1));
      } else {
        Get.snackbar('Stok Habis', '${product.name} sedang habis');
      }
    }
  }

  void incrementQty(int index) {
    final item = cartItems[index];
    if (item.qty < item.product.stock) {
      item.qty++;
      cartItems.refresh();
    } else {
      Get.snackbar('Stok Terbatas', 'Stok maksimal ${item.product.stock}');
    }
  }

  void decrementQty(int index) {
    final item = cartItems[index];
    if (item.qty > 1) {
      item.qty--;
      cartItems.refresh();
    } else {
      cartItems.removeAt(index);
    }
  }

  void removeItem(int index) {
    cartItems.removeAt(index);
  }

  void clearCart() {
    cartItems.clear();
    paidAmount.value = 0;
  }

  void setPaidAmount(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    paidAmount.value = int.tryParse(cleaned) ?? 0;
  }

  /// Alur F2 dari Kasir: scan barcode -> ketemu masuk keranjang, belum ada buka form tambah produk.
  Future<void> scanBarcodeToCart() async {
    final code = await Get.toNamed<dynamic>(AppRoutes.scanner);
    if (code is! String || code.isEmpty) return;

    final productController = Get.find<ProductController>();
    final found = await productController.findByBarcode(code);

    if (found != null) {
      addToCart(found);
      Get.snackbar(
        'Ditambahkan',
        '${found.name} masuk ke keranjang',
        duration: const Duration(seconds: 1),
      );
    } else {
      final created = await Get.toNamed<dynamic>(
        AppRoutes.productForm,
        arguments: <String, dynamic>{'initialBarcode': code},
      );
      if (created == true) {
        final newlyCreated = await productController.findByBarcode(code);
        if (newlyCreated != null && newlyCreated.stock > 0) {
          addToCart(newlyCreated);
        }
      }
    }
  }

  /// Memproses pembayaran, menyimpan transaksi, mengurangi stok, dan membuka struk.
  Future<bool> checkout() async {
    if (cartItems.isEmpty) {
      Get.snackbar('Keranjang Kosong', 'Tambahkan produk terlebih dahulu');
      return false;
    }
    if (paidAmount.value < totalAmount) {
      Get.snackbar(
        'Pembayaran Kurang',
        'Uang bayar kurang dari total belanja',
      );
      return false;
    }

    isProcessing.value = true;
    try {
      final saleId = await _transactionRepository.saveSale(
        cartItems.toList(),
        paidAmount.value,
      );

      clearCart();

      if (Get.isRegistered<ProductController>()) {
        await Get.find<ProductController>().loadProducts();
      }
      if (Get.isRegistered<ReportController>()) {
        await Get.find<ReportController>().fetchDailyReport();
      }

      await Get.toNamed<dynamic>(
        AppRoutes.receipt,
        arguments: <String, dynamic>{'saleId': saleId},
      );
      return true;
    } on InvalidSaleException catch (e) {
      Get.snackbar('Transaksi Ditolak', e.message);
      return false;
    } catch (e) {
      Get.snackbar('Error', 'Gagal memproses transaksi: $e');
      return false;
    } finally {
      isProcessing.value = false;
    }
  }
}
