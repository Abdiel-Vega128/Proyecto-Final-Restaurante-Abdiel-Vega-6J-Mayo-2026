import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../models/category_model.dart';
import '../../utils/app_theme.dart';

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showDialog(context, null),
          ),
        ],
      ),
      body: StreamBuilder<List<CategoryModel>>(
        stream: context.read<ProductProvider>().categoriesStream,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final cats = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cats.length,
            itemBuilder: (_, i) => ListTile(
              leading: const Icon(Icons.restaurant_menu,
                  color: AppTheme.primaryGreen),
              title: Text(cats[i].name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                      onPressed: () => _showDialog(context, cats[i]),
                      icon: const Icon(Icons.edit_outlined,
                          color: AppTheme.primaryGreen)),
                  IconButton(
                      onPressed: () => _confirmDelete(context, cats[i].id),
                      icon: const Icon(Icons.delete_outline,
                          color: AppTheme.accentRed)),
                ],
              ),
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
        title: const Text('Eliminar categoría'),
        content: const Text('¿Estás seguro?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              context.read<ProductProvider>().deleteCategory(id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showDialog(BuildContext context, CategoryModel? cat) {
    final nameCtrl = TextEditingController(text: cat?.name ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(cat == null ? 'Nueva Categoría' : 'Editar Categoría'),
        content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Nombre')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final prov = context.read<ProductProvider>();
              if (cat == null) {
                await prov.addCategory(CategoryModel(
                    id: '',
                    name: nameCtrl.text,
                    createdAt: DateTime.now()));
              } else {
                await prov.updateCategory(
                    CategoryModel(id: cat.id, name: nameCtrl.text, createdAt: cat.createdAt));
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}