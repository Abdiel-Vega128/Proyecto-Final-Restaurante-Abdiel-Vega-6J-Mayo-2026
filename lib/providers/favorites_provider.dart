import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/favorites_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final FavoritesService _service = FavoritesService();
  Set<String> _favoriteIds = {};

  Set<String> get favoriteIds => _favoriteIds;

  Stream<List<ProductModel>> getFavorites(String userId) {
    return _service.getFavorites(userId)
      ..listen((list) {
        _favoriteIds = list.map((p) => p.id).toSet();
        notifyListeners();
      });
  }

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  Future<void> toggleFavorite(
      String userId, ProductModel product) async {
    if (_favoriteIds.contains(product.id)) {
      await _service.removeFavorite(userId, product.id);
      _favoriteIds.remove(product.id);
    } else {
      await _service.addFavorite(userId, product);
      _favoriteIds.add(product.id);
    }
    notifyListeners();
  }
}