import 'package:cloud_firestore/cloud_firestore.dart';

class CouponModel {
  final String code;
  final int discountAmount;

  CouponModel({required this.code, required this.discountAmount});

  Map<String, dynamic> toMap() {
    return {'code': code, 'discountAmount': discountAmount};
  }

  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      code: map['code'] ?? '',
      discountAmount: map['discountAmount']?.toInt() ?? 0,
    );
  }
}
