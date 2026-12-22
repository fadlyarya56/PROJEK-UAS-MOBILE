import 'package:flutter/foundation.dart';
import 'package:projek_uas_mobile/models/product.dart';
import 'package:projek_uas_mobile/repositories/product_repository.dart';

/// State management untuk katalog produk menggunakan [ChangeNotifier].
class ProductProvider extends ChangeNotifier {
  ProductProvider({ProductRepository? repository})
      : _repository = repository ?? ProductRepository();

  final ProductRepository _repository;

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  /// Memuat daftar produk dari repository dengan kata kunci pencarian opsional.
  Future<void> loadProducts({String? query}) async {
    if (query != null) {
      _searchQuery = query;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _repository.getProducts(query: _searchQuery);
    } catch (e) {
      _errorMessage = 'Gagal memuat produk: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mencari produk aktif berdasarkan kode barcode.
  Future<Product?> findByBarcode(String code) {
    return _repository.findByBarcode(code);
  }

  /// Menambahkan produk baru. Mengembalikan `true` jika berhasil.
  Future<bool> addProduct(Product product) async {
    _errorMessage = null;
    try {
      await _repository.createProduct(product);
      await loadProducts();
      return true;
    } on DuplicateBarcodeException catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan produk: $e';
      notifyListeners();
      return false;
    }
  }

  /// Memperbarui produk yang sudah ada. Mengembalikan `true` jika berhasil.
  Future<bool> updateProduct(Product product) async {
    _errorMessage = null;
    try {
      await _repository.updateProduct(product);
      await loadProducts();
      return true;
    } on DuplicateBarcodeException catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui produk: $e';
      notifyListeners();
      return false;
    }
  }

  /// Menghapus produk (soft delete). Mengembalikan `true` jika berhasil.
  Future<bool> deleteProduct(int id) async {
    _errorMessage = null;
    try {
      await _repository.deleteProduct(id);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
