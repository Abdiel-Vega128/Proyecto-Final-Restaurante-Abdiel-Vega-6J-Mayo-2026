class DebtModel {
  final String id;
  final String userId;
  final String orderId;
  final String orderDescription;
  final double amount;
  final String status; // 'pending', 'paid'
  final DateTime createdAt;

  DebtModel({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.orderDescription,
    required this.amount,
    this.status = 'pending',
    required this.createdAt,
  });

  factory DebtModel.fromMap(Map<String, dynamic> map, String id) {
    return DebtModel(
      id: id,
      userId: map['userId'] ?? '',
      orderId: map['orderId'] ?? '',
      orderDescription: map['orderDescription'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'orderId': orderId,
      'orderDescription': orderDescription,
      'amount': amount,
      'status': status,
      'createdAt': createdAt,
    };
  }
}