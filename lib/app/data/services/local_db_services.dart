import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';

class LocalDbService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kasir_sederhana.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            price INTEGER NOT NULL,
            stock INTEGER NOT NULL,
            description TEXT,
            image_url TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            total_amount INTEGER NOT NULL,
            paid_amount INTEGER NOT NULL,
            change_amount INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS transactions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              date TEXT NOT NULL,
              total_amount INTEGER NOT NULL,
              paid_amount INTEGER NOT NULL,
              change_amount INTEGER NOT NULL
            )
          ''');
        }
      },
    );
  }

  // ==================== PRODUK ====================

  Future<List<ProductModel>> getProducts() async {
    final db = await database;
    final maps = await db.query('products', orderBy: 'id DESC');
    return maps.map((e) => ProductModel.fromMap(e)).toList();
  }

  Future<int> insertProduct(ProductModel product) async {
    final db = await database;
    final data = product.toMap()..remove('id');
    return await db.insert(
      'products',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateProduct(ProductModel product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearProducts() async {
    final db = await database;
    await db.delete('products');
  }

  // ==================== TRANSAKSI / LAPORAN ====================

  // ✅ KODE YANG BENAR
Future<int> saveTransaction(
  TransactionModel trx,
  List<Map<String, dynamic>> soldItems,
) async {
  final db = await database;
  return await db.transaction((txn) async {
    final trxData = trx.toMap()..remove('id');
    final trxId = await txn.insert('transactions', trxData);

    for (final item in soldItems) {
      final newStock = (item['current_stock'] as int) - (item['qty'] as int);
      await txn.update(
        'products',
        {'stock': newStock < 0 ? 0 : newStock},
        where: 'id = ?',
        whereArgs: [item['id']],
      );
    }
    return trxId;
  });
}

  // ✅ Method yang sebelumnya belum ada:
  Future<List<TransactionModel>> getTransactions({String? datePrefix}) async {
    final db = await database;
    final maps = datePrefix != null
        ? await db.query(
            'transactions',
            where: 'date LIKE ?',
            whereArgs: ['$datePrefix%'],
            orderBy: 'id DESC',
          )
        : await db.query('transactions', orderBy: 'id DESC');

    return maps.map((e) => TransactionModel.fromMap(e)).toList();
  }
}