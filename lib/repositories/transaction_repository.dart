import 'package:intl/intl.dart';
import 'package:projek_uas_mobile/core/database_helper.dart';
import 'package:projek_uas_mobile/models/cart_item.dart';
import 'package:projek_uas_mobile/models/sale.dart';
import 'package:projek_uas_mobile/models/sale_item.dart';

/// Exception saat nominal pembayaran kurang dari total belanja atau keranjang kosong.
class InvalidSaleException implements Exception {
  InvalidSaleException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Repository untuk menyimpan dan membaca transaksi penjualan dari SQLite.
class TransactionRepository {
  TransactionRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  /// Kontrak PRD Anggota 2: menyimpan transaksi, item, dan mengurangi stok
  /// dalam satu `db.transaction`. Mengembalikan `saleId`.
  Future<int> saveSale(List<CartItem> items, int paid) async {
    if (items.isEmpty) {
      throw InvalidSaleException('Keranjang belanja masih kosong.');
    }

    final total = items.fold<int>(0, (sum, item) => sum + item.subtotal);
    if (paid < total) {
      throw InvalidSaleException('Uang bayar kurang dari total belanja.');
    }

    final db = await _dbHelper.database;
    final createdAt = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final changeAmount = paid - total;

    return db.transaction((txn) async {
      final saleId = await txn.insert('sales', {
        'created_at': createdAt,
        'total': total,
        'paid': paid,
        'change_amount': changeAmount,
      });

      for (final item in items) {
        final productId = item.product.id;
        if (productId == null) {
          throw InvalidSaleException(
            'Produk "${item.product.name}" belum tersimpan di database.',
          );
        }

        // Ambil stok terkini di dalam transaksi agar akurat.
        final productRows = await txn.query(
          'products',
          columns: ['stock'],
          where: 'id = ?',
          whereArgs: [productId],
          limit: 1,
        );
        if (productRows.isEmpty) {
          throw InvalidSaleException(
            'Produk "${item.product.name}" tidak ditemukan.',
          );
        }

        final currentStock = (productRows.first['stock'] as num).toInt();
        if (item.qty > currentStock) {
          throw InvalidSaleException(
            'Stok "${item.product.name}" tidak mencukupi (sisa $currentStock).',
          );
        }

        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': productId,
          'product_name': item.product.name,
          'price': item.product.price,
          'qty': item.qty,
        });

        await txn.update(
          'products',
          {'stock': currentStock - item.qty},
          where: 'id = ?',
          whereArgs: [productId],
        );
      }

      return saleId;
    });
  }

  /// Kontrak PRD Anggota 2: mengambil satu transaksi beserta daftar itemnya.
  Future<Sale> getSale(int saleId) async {
    final db = await _dbHelper.database;
    final saleRows = await db.query(
      'sales',
      where: 'id = ?',
      whereArgs: [saleId],
      limit: 1,
    );
    if (saleRows.isEmpty) {
      throw StateError('Transaksi #$saleId tidak ditemukan.');
    }

    final itemRows = await db.query(
      'sale_items',
      where: 'sale_id = ?',
      whereArgs: [saleId],
      orderBy: 'id ASC',
    );
    final items = itemRows.map(SaleItem.fromMap).toList();
    return Sale.fromMap(saleRows.first, items: items);
  }

  /// Kontrak PRD Anggota 2: mengambil daftar transaksi pada tanggal tertentu
  /// beserta item-itemnya.
  Future<List<Sale>> getSalesByDate(DateTime date) async {
    final db = await _dbHelper.database;
    final prefix = DateFormat('yyyy-MM-dd').format(date);

    final saleRows = await db.query(
      'sales',
      where: 'created_at LIKE ?',
      whereArgs: ['$prefix%'],
      orderBy: 'id DESC',
    );

    if (saleRows.isEmpty) return const [];

    final sales = <Sale>[];
    for (final row in saleRows) {
      final saleId = (row['id'] as num).toInt();
      final itemRows = await db.query(
        'sale_items',
        where: 'sale_id = ?',
        whereArgs: [saleId],
        orderBy: 'id ASC',
      );
      sales.add(
        Sale.fromMap(row, items: itemRows.map(SaleItem.fromMap).toList()),
      );
    }
    return sales;
  }
}
