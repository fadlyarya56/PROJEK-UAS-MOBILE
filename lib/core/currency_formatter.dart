import 'package:intl/intl.dart';

/// Utilitas format angka ke format Rupiah Indonesia (contoh: `Rp 15.000`).
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _rupiahFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  /// Mengubah nilai integer rupiah menjadi string terformat, mis. `Rp 12.500`.
  static String format(int amount) {
    return _rupiahFormat.format(amount);
  }
}
