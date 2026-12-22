import 'package:projek_uas_mobile/models/sale_item.dart';

/// Model transaksi penjualan yang tersimpan di tabel `sales`.
class Sale {
  const Sale({
    this.id,
    required this.createdAt,
    required this.total,
    required this.paid,
    required this.changeAmount,
    this.items = const [],
  });

  final int? id;
  final String createdAt;
  final int total;
  final int paid;
  final int changeAmount;
  final List<SaleItem> items;

  factory Sale.fromMap(Map<String, dynamic> map, {List<SaleItem> items = const []}) {
    return Sale(
      id: map['id'] as int?,
      createdAt: map['created_at'] as String,
      total: (map['total'] as num).toInt(),
      paid: (map['paid'] as num).toInt(),
      changeAmount: (map['change_amount'] as num).toInt(),
      items: items,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'created_at': createdAt,
      'total': total,
      'paid': paid,
      'change_amount': changeAmount,
    };
  }
}
