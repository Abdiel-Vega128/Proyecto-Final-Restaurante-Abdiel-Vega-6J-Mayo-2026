import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/product_provider.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../utils/app_theme.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productos'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showProductDialog(context, null),
          ),
        ],
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: context.read<ProductProvider>().productsStream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (_, i) => _ProductAdminTile(
              product: products[i],
              onEdit: () => _showProductDialog(context, products[i]),
              onDelete: () => _confirmDelete(context, products[i].id),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: const Text('¿Estás seguro?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              context.read<ProductProvider>().deleteProduct(id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showProductDialog(BuildContext context, ProductModel? product) {
    final nameCtrl = TextEditingController(text: product?.name ?? '');
    final descCtrl = TextEditingController(text: product?.description ?? '');
    final priceCtrl =
        TextEditingController(text: product?.price.toString() ?? '');
    final imageCtrl = TextEditingController(text: product?.imageUrl ?? '');
    String? selectedCategoryId = product?.categoryId;
    String? selectedCategoryName = product?.categoryName;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(product == null ? 'Nuevo Producto' : 'Editar Producto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre')),
                const SizedBox(height: 8),
                TextField(
                    controller: descCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Descripción'),
                    maxLines: 2),
                const SizedBox(height: 8),
                TextField(
                    controller: priceCtrl,
                    decoration: const InputDecoration(labelText: 'Precio'),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 8),
                TextField(
                    controller: imageCtrl,
                    decoration:
                        const InputDecoration(labelText: 'URL de imagen')),
                const SizedBox(height: 8),
                StreamBuilder<List<CategoryModel>>(
                  stream:
                      context.read<ProductProvider>().categoriesStream,
                  builder: (_, snap) {
                    if (!snap.hasData) return const SizedBox();
                    return DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      hint: const Text('Categoría'),
                      items: snap.data!
                          .map((c) => DropdownMenuItem(
                              value: c.id, child: Text(c.name)))
                          .toList(),
                      onChanged: (v) {
                        selectedCategoryId = v;
                        selectedCategoryName = snap.data!
                            .firstWhere((c) => c.id == v)
                            .name;
                        setState(() {});
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final prov = context.read<ProductProvider>();
                if (product == null) {
                  await prov.addProduct(ProductModel(
                    id: '',
                    name: nameCtrl.text,
                    description: descCtrl.text,
                    price: double.tryParse(priceCtrl.text) ?? 0,
                    imageUrl: imageCtrl.text,
                    categoryId: selectedCategoryId ?? '',
                    categoryName: selectedCategoryName ?? '',
                    createdAt: DateTime.now(),
                  ));
                } else {
                  await prov.updateProduct(product.copyWith(
                    name: nameCtrl.text,
                    description: descCtrl.text,
                    price: double.tryParse(priceCtrl.text),
                    imageUrl: imageCtrl.text,
                    categoryId: selectedCategoryId,
                    categoryName: selectedCategoryName,
                  ));
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductAdminTile extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const _ProductAdminTile(
      {required this.product,
      required this.onEdit,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: product.imageUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                  width: 56,
                  height: 56,
                  color: Colors.grey[300],
                  child: const Icon(Icons.fastfood)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('\$${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppTheme.accentRed)),
                Text(product.categoryName,
                    style: const TextStyle(
                        color: AppTheme.textGrey, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined,
                  color: AppTheme.primaryGreen)),
          IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline,
                  color: AppTheme.accentRed)),
        ],
      ),
    );
  }
}