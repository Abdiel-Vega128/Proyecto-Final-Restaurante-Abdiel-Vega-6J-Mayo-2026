import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  final OrderService _service = OrderService();

  Stream<List<OrderModel>> getUserOrders(String userId) =>
      _service.getUserOrders(userId);

  Stream<List<OrderModel>> getAllOrders() => _service.getAllOrders();

  Future<String> placeOrder({
    required String userId,
    required String userName,
    required List<CartItem> cartItems,
    required double total,
    required String paymentMethod,
  }) async {
    final order = OrderModel(
      id: '',
      userId: userId,
      userName: userName,
      items: cartItems.map((ci) => OrderItem(
        productId: ci.product.id,
        productName: ci.product.name,
        productImageUrl: ci.product.imageUrl,
        price: ci.product.price,
        quantity: ci.quantity,
        subtotal: ci.subtotal,
      )).toList(),
      total: total,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
    );
    return await _service.placeOrder(order);
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _service.updateOrderStatus(orderId, status);
  }

  Future<void> deleteOrder(String orderId) async {
    await _service.deleteOrder(orderId);
  }
}