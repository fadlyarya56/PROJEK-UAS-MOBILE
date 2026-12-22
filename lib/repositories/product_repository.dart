import 'package:projek_uas_mobile/core/database_helper.dart';
import 'package:projek_uas_mobile/models/product.dart';
import 'package:projek_uas_mobile/services/product_remote_service.dart';

/// Exception saat barcode yang dimasukkan sudah dipakai produk aktif lain.
class DuplicateBarcodeException implements Exception {
  DuplicateBarcodeException(this.barcode);

  final String barcode;

  @override
  String toString() => 'Barcode "$barcode" sudah digunakan oleh produk lain.';
}

/// Repository offline-first untuk CRUD produk (SQLite lokal + sinkron Firestore).
class ProductRepository {
  ProductRepository({
    DatabaseHelper? dbHelper,
    ProductRemoteService? remoteService,
  })  : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        _remoteService = remoteService ?? FirestoreProductService();

  final DatabaseHelper _dbHelper;
  final ProductRemoteService _remoteService;

  /// Mengambil daftar produk aktif dari SQLite, opsional difilter nama/barcode.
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

  /// Menambahkan produk ke SQLite lalu menyinkronkan ke Firestore jika tersedia.
  Future<Product> createProduct(Product product) async {
    final db = await _dbHelper.database;
    final normalizedBarcode = Product.normalizeBarcode(product.barcode);

    if (normalizedBarcode != null) {
      await _ensureBarcodeUnique(normalizedBarcode);
    }

    var saved = product.copyWith(
      barcode: normalizedBarcode,
      clearBarcode: normalizedBarcode == null,
      isActive: true,
    );

    final data = saved.toMap()..remove('id');
    final id = await db.insert('products', data);
    saved = saved.copyWith(id: id);

    if (_remoteService.isAvailable) {
      try {
        final remoteId = await _remoteService.createProduct(saved);
        await db.update(
          'products',
          {'remote_id': remoteId},
          where: 'id = ?',
          whereArgs: [id],
        );
        saved = saved.copyWith(remoteId: remoteId);
      } catch (_) {
        // Tetap simpan lokal meski sedang offline / gagal kirim ke Firestore.
      }
    }

    return saved;
  }

  /// Memperbarui produk di SQLite lalu menyinkronkan ke Firestore jika tersedia.
  Future<void> updateProduct(Product product) async {
    if (product.id == null) {
      throw ArgumentError('ID produk wajib ada untuk memperbarui data.');
    }

    final db = await _dbHelper.database;
    final normalizedBarcode = Product.normalizeBarcode(product.barcode);

    if (normalizedBarcode != null) {
      await _ensureBarcodeUnique(normalizedBarcode, excludeId: product.id);
    }

    final updated = product.copyWith(
      barcode: normalizedBarcode,
      clearBarcode: normalizedBarcode == null,
    );

    final data = updated.toMap()..remove('id');
    await db.update(
      'products',
      data,
      where: 'id = ?',
      whereArgs: [updated.id],
    );

    if (_remoteService.isAvailable) {
      try {
        if (updated.remoteId != null) {
          await _remoteService.updateProduct(updated);
        } else {
          final remoteId = await _remoteService.createProduct(updated);
          await db.update(
            'products',
            {'remote_id': remoteId},
            where: 'id = ?',
            whereArgs: [updated.id],
          );
        }
      } catch (_) {
        // Abaikan kegagalan jaringan agar operasi lokal tetap sukses.
      }
    }
  }

  /// Menghapus produk secara lunak (`is_active = 0`) di SQLite dan Firestore.
  Future<void> deleteProduct(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'products',
      columns: ['remote_id'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    final remoteId =
        rows.isNotEmpty ? rows.first['remote_id'] as String? : null;

    await db.update(
      'products',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );

    if (_remoteService.isAvailable && remoteId != null) {
      try {
        await _remoteService.deleteProduct(remoteId);
      } catch (_) {
        // Abaikan kegagalan jaringan agar hapus lokal tetap sukses.
      }
    }
  }

  /// Menyinkronkan data produk antara Firestore dan SQLite lokal.
  Future<void> syncWithRemote() async {
    if (!_remoteService.isAvailable) return;

    final db = await _dbHelper.database;

    // 1. Unggah produk lokal yang belum punya remote_id.
    final unsyncedRows = await db.query(
      'products',
      where: 'is_active = 1 AND remote_id IS NULL',
    );
    for (final row in unsyncedRows) {
      final localProduct = Product.fromMap(row);
      final remoteId = await _remoteService.createProduct(localProduct);
      await db.update(
        'products',
        {'remote_id': remoteId},
        where: 'id = ?',
        whereArgs: [localProduct.id],
      );
    }

    // 2. Tarik produk aktif dari Firestore ke SQLite.
    final remoteProducts = await _remoteService.fetchProducts();
    for (final remote in remoteProducts) {
      if (remote.remoteId == null) continue;
      final existing = await db.query(
        'products',
        columns: ['id'],
        where: 'remote_id = ?',
        whereArgs: [remote.remoteId],
        limit: 1,
      );

      final data = remote.toMap()..remove('id');
      if (existing.isEmpty) {
        await db.insert('products', data);
      } else {
        await db.update(
          'products',
          data,
          where: 'id = ?',
          whereArgs: [existing.first['id']],
        );
      }
    }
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
