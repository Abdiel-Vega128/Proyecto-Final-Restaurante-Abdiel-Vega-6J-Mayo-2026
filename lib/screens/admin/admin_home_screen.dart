import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../welcome_screen.dart';
import 'admin_products_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_users_screen.dart';
import 'admin_reservations_screen.dart';
import 'admin_debts_screen.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    final sections = [
      _AdminSection(Icons.fastfood_outlined, 'Productos',
          const Color(0xFF1B5E20), () => _go(context, const AdminProductsScreen())),
      _AdminSection(Icons.grid_view_outlined, 'Categorías',
          const Color(0xFF2E7D32), () => _go(context, const AdminCategoriesScreen())),
      _AdminSection(Icons.receipt_long_outlined, 'Pedidos',
          const Color(0xFFD32F2F), () => _go(context, const AdminOrdersScreen())),
      _AdminSection(Icons.people_outline, 'Usuarios',
          const Color(0xFF1565C0), () => _go(context, const AdminUsersScreen())),
      _AdminSection(Icons.calendar_today_outlined, 'Reservaciones',
          const Color(0xFF6A1B9A), () => _go(context, const AdminReservationsScreen())),
      _AdminSection(Icons.attach_money_outlined, 'Deudas',
          const Color(0xFFE65100), () => _go(context, const AdminDebtsScreen())),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (_) => false);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bienvenido, ${auth.user?.name ?? 'Admin'}',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const Text('Panel de administración',
                style: TextStyle(color: AppTheme.textGrey)),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                itemCount: sections.length,
                itemBuilder: (_, i) => _AdminCard(section: sections[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _AdminSection {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  _AdminSection(this.icon, this.label, this.color, this.onTap);
}

class _AdminCard extends StatelessWidget {
  final _AdminSection section;
  const _AdminCard({required this.section});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: section.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: section.color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(section.icon, color: Colors.white, size: 40),
            const SizedBox(height: 8),
            Text(section.label,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ],
        ),
      ),
    );
  }
}