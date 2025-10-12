import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String productId;
  final String name;
  final double mrp;
  final double discountPercent;
  final String? category;
  final String? subCategory;
  final String? clothType;
  final String? color;
  final String availability;
  final String description;
  final Map<String, int> sizes;
  final double rating;
  final List<String> images;
  final List<String> tags;
  final Timestamp createdAt;

  Product({
    required this.productId,
    required this.name,
    required this.mrp,
    required this.discountPercent,
    this.category,
    this.subCategory,
    this.clothType,
    this.color,
    required this.availability,
    required this.description,
    required this.sizes,
    required this.rating,
    required this.images,
    required this.tags,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'mrp': mrp,
      'discountPercent': discountPercent,
      'category': category,
      'subCategory': subCategory,
      'clothType': clothType,
      'color': color,
      'availability': availability,
      'description': description,
      'sizes': sizes,
      'rating': rating,
      'images': images,
      'tags': tags,
      'createdAt': createdAt,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      mrp: (map['mrp'] ?? 0).toDouble(),
      discountPercent: (map['discountPercent'] ?? 0).toDouble(),
      category: map['category'],
      subCategory: map['subCategory'],
      clothType: map['clothType'],
      color: map['color'],
      availability: map['availability'] ?? 'In Stock',
      description: map['description'] ?? '',
      sizes: Map<String,int>.from(map['sizes'] ?? {}),
      rating: (map['rating'] ?? 0).toDouble(),
      images: List<String>.from(map['images'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }
}
