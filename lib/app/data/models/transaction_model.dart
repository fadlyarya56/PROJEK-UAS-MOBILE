class TransactionModel {
  final int? id;
  final String date; // Format ISO: yyyy-MM-dd HH:mm:ss
  final int totalAmount;
  final int paidAmount;
  final int changeAmount;

  TransactionModel({
    this.id,
    required this.date,
    required this.totalAmount,
    required this.paidAmount,
    required this.changeAmount,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'change_amount': changeAmount,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      date: map['date'] as String,
      totalAmount: map['total_amount'] as int,
      paidAmount: map['paid_amount'] as int,
      changeAmount: map['change_amount'] as int,
    );
  }
}