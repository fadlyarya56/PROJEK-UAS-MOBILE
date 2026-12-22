import 'package:flutter_test/flutter_test.dart';
import 'package:projek_uas_mobile/core/database_helper.dart';
import 'package:projek_uas_mobile/models/product.dart';
import 'package:projek_uas_mobile/repositories/product_repository.dart';
import 'package:projek_uas_mobile/services/product_remote_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeRemoteService implements ProductRemoteService {
  final Map<String, Product> remoteDocs = {};
  int _seq = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<List<Product>> fetchProducts() async {
    return remoteDocs.values.where((p) => p.isActive).toList();
  }

  @override
  Future<String> createProduct(Product product) async {
    final docId = 'doc_${++_seq}';
    remoteDocs[docId] = product.copyWith(remoteId: docId, isActive: true);
    return docId;
  }

  @override
  Future<void> updateProduct(Product product) async {
    if (product.remoteId == null) return;
    remoteDocs[product.remoteId!] = product;
  }

  @override
  Future<void> deleteProduct(String remoteId) async {
    final existing = remoteDocs[remoteId];
    if (existing != null) {
      remoteDocs[remoteId] = existing.copyWith(isActive: false);
    }
  }
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late DatabaseHelper dbHelper;
  late _FakeRemoteService remoteService;
  late ProductRepository repository;

  setUp(() async {
    dbHelper = DatabaseHelper.forTest(path: inMemoryDatabasePath);
    remoteService = _FakeRemoteService();
    repository = ProductRepository(
      dbHelper: dbHelper,
      remoteService: remoteService,
    );
  });

  tearDown(() async {
    await dbHelper.close();
  });

  test('createProduct dan getProducts menyimpan serta mencari produk', () async {
    final created = await repository.createProduct(
      const Product(
        name: 'Indomie Goreng',
        price: 3500,
        stock: 20,
        barcode: '8998866200012',
      ),
    );
    await repository.createProduct(
      const Product(
        name: 'Teh Pucuk Harum',
        price: 4000,
        stock: 15,
        barcode: null,
      ),
    );

    expect(created.remoteId, isNotNull);
    expect(remoteService.remoteDocs, hasLength(2));

    final all = await repository.getProducts();
    expect(all, hasLength(2));

    final byName = await repository.getProducts(query: 'indomie');
    expect(byName, hasLength(1));
    expect(byName.first.price, 3500);

    final byBarcode = await repository.getProducts(query: '8998866');
    expect(byBarcode, hasLength(1));
    expect(byBarcode.first.name, 'Indomie Goreng');
  });

  test('banyak produk boleh memiliki barcode kosong (null)', () async {
    await repository.createProduct(
      const Product(name: 'Kerupuk', price: 2000, stock: 10, barcode: ''),
    );
    await repository.createProduct(
      const Product(name: 'Gorengan', price: 1000, stock: 30, barcode: '   '),
    );

    final all = await repository.getProducts();
    expect(all, hasLength(2));
    expect(all.every((p) => p.barcode == null), isTrue);
  });

  test('barcode ganda pada produk aktif ditolak', () async {
    await repository.createProduct(
      const Product(
        name: 'Aqua 600ml',
        price: 3000,
        stock: 12,
        barcode: '8886008101053',
      ),
    );

    expect(
      () => repository.createProduct(
        const Product(
          name: 'Air Mineral Lain',
          price: 2500,
          stock: 10,
          barcode: '8886008101053',
        ),
      ),
      throwsA(isA<DuplicateBarcodeException>()),
    );
  });

  test('findByBarcode mengembalikan produk aktif atau null', () async {
    await repository.createProduct(
      const Product(
        name: 'Kopi Kapal Api',
        price: 2000,
        stock: 25,
        barcode: '8991002101012',
      ),
    );

    final found = await repository.findByBarcode('8991002101012');
    expect(found, isNotNull);
    expect(found!.name, 'Kopi Kapal Api');

    final missing = await repository.findByBarcode('0000000000000');
    expect(missing, isNull);
  });

  test('updateProduct, deleteProduct, dan syncWithRemote bekerja penuh', () async {
    final created = await repository.createProduct(
      const Product(
        name: 'Gula Pasir 1kg',
        price: 16000,
        stock: 8,
        barcode: '1234567890123',
      ),
    );

    await repository.updateProduct(
      created.copyWith(price: 17000, stock: 10),
    );

    final updated = await repository.findByBarcode('1234567890123');
    expect(updated, isNotNull);
    expect(updated!.price, 17000);
    expect(updated.stock, 10);
    expect(remoteService.remoteDocs[created.remoteId!]!.price, 17000);

    await repository.deleteProduct(created.id!);
    expect(await repository.getProducts(), isEmpty);
    expect(await repository.findByBarcode('1234567890123'), isNull);
    expect(remoteService.remoteDocs[created.remoteId!]!.isActive, isFalse);

    // Tambah dokumen baru langsung di remote lalu sinkronkan ke SQLite.
    remoteService.remoteDocs['doc_remote_only'] = const Product(
      remoteId: 'doc_remote_only',
      name: 'Minyak Goreng 1L',
      price: 18000,
      stock: 14,
      barcode: '9990001112223',
    );
    await repository.syncWithRemote();

    final synced = await repository.findByBarcode('9990001112223');
    expect(synced, isNotNull);
    expect(synced!.name, 'Minyak Goreng 1L');
  });
}
