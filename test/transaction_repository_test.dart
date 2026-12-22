import 'package:flutter_test/flutter_test.dart';
import 'package:projek_uas_mobile/core/database_helper.dart';
import 'package:projek_uas_mobile/models/cart_item.dart';
import 'package:projek_uas_mobile/models/product.dart';
import 'package:projek_uas_mobile/repositories/product_repository.dart';
import 'package:projek_uas_mobile/repositories/transaction_repository.dart';
import 'package:projek_uas_mobile/services/product_remote_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _OfflineRemoteService implements ProductRemoteService {
  @override
  bool get isAvailable => false;

  @override
  Future<String> createProduct(Product product) async => '';

  @override
  Future<void> deleteProduct(String remoteId) async {}

  @override
  Future<List<Product>> fetchProducts() async => const [];

  @override
  Future<void> updateProduct(Product product) async {}
}

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late DatabaseHelper dbHelper;
  late ProductRepository productRepo;
  late TransactionRepository trxRepo;

  setUp(() async {
    dbHelper = DatabaseHelper.forTest(path: inMemoryDatabasePath);
    productRepo = ProductRepository(
      dbHelper: dbHelper,
      remoteService: _OfflineRemoteService(),
    );
    trxRepo = TransactionRepository(dbHelper: dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  test('saveSale menyimpan transaksi, mengurangi stok, dan menjaga snapshot harga', () async {
    final p1 = await productRepo.createProduct(
      const Product(name: 'Indomie Goreng', price: 3500, stock: 10),
    );
    final p2 = await productRepo.createProduct(
      const Product(name: 'Teh Pucuk', price: 4000, stock: 5),
    );

    final saleId = await trxRepo.saveSale(
      [CartItem(product: p1, qty: 2), CartItem(product: p2, qty: 1)],
      15000,
    );

    final sale = await trxRepo.getSale(saleId);
    expect(sale.total, 11000);
    expect(sale.paid, 15000);
    expect(sale.changeAmount, 4000);
    expect(sale.items, hasLength(2));

    // Pastikan stok berkurang di database
    final products = await productRepo.getProducts();
    final updatedP1 = products.firstWhere((p) => p.id == p1.id);
    final updatedP2 = products.firstWhere((p) => p.id == p2.id);
    expect(updatedP1.stock, 8);
    expect(updatedP2.stock, 4);

    // Ubah harga produk setelah transaksi; transaksi lama harus tetap sama
    await productRepo.updateProduct(updatedP1.copyWith(price: 5000));
    final oldSale = await trxRepo.getSale(saleId);
    expect(oldSale.items.first.price, 3500);

    // Cek laporan harian
    final todaySales = await trxRepo.getSalesByDate(DateTime.now());
    expect(todaySales, hasLength(1));
  });

  test('saveSale menolak pembayaran kurang atau jumlah melebihi stok', () async {
    final p = await productRepo.createProduct(
      const Product(name: 'Kopi Sachet', price: 2000, stock: 3),
    );

    expect(
      () => trxRepo.saveSale([CartItem(product: p, qty: 2)], 3000),
      throwsA(isA<InvalidSaleException>()),
    );

    expect(
      () => trxRepo.saveSale([CartItem(product: p, qty: 4)], 10000),
      throwsA(isA<InvalidSaleException>()),
    );
  });
}
