import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class FavoriteProvider with ChangeNotifier {
  Map<String, Product> _favorites = {};

  FavoriteProvider() {
    loadFavorites();
  }

  Map<String, Product> get favorites => {..._favorites};

  bool isFavorite(String productId) {
    return _favorites.containsKey(productId);
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('favorite_items')) return;

    final String? favData = prefs.getString('favorite_items');
    if (favData != null) {
      final Map<String, dynamic> decodedData = jsonDecode(favData);
      _favorites = decodedData.map((key, value) => MapEntry(key, Product.fromJson(value)));
      notifyListeners();
    }
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(_favorites.map((key, value) => MapEntry(key, value.toJson())));
    await prefs.setString('favorite_items', encodedData);
  }

  void toggleFavorite(Product product) {
    final productId = product.id;
    if (productId.isEmpty) return; // Guard against empty IDs

    if (_favorites.containsKey(productId)) {
      _favorites.remove(productId);
    } else {
      _favorites[productId] = product;
    }
    _saveToPrefs();
    notifyListeners();
  }

  void clearFavorites() {
    _favorites = {};
    _saveToPrefs();
    notifyListeners();
  }
}
