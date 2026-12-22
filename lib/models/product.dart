/// Model data produk di katalog warung (lokal SQLite & remote Firestore).
class Product {
  const Product({
    this.id,
    this.remoteId,
    this.barcode,
    required this.name,
    required this.price,
    required this.stock,
    this.isActive = true,
  });

  final int? id;
  final String? remoteId;
  final String? barcode;
  final String name;
  final int price;
  final int stock;
  final bool isActive;

  /// Menormalkan barcode: teks kosong atau spasi saja diubah menjadi `null`.
  static String? normalizeBarcode(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      remoteId: map['remote_id'] as String?,
      barcode: map['barcode'] as String?,
      name: map['name'] as String,
      price: (map['price'] as num).toInt(),
      stock: (map['stock'] as num).toInt(),
      isActive: (map['is_active'] as int? ?? 1) == 1,
    );
  }

  factory Product.fromFirestore(String docId, Map<String, dynamic> data) {
    return Product(
      remoteId: docId,
      barcode: normalizeBarcode(data['barcode'] as String?),
      name: (data['name'] as String?) ?? '',
      price: (data['price'] as num?)?.toInt() ?? 0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      isActive: (data['is_active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'remote_id': remoteId,
      'barcode': normalizeBarcode(barcode),
      'name': name.trim(),
      'price': price,
      'stock': stock,
      'is_active': isActive ? 1 : 0,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'barcode': normalizeBarcode(barcode),
      'name': name.trim(),
      'price': price,
      'stock': stock,
      'is_active': isActive,
    };
  }

  Product copyWith({
    int? id,
    String? remoteId,
    String? barcode,
    bool clearBarcode = false,
    String? name,
    int? price,
    int? stock,
    bool? isActive,
  }) {
    return Product(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      barcode: clearBarcode ? null : (barcode ?? this.barcode),
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
    );
  }
}
