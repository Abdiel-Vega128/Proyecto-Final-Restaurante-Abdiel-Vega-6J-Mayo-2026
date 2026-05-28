import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../welcome_screen.dart';
import '../user/categories_screen.dart';
import '../user/favorites_screen.dart';
import '../user/cart_screen.dart';
import '../user/order_history_screen.dart';
import '../user/profile_screen.dart';
import '../user/change_password_screen.dart';
import '../user/debts_screen.dart';
import '../user/friends_screen.dart';
import '../user/reservations_screen.dart';
import '../user/contact_screen.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _DrawerItem(Icons.people_outline, 'Amigos',
          () => _go(context, const FriendsScreen())),
      _DrawerItem(Icons.phone_outlined, 'Contacto',
          () => _go(context, const ContactScreen())),
      _DrawerItem(Icons.person_outline, 'Perfil',
          () => _go(context, const ProfileScreen())),
      _DrawerItem(Icons.grid_view_outlined, 'Categorías',
          () => _go(context, const CategoriesScreen())),
      _DrawerItem(Icons.favorite_outline, 'Favoritos',
          () => _go(context, const FavoritesScreen())),
      _DrawerItem(Icons.calendar_today_outlined, 'Reservaciones',
          () => _go(context, const ReservationsScreen())),
      _DrawerItem(Icons.local_cafe_outlined, 'Bebidas',
          () => _go(context, const CategoriesScreen())),
      _DrawerItem(Icons.shopping_cart_outlined, 'Carrito',
          () => _go(context, const CartScreen())),
      _DrawerItem(Icons.history_outlined, 'Historial',
          () => _go(context, const OrderHistoryScreen())),
      _DrawerItem(Icons.lock_outline, 'Administrar contraseña',
          () => _go(context, const ChangePasswordScreen())),
      _DrawerItem(Icons.attach_money_outlined, 'Deudas',
          () => _go(context, const DebtsScreen())),
    ];

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Menú',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) => ListTile(
                  leading: Icon(items[i].icon, color: AppTheme.primaryGreen),
                  title: Text(items[i].label),
                  onTap: items[i].onTap,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.accentRed),
              title: const Text('Cerrar sesión',
                  style: TextStyle(color: AppTheme.accentRed)),
              onTap: () async {
                await context.read<AuthProvider>().signOut();
                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const WelcomeScreen()),
                      (_) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, Widget screen) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _DrawerItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _DrawerItem(this.icon, this.label, this.onTap);
}