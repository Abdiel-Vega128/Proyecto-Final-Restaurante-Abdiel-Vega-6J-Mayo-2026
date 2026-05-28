import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../utils/app_theme.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Pedidos'), leading: const BackButton()),
      body: StreamBuilder<List<OrderModel>>(
        stream: context.read<OrderProvider>().getAllOrders(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (_, i) => _AdminOrderCard(order: orders[i]),
          );
        },
      ),
    );
  }
}

class _AdminOrderCard extends StatelessWidget {
  final OrderModel order;
  const _AdminOrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('d MMM yyyy HH:mm', 'es').format(order.createdAt);
    final orderProv = context.read<OrderProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Pedido #${order.id.substring(0, 6).toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('\$${order.total.toStringAsFixed(0)}',
                  style: const TextStyle(
                      color: AppTheme.accentRed,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          Text(order.userName,
              style: const TextStyle(color: AppTheme.textGrey)),
          Text(dateStr,
              style: const TextStyle(
                  color: AppTheme.textGrey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
              order.items
                  .map((e) => '${e.productName} x${e.quantity}')
                  .join(', '),
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DropdownButton<String>(
                value: order.status,
                items: const [
                  DropdownMenuItem(
                      value: 'Pendiente', child: Text('Pendiente')),
                  DropdownMenuItem(
                      value: 'Entregado', child: Text('Entregado')),
                  DropdownMenuItem(
                      value: 'Cancelado', child: Text('Cancelado')),
                ],
                onChanged: (v) {
                  if (v != null) {
                    orderProv.updateOrderStatus(order.id, v);
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.accentRed),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Eliminar pedido'),
                    content: const Text('¿Estás seguro?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar')),
                      ElevatedButton(
                        onPressed: () {
                          orderProv.deleteOrder(order.id);
                          Navigator.pop(context);
                        },
                        child: const Text('Eliminar'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}