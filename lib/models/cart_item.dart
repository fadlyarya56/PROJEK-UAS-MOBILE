import 'package:projek_uas_mobile/models/product.dart';

/// Item yang sedang berada di keranjang belanja kasir.
class CartItem {
  CartItem({
    required this.product,
    this.qty = 1,
  });

  final Product product;
  int qty;

  int get subtotal => product.price * qty;
}
