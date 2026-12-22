import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../data/models/product_model.dart';
import '../../../data/services/local_db_services.dart';

class ProductController extends GetxController {
  final LocalDbService _dbService = LocalDbService();

  var products = <ProductModel>[].obs;
  var filteredProducts = <ProductModel>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  var selectedCategory = 'Semua'.obs;

  final List<String> categories = ['Semua', 'Makanan', 'Minuman', 'Snack', 'Umum'];

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  String formatRupiah(int amount) => currencyFormatter.format(amount);

  Future<void> fetchProducts() async {
    isLoading.value = true;
    try {
      final data = await _dbService.getProducts();
      products.assignAll(data);
      applyFilter();
    } catch (e) {
      Get.snackbar('Error DB', 'Gagal memuat produk: $e');
      print('ERROR FETCH PRODUCTS: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void applyFilter() {
    filteredProducts.assignAll(
      products.where((item) {
        final matchCategory = selectedCategory.value == 'Semua' ||
            item.category == selectedCategory.value;
        final matchQuery = item.name
            .toLowerCase()
            .contains(searchQuery.value.toLowerCase());
        return matchCategory && matchQuery;
      }).toList(),
    );
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    applyFilter();
  }

  void onCategorySelected(String category) {
    selectedCategory.value = category;
    applyFilter();
  }

  Future<void> addProduct(ProductModel product) async {
    try {
      await _dbService.insertProduct(product);
      // Kembalikan filter ke 'Semua' agar produk baru langsung terlihat
      selectedCategory.value = 'Semua';
      searchQuery.value = '';
      await fetchProducts();
      Get.snackbar('Berhasil', 'Produk "${product.name}" ditambahkan ke katalog');
    } catch (e) {
      Get.snackbar('Error Simpan', 'Gagal menambah produk: $e');
      print('ERROR INSERT PRODUCT: $e');
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    try {
      await _dbService.updateProduct(product);
      await fetchProducts();
      Get.snackbar('Berhasil', 'Produk "${product.name}" diperbarui');
    } catch (e) {
      Get.snackbar('Error Update', 'Gagal memperbarui produk: $e');
      print('ERROR UPDATE PRODUCT: $e');
    }
  }

  Future<void> deleteProduct(int id, String name) async {
    try {
      await _dbService.deleteProduct(id);
      await fetchProducts();
      Get.snackbar('Terhapus', 'Produk "$name" dihapus dari katalog');
    } catch (e) {
      Get.snackbar('Error Hapus', 'Gagal menghapus produk: $e');
      print('ERROR DELETE PRODUCT: $e');
    }
  }
}