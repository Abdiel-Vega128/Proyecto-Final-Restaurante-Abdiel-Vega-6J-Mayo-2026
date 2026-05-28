import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class FavoritesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String _favCollection(String userId) => 'users/$userId/favorites';

  Stream<List<ProductModel>> getFavorites(String userId) {
    return _db
        .collection(_favCollection(userId))
        .snapshots()
        .map((s) =>
            s.docs.map((d) => ProductModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> addFavorite(String userId, ProductModel product) async {
    await _db
        .collection(_favCollection(userId))
        .doc(product.id)
        .set(product.toMap());
  }

  Future<void> removeFavorite(String userId, String productId) async {
    await _db
        .collection(_favCollection(userId))
        .doc(productId)
        .delete();
  }

  Future<bool> isFavorite(String userId, String productId) async {
    final doc = await _db
        .collection(_favCollection(userId))
        .doc(productId)
        .get();
    return doc.exists;
  }
}