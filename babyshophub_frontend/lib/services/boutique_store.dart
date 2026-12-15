// lib/services/boutique_store.dart
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/boutique_models.dart';

class BoutiqueStore extends ChangeNotifier {
  static const String heroBabyMain =
      'https://images.unsplash.com/photo-1519689680058-324335c77eba?auto=format&fit=crop&w=900&q=80';
  static const String heroBabyPlay =
      'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?auto=format&fit=crop&w=700&q=80';
  static const String heroBabySmile =
      'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?auto=format&fit=crop&w=700&q=80';
  static const String promoBannerPhoto =
      'https://images.unsplash.com/photo-1522771930-78848d9293e8?auto=format&fit=crop&w=900&q=80';

  static const List<BoutiqueCategory> categories = [
    BoutiqueCategory(
      id: 'baby_boy',
      name: 'Baby Boy',
      subtitle: 'Shirts, Rompers & Sets',
      tintColor: AppColors.lightBlue,
      accentColor: Color(0xFF2B6CB0),
      imageUrl:
      'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=800&q=80',
    ),
    BoutiqueCategory(
      id: 'baby_girl',
      name: 'Baby Girl',
      subtitle: 'Frocks & Summer Dresses',
      tintColor: Color(0xFFFFDCE6),
      accentColor: AppColors.darkPink,
      imageUrl:
      'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?auto=format&fit=crop&w=800&q=80',
    ),
    BoutiqueCategory(
      id: 'newborn',
      name: 'Newborn',
      subtitle: 'Soft Cotton Essentials',
      tintColor: AppColors.warmCream,
      accentColor: Color(0xFF9C5700),
      imageUrl:
      'https://images.unsplash.com/photo-1555252333-9f8e92e65df9?auto=format&fit=crop&w=800&q=80',
    ),
    BoutiqueCategory(
      id: 'accessories',
      name: 'Accessories',
      subtitle: 'Hats, Sandals & Shoes',
      tintColor: AppColors.subtleLavender,
      accentColor: Color(0xFF6B3FA0),
      imageUrl:
      'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=800&q=80',
    ),
    BoutiqueCategory(
      id: 'toys',
      name: 'Toys',
      subtitle: 'Plush Bears & Rattles',
      tintColor: Color(0xFFFFF3E0),
      accentColor: Color(0xFFD97706),
      imageUrl:
      'https://images.unsplash.com/photo-1556012018-50c5c0da73bf?auto=format&fit=crop&w=800&q=80',
    ),
    BoutiqueCategory(
      id: 'food',
      name: 'Food',
      subtitle: 'Bottles & Organic Snacks',
      tintColor: Color(0xFFE8F5E9),
      accentColor: Color(0xFF2E7D32),
      imageUrl:
      'https://images.unsplash.com/photo-1516627145497-ae6968895b74?auto=format&fit=crop&w=800&q=80',
    ),
  ];

  static const List<BoutiqueProduct> products = [
    BoutiqueProduct(
      id: 'p1',
      name: 'Floral Cotton Frock',
      category: 'Baby Girl',
      currentPricePkr: 1999,
      originalPricePkr: 2499,
      discountPercent: 20,
      rating: 4.9,
      reviews: 124,
      imageUrl:
      'https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?auto=format&fit=crop&w=700&q=80',
      description:
      'Breathable floral cotton frock with soft lining and gentle shoulder ties for all-day comfort.',
      sizes: ['3-6M', '6-12M', '12-18M', '18-24M'],
    ),
    BoutiqueProduct(
      id: 'p2',
      name: 'Boys Shirt & Shorts Set',
      category: 'Baby Boy',
      currentPricePkr: 1950,
      originalPricePkr: 2295,
      discountPercent: 15,
      rating: 4.8,
      reviews: 89,
      imageUrl:
      'https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?auto=format&fit=crop&w=700&q=80',
      description:
      'Crisp lightweight cotton shirt paired with tailored shorts for casual days and family outings.',
      sizes: ['6-12M', '12-18M', '18-24M', '2-3Y'],
    ),
    BoutiqueProduct(
      id: 'p3',
      name: 'Cotton Summer Romper',
      category: 'Baby Boy',
      currentPricePkr: 1750,
      originalPricePkr: 1945,
      discountPercent: 10,
      rating: 4.8,
      reviews: 67,
      imageUrl:
      'https://images.unsplash.com/photo-1503919545889-aef636e10ad4?auto=format&fit=crop&w=700&q=80',
      description:
      'Soft striped one-piece cotton romper with easy snap closures for quick changes.',
      sizes: ['0-3M', '3-6M', '6-12M', '12-18M'],
    ),
    BoutiqueProduct(
      id: 'p4',
      name: 'Baby Summer Sandals',
      category: 'Accessories',
      currentPricePkr: 1650,
      originalPricePkr: 1940,
      discountPercent: 15,
      rating: 4.7,
      reviews: 54,
      imageUrl:
      'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=700&q=80',
      description:
      'Flexible lightweight summer sandals with cushioned sole and adjustable strap.',
      sizes: ['0-6M', '6-12M', '12-18M'],
    ),
    BoutiqueProduct(
      id: 'p5',
      name: 'Sun Protection Hat',
      category: 'Accessories',
      currentPricePkr: 1450,
      originalPricePkr: 1610,
      discountPercent: 10,
      rating: 4.9,
      reviews: 103,
      imageUrl:
      'https://images.unsplash.com/photo-1596461404969-9ae70f2830c1?auto=format&fit=crop&w=700&q=80',
      description:
      'Woven sun hat with wide brim and soft chin strap to shade your baby outdoors.',
      sizes: ['3-12M', '1-3Y'],
    ),
    BoutiqueProduct(
      id: 'p6',
      name: 'Comfort Stroller',
      category: 'Newborn',
      currentPricePkr: 18999,
      originalPricePkr: 21999,
      discountPercent: 14,
      rating: 5.0,
      reviews: 162,
      imageUrl:
      'https://images.unsplash.com/photo-1519689680058-324335c77eba?auto=format&fit=crop&w=700&q=80',
      description:
      'Lightweight foldable boutique stroller with padded reclining seat and canopy shade.',
      sizes: ['Standard'],
    ),
    BoutiqueProduct(
      id: 'p7',
      name: 'Soft Teddy Bear',
      category: 'Toys',
      currentPricePkr: 2999,
      originalPricePkr: 3499,
      discountPercent: 15,
      rating: 4.9,
      reviews: 141,
      imageUrl:
      'https://images.unsplash.com/photo-1556012018-50c5c0da73bf?auto=format&fit=crop&w=700&q=80',
      description:
      'Ultra-soft hypoallergenic plush teddy bear crafted for gentle cuddles and nursery decor.',
      sizes: ['Medium 35cm', 'Large 50cm'],
    ),
    BoutiqueProduct(
      id: 'p8',
      name: 'Feeding Bottle',
      category: 'Food',
      currentPricePkr: 899,
      originalPricePkr: 1099,
      discountPercent: 18,
      rating: 4.9,
      reviews: 118,
      imageUrl:
      'https://images.unsplash.com/photo-1516627145497-ae6968895b74?auto=format&fit=crop&w=700&q=80',
      description:
      'BPA-free anti-colic feeding bottle with soft silicone nipple for comfortable feeding.',
      sizes: ['150ml', '260ml'],
    ),
  ];

  String _selectedCategory = 'All';
  String _searchQuery = '';
  ProductSortOption _sortOption = ProductSortOption.featured;
  bool _promoApplied = false;
  String? _userName;
  String? _userEmail;

  final Set<String> _wishlistIds = {'p1', 'p7'};
  final List<BoutiqueCartItem> _cart = [
    BoutiqueCartItem(product: products[0], size: '6-12M', quantity: 1),
  ];
  final List<BoutiqueOrder> _orders = [
    BoutiqueOrder(
      orderId: 'BSH-1042',
      status: 'Out for Delivery',
      city: 'Karachi',
      customerName: 'Ayesha Khan',
      stageIndex: 2,
      totalPkr: 1999,
      itemCount: 1,
      createdAt: DateTime(2026, 12, 9),
    ),
  ];

  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  ProductSortOption get sortOption => _sortOption;
  bool get isLoggedIn => _userEmail != null;
  String get displayName => _userName ?? 'Guest Parent';
  String get displayEmail => _userEmail ?? 'Sign in to sync your boutique bag';
  String? get userName => _userName;
  String? get userEmail => _userEmail;

  List<BoutiqueCartItem> get cartItems => List.unmodifiable(_cart);
  List<BoutiqueOrder> get orders => List.unmodifiable(_orders);
  int get wishlistCount => _wishlistIds.length;
  int get cartCount => _cart.fold(0, (sum, item) => sum + item.quantity);
  int get cartSubtotalPkr =>
      _cart.fold(0, (sum, item) => sum + item.totalPkr);
  int get discountAmountPkr =>
      _promoApplied ? (cartSubtotalPkr * 0.1).round() : 0;
  int get shippingFeePkr =>
      _cart.isEmpty || (cartSubtotalPkr - discountAmountPkr) >= 3500 ? 0 : 250;
  int get cartGrandTotalPkr =>
      (cartSubtotalPkr - discountAmountPkr) + shippingFeePkr;

  List<BoutiqueProduct> get filteredProducts {
    final list = products.where((p) {
      final catOk = _selectedCategory == 'All' ||
          p.category.toLowerCase() == _selectedCategory.toLowerCase();
      final q = _searchQuery.trim().toLowerCase();
      final searchOk = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
      return catOk && searchOk;
    }).toList();

    switch (_sortOption) {
      case ProductSortOption.priceLowToHigh:
        list.sort((a, b) => a.currentPricePkr.compareTo(b.currentPricePkr));
      case ProductSortOption.priceHighToLow:
        list.sort((a, b) => b.currentPricePkr.compareTo(a.currentPricePkr));
      case ProductSortOption.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case ProductSortOption.featured:
        break;
    }
    return list;
  }

  List<BoutiqueProduct> get wishlistProducts =>
      products.where((p) => _wishlistIds.contains(p.id)).toList();

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(ProductSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _selectedCategory = 'All';
    _searchQuery = '';
    _sortOption = ProductSortOption.featured;
    notifyListeners();
  }

  bool applyPromoCode(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized == 'BABY10' || normalized == 'BOUTIQUE10') {
      _promoApplied = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  void toggleWishlist(String productId) {
    if (!_wishlistIds.remove(productId)) {
      _wishlistIds.add(productId);
    }
    notifyListeners();
  }

  void addToCart(BoutiqueProduct product, {String? size, int quantity = 1}) {
    final chosenSize = size ?? product.sizes.first;
    final safeQty = quantity < 1 ? 1 : quantity;
    final idx = _cart.indexWhere(
          (item) => item.product.id == product.id && item.size == chosenSize,
    );
    if (idx >= 0) {
      _cart[idx].quantity += safeQty;
    } else {
      _cart.add(
        BoutiqueCartItem(
          product: product,
          size: chosenSize,
          quantity: safeQty,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(int index, int delta) {
    if (index < 0 || index >= _cart.length) return;
    final next = _cart[index].quantity + delta;
    if (next <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index].quantity = next;
    }
    notifyListeners();
  }

  void changeQuantity(int index, int delta) => updateQuantity(index, delta);

  void removeCartItem(int index) {
    if (index < 0 || index >= _cart.length) return;
    _cart.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _promoApplied = false;
    notifyListeners();
  }

  BoutiqueOrder? placeOrder({
    required String city,
    String customerName = 'Boutique Customer',
  }) {
    if (_cart.isEmpty) return null;
    final order = BoutiqueOrder(
      orderId: 'BSH-${1043 + _orders.length}',
      status: 'Confirmed & Packed',
      city: city.trim().isEmpty ? 'Karachi' : city.trim(),
      customerName: customerName.trim().isEmpty
          ? 'Boutique Customer'
          : customerName.trim(),
      stageIndex: 1,
      totalPkr: cartGrandTotalPkr,
      itemCount: cartCount,
      createdAt: DateTime.now(),
    );
    _orders.insert(0, order);
    _cart.clear();
    _promoApplied = false;
    notifyListeners();
    return order;
  }

  BoutiqueOrder? findOrder(String query) {
    final normalized = query.trim().toUpperCase();
    if (normalized.isEmpty) return _orders.isNotEmpty ? _orders.first : null;
    for (final o in _orders) {
      if (o.orderId.toUpperCase() == normalized ||
          o.orderId.toUpperCase().contains(normalized)) {
        return o;
      }
    }
    return null;
  }

  void signIn({required String email}) {
    final clean = email.trim();
    _userEmail = clean.isEmpty ? 'parent@babyshophub.pk' : clean;
    _userName = _userEmail!.split('@').first;
    notifyListeners();
  }

  void register({required String name, required String email}) {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    _userName = cleanName.isEmpty ? 'Boutique Parent' : cleanName;
    _userEmail = cleanEmail.trim().isEmpty ? 'parent@babyshophub.pk' : cleanEmail;
    notifyListeners();
  }

  void signOut() {
    _userName = null;
    _userEmail = null;
    notifyListeners();
  }
}

class ShopScope extends InheritedNotifier<BoutiqueStore> {
  const ShopScope({
    super.key,
    required BoutiqueStore super.notifier,
    required super.child,
  });

  static BoutiqueStore watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShopScope>();
    assert(scope != null && scope.notifier != null, 'ShopScope not found');
    return scope!.notifier!;
  }

  static BoutiqueStore read(BuildContext context) {
    final element =
    context.getElementForInheritedWidgetOfExactType<ShopScope>();
    final scope = element?.widget as ShopScope?;
    assert(scope != null && scope.notifier != null, 'ShopScope not found');
    return scope!.notifier!;
  }
}