import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _allProducts = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  List<Product> get products {
    return _allProducts.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'Semua' || p.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }
  
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/product');
      _allProducts = (response['data'] as List).map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      _error = 'Gagal memuat produk. Pastikan backend berjalan.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Map<String, dynamic> productData) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.post('/product', productData);
      _allProducts.add(Product.fromJson(response['data']));
    } catch (e) {
      throw Exception('Gagal menambah produk');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> productData) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.put('/product/$id', productData);
      final index = _allProducts.indexWhere((p) => p.id == id);
      if (index != -1) {
        _allProducts[index] = Product.fromJson(response['data']);
      }
    } catch (e) {
      throw Exception('Gagal mengubah produk');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.delete('/product/$id');
      _allProducts.removeWhere((p) => p.id == id);
    } catch (e) {
      throw Exception('Gagal menghapus produk');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
