import 'package:flutter/material.dart';

enum ProductSortOption {
  featured,
  priceLowToHigh,
  priceHighToLow,
  topRated,
}

class BoutiqueCategory {
  final String id;
  final String name;
  final String subtitle;
  final Color tintColor;
  final Color accentColor;
  final String imageUrl;

  const BoutiqueCategory({
    required this.id,
    required this.name,
    this.subtitle = '',
    required this.tintColor,
    required this.accentColor,
    required this.imageUrl,
  });
}

class BoutiqueProduct {
  final String id;
  final String name;
  final String category;
  final int currentPricePkr;
  final int originalPricePkr;
  final int discountPercent;
  final double rating;
  final int reviews;
  final String imageUrl;
  final String description;
  final List<String> sizes;

  const BoutiqueProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.currentPricePkr,
    required this.originalPricePkr,
    required this.discountPercent,
    required this.rating,
    required this.reviews,
    required this.imageUrl,
    required this.description,
    required this.sizes,
  });

  /// API (MongoDB) ke product JSON se object banata hai.
  factory BoutiqueProduct.fromJson(Map<String, dynamic> json) {
    final price = (json['price'] as num? ?? 0).round();

    return BoutiqueProduct(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      currentPricePkr: price,
      originalPricePkr: price,
      discountPercent: 0,
      rating: 0,
      reviews: 0,
      imageUrl: json['imageUrl']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      sizes: const ['Standard'],
    );
  }
}

class BoutiqueCartItem {
  final BoutiqueProduct product;
  final String size;
  int quantity;

  BoutiqueCartItem({
    required this.product,
    required this.size,
    this.quantity = 1,
  });

  int get totalPkr => product.currentPricePkr * quantity;
}

class BoutiqueOrder {
  final String orderId;
  final String status;
  final String city;
  final String customerName;
  final int stageIndex;
  final int totalPkr;
  final int itemCount;
  final DateTime createdAt;

  BoutiqueOrder({
    required this.orderId,
    required this.status,
    required this.city,
    this.customerName = 'Boutique Customer',
    this.stageIndex = 1,
    required this.totalPkr,
    required this.itemCount,
    DateTime? createdAt,
    DateTime? placedAt,
  }) : createdAt = createdAt ?? placedAt ?? DateTime.now();

  DateTime get placedAt => createdAt;
}