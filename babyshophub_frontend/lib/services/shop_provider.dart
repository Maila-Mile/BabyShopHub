import 'package:flutter/material.dart';
import '../models/product_model.dart';
import 'dummy_data_service.dart';

class ShopProvider extends ChangeNotifier {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  int _selectedNavIndex = 0;

  final Set<String> _wishlistIds = {'p1', 'p3'};
  final List<CartItemModel> _cartItems = [
    CartItemModel(
      product: DummyDataService.products[0],
      selectedSize: '6-12M',
      quantity: 1,
    ),
  ];

  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  int get selectedNavIndex => _selectedNavIndex;
  Set<String> get wishlistIds => _wishlistIds;
  List<CartItemModel> get cartItems => List.unmodifiable(_cartItems);

  int get cartCount =>
      _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get wishlistCount => _wishlistIds.length;

  int get cartSubtotalPkr =>
      _cartItems.fold(0, (sum, item) => sum + item.totalPricePkr);

  List<ProductModel> get filteredProducts {
    return DummyDataService.products.where((product) {
      final matchesCategory = _selectedCategory == 'All' ||
          product.category.toLowerCase() == _selectedCategory.toLowerCase();
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<ProductModel> get wishlistProducts {
    return DummyDataService.products
        .where((product) => _wishlistIds.contains(product.id))
        .toList();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void toggleWishlist(String productId) {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.add(productId);
    }
    notifyListeners();
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  void addToCart(ProductModel product, {String? size}) {
    final chosenSize = size ?? product.sizes.first;
    final existingIndex = _cartItems.indexWhere(
          (item) =>
      item.product.id == product.id && item.selectedSize == chosenSize,
    );
    if (existingIndex != -1) {
      _cartItems[existingIndex].quantity += 1;
    } else {
      _cartItems.add(
        CartItemModel(
          product: product,
          selectedSize: chosenSize,
          quantity: 1,
        ),
      );
    }
    notifyListeners();
  }

  void updateCartQuantity(int index, int delta) {
    if (index < 0 || index >= _cartItems.length) return;
    final updatedQty = _cartItems[index].quantity + delta;
    if (updatedQty <= 0) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index].quantity = updatedQty;
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    if (index < 0 || index >= _cartItems.length) return;
    _cartItems.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}

class ShopScope extends InheritedNotifier<ShopProvider> {
  const ShopScope({
    super.key,
    required ShopProvider super.notifier,
    required super.child,
  });

  static ShopProvider watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShopScope>();
    assert(scope != null && scope.notifier != null, 'ShopScope not found');
    return scope!.notifier!;
  }

  static ShopProvider read(BuildContext context) {
    final element =
    context.getElementForInheritedWidgetOfExactType<ShopScope>();
    final scope = element?.widget as ShopScope?;
    assert(scope != null && scope.notifier != null, 'ShopScope not found');
    return scope!.notifier!;
  }
}