import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Pengelola koneksi dan skema SQLite lokal untuk aplikasi Kasir Warung.
///
/// Menyediakan tabel `products`, `sales`, dan `sale_items` sesuai PRD.
class DatabaseHelper {
  DatabaseHelper._internal() : customPath = null;

  /// Instance singleton untuk penggunaan normal di aplikasi.
  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Konstruktor khusus untuk kebutuhan unit test (mis. in-memory database).
  DatabaseHelper.forTest({required String path}) : customPath = path;

  final String? customPath;
  Database? _database;

  static const String _databaseName = 'kasir_warung.db';
  static const int _databaseVersion = 2;

  /// Mengembalikan instance [Database] yang sudah terbuka.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = customPath ?? p.join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      dbPath,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        remote_id TEXT,
        barcode TEXT,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Barcode boleh NULL (banyak produk tanpa barcode), tetapi harus unik
    // di antara produk aktif jika diisi.
    await db.execute('''
      CREATE UNIQUE INDEX idx_products_active_barcode
      ON products(barcode)
      WHERE barcode IS NOT NULL AND is_active = 1
    ''');

    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        created_at TEXT NOT NULL,
        total INTEGER NOT NULL,
        paid INTEGER NOT NULL,
        change_amount INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sale_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        price INTEGER NOT NULL,
        qty INTEGER NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE products ADD COLUMN remote_id TEXT');
    }
  }

  /// Menutup koneksi database (berguna saat teardown di unit test).
  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
  }
}
