import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final Color cardTint;

  const CategoryModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.cardTint,
  });
}

class ProductModel {
  final String id;
  final String name;
  final String category;
  final int currentPricePkr;
  final int originalPricePkr;
  final double rating;
  final int reviewCount;
  final String imageUrl;
  final String description;
  final List<String> sizes;
  final bool isFeatured;

  const ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.currentPricePkr,
    required this.originalPricePkr,
    required this.rating,
    required this.reviewCount,
    required this.imageUrl,
    required this.description,
    required this.sizes,
    this.isFeatured = true,
  });

  int get discountPercentage {
    if (originalPricePkr <= currentPricePkr) return 0;
    return (((originalPricePkr - currentPricePkr) / originalPricePkr) * 100)
        .round();
  }
}

class CartItemModel {
  final ProductModel product;
  final String selectedSize;
  int quantity;

  CartItemModel({
    required this.product,
    required this.selectedSize,
    this.quantity = 1,
  });

  int get totalPricePkr => product.currentPricePkr * quantity;
}