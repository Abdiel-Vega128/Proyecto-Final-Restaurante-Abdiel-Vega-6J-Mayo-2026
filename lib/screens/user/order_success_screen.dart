import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import 'home_screen.dart';
import 'order_history_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppTheme.primaryGreen, width: 3),
              ),
              child: const Icon(Icons.check,
                  size: 64, color: AppTheme.primaryGreen),
            ),
            const SizedBox(height: 32),
            const Text('Pedido realizado',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                style: TextStyle(fontSize: 14, color: Colors.black),
                children: [
                  TextSpan(text: 'Tu pedido ha sido procesado con '),
                  TextSpan(
                      text: 'éxito',
                      style: TextStyle(
                          color: AppTheme.accentRed,
                          fontWeight: FontWeight.bold)),
                  TextSpan(text: '\ny será '),
                  TextSpan(
                      text: 'entregado',
                      style: TextStyle(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.bold)),
                  TextSpan(text: ' pronto'),
                ],
              ),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (_) => false),
              child: const Text('Volver al inicio'),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const OrderHistoryScreen())),
              child: const Text('Ver historial'),
            ),
          ],
        ),
      ),
    );
  }
}