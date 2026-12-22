/// Item detail transaksi yang tersimpan di tabel `sale_items`.
///
/// Menyalin `productName` dan `price` saat transaksi terjadi agar laporan
/// lama tidak berubah ketika harga produk diubah di kemudian hari.
class SaleItem {
  const SaleItem({
    this.id,
    this.saleId,
    required this.productId,
    required this.productName,
    required this.price,
    required this.qty,
  });

  final int? id;
  final int? saleId;
  final int productId;
  final String productName;
  final int price;
  final int qty;

  int get subtotal => price * qty;

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      id: map['id'] as int?,
      saleId: map['sale_id'] as int?,
      productId: (map['product_id'] as num).toInt(),
      productName: map['product_name'] as String,
      price: (map['price'] as num).toInt(),
      qty: (map['qty'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap({required int saleId}) {
    return {
      if (id != null) 'id': id,
      'sale_id': saleId,
      'product_id': productId,
      'product_name': productName,
      'price': price,
      'qty': qty,
    };
  }
}
