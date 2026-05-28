import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/category_model.dart';
import '../../utils/app_theme.dart';
import 'category_products_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  static const _icons = {
    'Proteínas': Icons.egg_outlined,
    'Quesos': Icons.local_pizza_outlined,
    'Postres': Icons.cake_outlined,
    'Bebidas': Icons.local_cafe_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        leading: const BackButton(),
      ),
      body: StreamBuilder<List<CategoryModel>>(
        stream: context.read<ProductProvider>().categoriesStream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final cats = snap.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: cats.length,
            itemBuilder: (_, i) => _CategoryCard(category: cats[i]),
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  CategoryProductsScreen(category: category))),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu,
                size: 48, color: AppTheme.primaryGreen),
            const SizedBox(height: 12),
            Text(category.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryGreen)),
          ],
        ),
      ),
    );
  }
}