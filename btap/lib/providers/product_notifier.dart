import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api.dart';

class ProductNotifier extends ChangeNotifier {
  List<Product> _allProducts = [];
  List<Product> products = [];
  final Set<int> favoriteIds = {};
  final List<Product> cartItems = [];

  String selectedCategory = 'Tất cả';
  bool isLoading = false;
  String? error;

  Future<void> loadProducts() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _allProducts = await ApiService.getProducts();
      _applyCategoryFilter();
    } catch (e) {
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> search(String keyword) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      if (keyword.trim().isEmpty) {
        _allProducts = await ApiService.getProducts();
      } else {
        _allProducts = await ApiService.searchProducts(keyword.trim());
      }
      _applyCategoryFilter();
    } catch (e) {
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
  }

  void selectCategory(String category) {
    selectedCategory = category;
    _applyCategoryFilter();
    notifyListeners();
  }

  void _applyCategoryFilter() {
    if (selectedCategory == 'Tất cả') {
      products = List.from(_allProducts);
      return;
    }

    products = _allProducts.where((p) {
      final cat = p.category.toLowerCase();
      switch (selectedCategory) {
        case 'Điện thoại':
          return cat == 'smartphones';
        case 'Laptop':
          return cat == 'laptops';
        case 'Phụ kiện':
          return cat == 'mobile-accessories';
        case 'Đồng hồ':
          return cat == 'mens-watches' || cat == 'womens-watches';
        default:
          return true;
      }
    }).toList();
  }

  void toggleFavorite(int productId) {
    if (favoriteIds.contains(productId)) {
      favoriteIds.remove(productId);
    } else {
      favoriteIds.add(productId);
    }
    notifyListeners();
  }

  void addToCart(Product product) {
    cartItems.add(product);
    notifyListeners();
  }
}