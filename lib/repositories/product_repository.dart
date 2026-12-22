import 'package:projek_uas_mobile/core/database_helper.dart';
import 'package:projek_uas_mobile/models/product.dart';

/// Exception saat barcode yang dimasukkan sudah dipakai produk aktif lain.
class DuplicateBarcodeException implements Exception {
  DuplicateBarcodeException(this.barcode);

  final String barcode;

  @override
  String toString() => 'Barcode "$barcode" sudah digunakan oleh produk lain.';
}

/// Repository untuk operasi CRUD dan pencarian produk di SQLite.
class ProductRepository {
  ProductRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  /// Mengambil daftar produk aktif, opsional difilter berdasarkan nama atau barcode.
  Future<List<Product>> getProducts({String? query}) async {
    final db = await _dbHelper.database;
    final trimmed = query?.trim() ?? '';

    final List<Map<String, dynamic>> rows;
    if (trimmed.isEmpty) {
      rows = await db.query(
        'products',
        where: 'is_active = 1',
        orderBy: 'name COLLATE NOCASE ASC',
      );
    } else {
      final pattern = '%$trimmed%';
      rows = await db.query(
        'products',
        where: 'is_active = 1 AND (name LIKE ? OR barcode LIKE ?)',
        whereArgs: [pattern, pattern],
        orderBy: 'name COLLATE NOCASE ASC',
      );
    }

    return rows.map(Product.fromMap).toList();
  }

  /// Mencari produk aktif berdasarkan kode barcode persis.
  Future<Product?> findByBarcode(String code) async {
    final normalized = Product.normalizeBarcode(code);
    if (normalized == null) return null;

    final db = await _dbHelper.database;
    final rows = await db.query(
      'products',
      where: 'is_active = 1 AND barcode = ?',
      whereArgs: [normalized],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  /// Menambahkan produk baru dan mengembalikan objek [Product] beserta `id`.
  Future<Product> createProduct(Product product) async {
    final db = await _dbHelper.database;
    final normalizedBarcode = Product.normalizeBarcode(product.barcode);

    if (normalizedBarcode != null) {
      await _ensureBarcodeUnique(normalizedBarcode);
    }

    final data = product.copyWith(
      barcode: normalizedBarcode,
      clearBarcode: normalizedBarcode == null,
      isActive: true,
    ).toMap()
      ..remove('id');

    final id = await db.insert('products', data);
    return product.copyWith(
      id: id,
      barcode: normalizedBarcode,
      clearBarcode: normalizedBarcode == null,
      isActive: true,
    );
  }

  /// Memperbarui data produk yang sudah ada.
  Future<void> updateProduct(Product product) async {
    if (product.id == null) {
      throw ArgumentError('ID produk wajib ada untuk memperbarui data.');
    }

    final db = await _dbHelper.database;
    final normalizedBarcode = Product.normalizeBarcode(product.barcode);

    if (normalizedBarcode != null) {
      await _ensureBarcodeUnique(normalizedBarcode, excludeId: product.id);
    }

    final data = product.copyWith(
      barcode: normalizedBarcode,
      clearBarcode: normalizedBarcode == null,
    ).toMap()
      ..remove('id');

    await db.update(
      'products',
      data,
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  /// Menghapus produk secara lunak dengan mengubah `is_active` menjadi `0`.
  Future<void> deleteProduct(int id) async {
    final db = await _dbHelper.database;
    await db.update(
      'products',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> _ensureBarcodeUnique(String barcode, {int? excludeId}) async {
    final db = await _dbHelper.database;
    final where = excludeId == null
        ? 'is_active = 1 AND barcode = ?'
        : 'is_active = 1 AND barcode = ? AND id != ?';
    final args = excludeId == null ? [barcode] : [barcode, excludeId];

    final existing = await db.query(
      'products',
      columns: ['id'],
      where: where,
      whereArgs: args,
      limit: 1,
    );

    if (existing.isNotEmpty) {
      throw DuplicateBarcodeException(barcode);
    }
  }
}
