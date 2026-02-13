import 'package:cloud_firestore/cloud_firestore.dart';

import 'address_model.dart';
import 'order_item_model.dart';

class OrderModel {
  final String id;
  final String userId;
  String status;
  final int subtotal;
  final bool hasRated;
  final DateTime createdAt;
  final AddressModel address;
  final List<OrderItemModel> items;
  final String paymentMethod;
  String trackingId;
  final String email;
  final Map<String, dynamic> coupons;

  OrderModel({
    required this.id,
    required this.email,
    required this.userId,
    required this.status,
    required this.subtotal,
    required this.hasRated,
    required this.createdAt,
    required this.address,
    required this.items,
    required this.paymentMethod,
    required this.trackingId,
    required this.coupons,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final Timestamp? ts = map['createdAt'];

    return OrderModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      trackingId: map['trackingId'] ?? '',
      userId: map['userId'] ?? '',
      status: map['status'] ?? '',
      subtotal: map['subtotal'] ?? 0,
      hasRated: map['hasRated'] ?? false,
      createdAt: ts != null ? ts.toDate() : DateTime.now(),
      address: AddressModel.fromMap(map['address'] ?? {}),
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => OrderItemModel.fromMap(e))
          .toList(),
      paymentMethod: map['paymentMethod'] ?? '',
      coupons: map['coupons'] ?? {},
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'status': status,
      'subtotal': subtotal,
      'hasRated': hasRated,
      'email': email,
      'trackingId': trackingId,
      'createdAt': createdAt.toIso8601String(),
      'createdAtMillis': createdAt.millisecondsSinceEpoch,
      'address': address.toMap(),
      'items': items.map((e) => e.toMap()).toList(),
      'paymentMethod': paymentMethod,
      'coupons': coupons,
    };
  }
}
