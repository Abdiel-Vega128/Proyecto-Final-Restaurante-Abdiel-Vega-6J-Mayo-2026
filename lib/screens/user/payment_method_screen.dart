import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/app_theme.dart';
import 'order_success_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String _selected = 'card';
  bool _loading = false;

  final _methods = [
    {'id': 'address', 'label': 'Dirección', 'icon': Icons.location_on_outlined},
    {'id': 'card', 'label': 'Tarjeta', 'icon': Icons.credit_card_outlined},
    {'id': 'cash', 'label': 'Efectivo', 'icon': Icons.money_outlined},
  ];

  Future<void> _placeOrder() async {
    setState(() => _loading = true);
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();
    final orders = context.read<OrderProvider>();

    await orders.placeOrder(
      userId: auth.user!.id,
      userName: auth.user!.name,
      cartItems: cart.items.toList(),
      total: cart.total,
      paymentMethod: _selected,
    );

    cart.clear();
    setState(() => _loading = false);

    if (mounted) {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
          (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Método de Pago'), leading: const BackButton()),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Selecciona tu método de pago preferido',
                    style: TextStyle(color: AppTheme.accentRed)),
                const SizedBox(height: 16),
                ..._methods.map((m) {
                  final isSelected = _selected == m['id'];
                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selected = m['id'] as String),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryGreen.withOpacity(0.1)
                            : AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected
                            ? Border.all(color: AppTheme.primaryGreen, width: 2)
                            : null,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryGreen
                                  : Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(m['icon'] as IconData,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey,
                                size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                              child: Text(m['label'] as String,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500))),
                          if (isSelected)
                            const Icon(Icons.check,
                                color: AppTheme.primaryGreen),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _placeOrder,
                    child: const Text('Confirmar pedido'),
                  ),
          ),
        ],
      ),
    );
  }
}