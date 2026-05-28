import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../utils/constants.dart';

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Products ──────────────────────────────────────────────
  Stream<List<ProductModel>> getProducts() {
    return _db
        .collection(AppConstants.productsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => ProductModel.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<ProductModel>> getProductsByCategory(String categoryId) {
    return _db
        .collection(AppConstants.productsCollection)
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => ProductModel.fromMap(d.data(), d.id)).toList());
  }

  Future<List<ProductModel>> getPopularProducts({int limit = 5}) async {
    final snap = await _db
        .collection(AppConstants.productsCollection)
        .where('isAvailable', isEqualTo: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => ProductModel.fromMap(d.data(), d.id)).toList();
  }

  Future<void> addProduct(ProductModel product) async {
    await _db
        .collection(AppConstants.productsCollection)
        .add(product.toMap());
  }

  Future<void> updateProduct(ProductModel product) async {
    await _db
        .collection(AppConstants.productsCollection)
        .doc(product.id)
        .update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection(AppConstants.productsCollection).doc(id).delete();
  }

  // ── Categories ────────────────────────────────────────────
  Stream<List<CategoryModel>> getCategories() {
    return _db
        .collection(AppConstants.categoriesCollection)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => CategoryModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> addCategory(CategoryModel category) async {
    await _db
        .collection(AppConstants.categoriesCollection)
        .add(category.toMap());
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _db
        .collection(AppConstants.categoriesCollection)
        .doc(category.id)
        .update(category.toMap());
  }

  Future<void> deleteCategory(String id) async {
    await _db.collection(AppConstants.categoriesCollection).doc(id).delete();
  }
}