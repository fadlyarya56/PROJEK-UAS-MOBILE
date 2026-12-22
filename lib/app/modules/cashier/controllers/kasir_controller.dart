import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/local_db_services.dart';
import '../../products/controllers/product_controller.dart';

class KasirController extends GetxController {
  final LocalDbService _dbService = LocalDbService();

  var cartItems = <CartItemModel>[].obs;
  var paidAmount = 0.obs;
  var isProcessing = false.obs;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String formatRupiah(int amount) => currencyFormatter.format(amount);

  int get totalAmount =>
      cartItems.fold(0, (sum, item) => sum + item.subtotal);

  int get changeAmount =>
      paidAmount.value >= totalAmount ? paidAmount.value - totalAmount : 0;

  void addToCart(ProductModel product) {
    final index = cartItems.indexWhere((e) => e.product.id == product.id);
    if (index != -1) {
      if (cartItems[index].quantity < product.stock) {
        cartItems[index].quantity++;
        cartItems.refresh();
      } else {
        Get.snackbar('Stok Terbatas', 'Stok ${product.name} hanya tersisa ${product.stock}');
      }
    } else {
      if (product.stock > 0) {
        cartItems.add(CartItemModel(product: product, quantity: 1));
      } else {
        Get.snackbar('Stok Habis', '${product.name} sedang habis');
      }
    }
  }

  void incrementQty(int index) {
    final item = cartItems[index];
    if (item.quantity < item.product.stock) {
      item.quantity++;
      cartItems.refresh();
    } else {
      Get.snackbar('Stok Terbatas', 'Stok maksimal ${item.product.stock}');
    }
  }

  void decrementQty(int index) {
    final item = cartItems[index];
    if (item.quantity > 1) {
      item.quantity--;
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

  Future<void> checkout() async {
    if (cartItems.isEmpty) {
      Get.snackbar('Keranjang Kosong', 'Tambahkan produk terlebih dahulu');
      return;
    }
    if (paidAmount.value < totalAmount) {
      Get.snackbar('Pembayaran Kurang', 'Nominal bayar kurang dari total belanja');
      return;
    }

    isProcessing.value = true;
    try {
      final now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
      final trx = TransactionModel(
        date: now,
        totalAmount: totalAmount,
        paidAmount: paidAmount.value,
        changeAmount: changeAmount,
      );

      final soldItems = cartItems
          .map((item) => {
                'id': item.product.id,
                'qty': item.quantity,
                'current_stock': item.product.stock,
              })
          .toList();

      await _dbService.saveTransaction(trx, soldItems);

      // Refresh katalog produk agar stok terbaru langsung terupdate
      if (Get.isRegistered<ProductController>()) {
        await Get.find<ProductController>().fetchProducts();
      }

      final finalTotal = totalAmount;
      final finalPaid = paidAmount.value;
      final finalChange = changeAmount;

      clearCart();

      Get.defaultDialog(
        title: 'Transaksi Berhasil',
        middleText:
            'Total: ${formatRupiah(finalTotal)}\n'
            'Bayar: ${formatRupiah(finalPaid)}\n'
            'Kembalian: ${formatRupiah(finalChange)}',
        textConfirm: 'Selesai',
        confirmTextColor: Colors.white,
        onConfirm: () => Get.back(),
      );
    } catch (e) {
      Get.snackbar('Error', 'Gagal memproses transaksi: $e');
    } finally {
      isProcessing.value = false;
    }
  }
}