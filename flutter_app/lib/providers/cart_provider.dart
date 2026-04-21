import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  Map<String, dynamic> toJson() => {
    'product': {
      'id': product.id,
      'name': product.name,
      'price': product.price,
      'image': product.image,
      'description': product.description,
      'category': product.category,
      'stock': product.stock,
    },
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    product: Product.fromJson(json['product']),
    quantity: json['quantity'],
  );
}

class CartProvider with ChangeNotifier {
  Map<String, CartItem> _items = {};

  CartProvider() {
    loadCart();
  }

  Map<String, CartItem> get items => {..._items};
  int get itemCount => _items.length;

  int get totalItems {
    int total = 0;
    _items.forEach((key, value) => total += value.quantity);
    return total;
  }

  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, value) => total += value.product.price * value.quantity);
    return total;
  }

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('cart_items')) return;

    final String? cartData = prefs.getString('cart_items');
    if (cartData != null) {
      final Map<String, dynamic> decodedData = jsonDecode(cartData);
      _items = decodedData.map((key, value) => MapEntry(key, CartItem.fromJson(value)));
      notifyListeners();
    }
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(_items.map((key, value) => MapEntry(key, value.toJson())));
    await prefs.setString('cart_items', encodedData);
  }

  void addItem(Product product, {int quantity = 1}) {
    if (_items.containsKey(product.id)) {
      _items.update(
        product.id,
        (existingItem) => CartItem(
          product: existingItem.product,
          quantity: existingItem.quantity + quantity,
        ),
      );
    } else {
      _items.putIfAbsent(
        product.id,
        () => CartItem(product: product, quantity: quantity),
      );
    }
    _saveToPrefs();
    notifyListeners();
  }

  void updateQuantity(String productId, int quantity) {
    if (_items.containsKey(productId)) {
      if (quantity <= 0) {
        _items.remove(productId);
      } else {
        _items[productId]!.quantity = quantity;
      }
      _saveToPrefs();
      notifyListeners();
    }
  }

  void removeItem(String productId) {
    _items.remove(productId);
    _saveToPrefs();
    notifyListeners();
  }

  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) return;
    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingItem) => CartItem(
          product: existingItem.product,
          quantity: existingItem.quantity - 1,
        ),
      );
    } else {
      _items.remove(productId);
    }
    _saveToPrefs();
    notifyListeners();
  }

  void clearCart() {
    _items = {};
    _saveToPrefs();
    notifyListeners();
  }
}
