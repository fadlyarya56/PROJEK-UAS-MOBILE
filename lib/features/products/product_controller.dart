import 'package:get/get.dart';
import 'package:projek_uas_mobile/models/product.dart';
import 'package:projek_uas_mobile/repositories/product_repository.dart';

/// Controller GetX untuk mengelola state katalog produk dan sinkronisasi.
class ProductController extends GetxController {
  ProductController({ProductRepository? repository})
      : _repository = repository ?? ProductRepository();

  final ProductRepository _repository;

  final RxList<Product> products = <Product>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProducts(syncRemote: true);
  }

  /// Memuat daftar produk dari SQLite dan opsional menyinkronkan ke Firestore.
  Future<void> loadProducts({String? query, bool syncRemote = false}) async {
    if (query != null) {
      searchQuery.value = query;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      if (syncRemote) {
        try {
          await _repository.syncWithRemote();
        } catch (_) {
          // Tetap tampilkan data SQLite lokal saat offline.
        }
      }
      final result = await _repository.getProducts(query: searchQuery.value);
      products.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Gagal memuat produk: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Kontrak untuk Anggota 2: mencari produk aktif berdasarkan barcode.
  Future<Product?> findByBarcode(String code) {
    return _repository.findByBarcode(code);
  }

  /// Menambahkan produk baru. Mengembalikan `true` jika berhasil.
  Future<bool> addProduct(Product product) async {
    errorMessage.value = null;
    try {
      await _repository.createProduct(product);
      await loadProducts();
      return true;
    } on DuplicateBarcodeException catch (e) {
      errorMessage.value = e.toString();
      return false;
    } catch (e) {
      errorMessage.value = 'Gagal menambahkan produk: $e';
      return false;
    }
  }

  /// Memperbarui produk yang sudah ada. Mengembalikan `true` jika berhasil.
  Future<bool> updateProduct(Product product) async {
    errorMessage.value = null;
    try {
      await _repository.updateProduct(product);
      await loadProducts();
      return true;
    } on DuplicateBarcodeException catch (e) {
      errorMessage.value = e.toString();
      return false;
    } catch (e) {
      errorMessage.value = 'Gagal memperbarui produk: $e';
      return false;
    }
  }

  /// Menghapus produk secara lunak (`is_active = 0`). Mengembalikan `true` jika berhasil.
  Future<bool> deleteProduct(int id) async {
    errorMessage.value = null;
    try {
      await _repository.deleteProduct(id);
      await loadProducts();
      return true;
    } catch (e) {
      errorMessage.value = 'Gagal menghapus produk: $e';
      return false;
    }
  }
}
