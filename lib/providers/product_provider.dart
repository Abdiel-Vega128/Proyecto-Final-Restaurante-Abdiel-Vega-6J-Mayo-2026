import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  bool _loading = false;
  String? _error;

  List<ProductModel> get products => _products;
  List<CategoryModel> get categories => _categories;
  bool get loading => _loading;
  String? get error => _error;

  Stream<List<ProductModel>> get productsStream => _service.getProducts();
  Stream<List<CategoryModel>> get categoriesStream => _service.getCategories();

  Stream<List<ProductModel>> getProductsByCategory(String categoryId) =>
      _service.getProductsByCategory(categoryId);

  Future<void> addProduct(ProductModel product) async {
    await _service.addProduct(product);
  }

  Future<void> updateProduct(ProductModel product) async {
    await _service.updateProduct(product);
  }

  Future<void> deleteProduct(String id) async {
    await _service.deleteProduct(id);
  }

  Future<void> addCategory(CategoryModel category) async {
    await _service.addCategory(category);
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _service.updateCategory(category);
  }

  Future<void> deleteCategory(String id) async {
    await _service.deleteCategory(id);
  }
}