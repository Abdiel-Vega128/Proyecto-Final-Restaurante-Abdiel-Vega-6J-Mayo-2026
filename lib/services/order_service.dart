import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../models/debt_model.dart';
import '../utils/constants.dart';

class OrderService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> placeOrder(OrderModel order) async {
    final ref = await _db
        .collection(AppConstants.ordersCollection)
        .add(order.toMap());

    // Create a debt for the order
    final debt = DebtModel(
      id: '',
      userId: order.userId,
      orderId: ref.id,
      orderDescription:
          order.items.map((e) => '${e.productName} x${e.quantity}').join(', '),
      amount: order.total,
      status: 'pending',
      createdAt: DateTime.now(),
    );
    await _db.collection(AppConstants.debtsCollection).add(debt.toMap());

    return ref.id;
  }

  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _db
        .collection(AppConstants.ordersCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<OrderModel>> getAllOrders() {
    return _db
        .collection(AppConstants.ordersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => OrderModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _db
        .collection(AppConstants.ordersCollection)
        .doc(orderId)
        .update({'status': status});
  }

  Future<void> deleteOrder(String orderId) async {
    await _db.collection(AppConstants.ordersCollection).doc(orderId).delete();
  }
}