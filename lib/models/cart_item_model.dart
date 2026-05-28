import 'product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.name,
      'productImageUrl': product.imageUrl,
      'price': product.price,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}