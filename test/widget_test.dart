import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:projek_uas_mobile/core/currency_formatter.dart';
import 'package:projek_uas_mobile/features/products/product_controller.dart';
import 'package:projek_uas_mobile/features/products/product_list_page.dart';
import 'package:projek_uas_mobile/models/product.dart';
import 'package:projek_uas_mobile/repositories/product_repository.dart';

class _FakeProductRepository extends ProductRepository {
  final List<Product> _items = [
    const Product(
      id: 1,
      name: 'Indomie Goreng',
      price: 3500,
      stock: 20,
      barcode: '8998866200012',
    ),
  ];

  @override
  Future<List<Product>> getProducts({String? query}) async {
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return List.of(_items);
    return _items
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              (p.barcode?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  @override
  Future<void> syncWithRemote() async {}
}

void main() {
  tearDown(() {
    Get.reset();
  });

  test('CurrencyFormatter memformat integer rupiah dengan benar', () {
    expect(CurrencyFormatter.format(15000), contains('15.000'));
  });

  testWidgets('ProductListPage menampilkan daftar produk dengan GetX', (
    tester,
  ) async {
    Get.put<ProductController>(
      ProductController(repository: _FakeProductRepository()),
    );

    await tester.pumpWidget(
      const GetMaterialApp(
        home: ProductListPage(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Katalog Produk'), findsOneWidget);
    expect(find.text('Indomie Goreng'), findsOneWidget);
    expect(find.text('Stok: 20'), findsOneWidget);
  });
}
