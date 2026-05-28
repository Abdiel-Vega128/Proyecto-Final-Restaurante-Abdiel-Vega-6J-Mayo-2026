import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();
    final favs = context.watch<FavoritesProvider>();
    final auth = context.read<AuthProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: product.imageUrl,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) =>
                    Container(color: Colors.grey[300]),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  favs.isFavorite(product.id)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: AppTheme.accentRed,
                ),
                onPressed: () {
                  if (auth.user != null) {
                    favs.toggleFavorite(auth.user!.id, product);
                  }
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('\$${product.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontSize: 22,
                          color: AppTheme.accentRed,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Text(product.description,
                      style: const TextStyle(
                          color: AppTheme.textGrey, height: 1.5)),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      cart.addItem(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                '${product.name} agregado al carrito')),
                      );
                    },
                    child: const Text('Agregar al carrito'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}