class OrderItemModel {
  final String id;
  final String name;
  final String image;
  final String color;
  final String size;
  final String clothType;
  final String subCategory;
  final String availability;
  final String status;
  final int price;
  final int quantity;
  final int discountPercent;
  final int subtotal;
  final int timestamp;

  OrderItemModel({
    required this.id,
    required this.name,
    required this.image,
    required this.color,
    required this.size,
    required this.clothType,
    required this.subCategory,
    required this.availability,
    required this.status,
    required this.price,
    required this.quantity,
    required this.discountPercent,
    required this.subtotal,
    required this.timestamp,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      color: map['color'] ?? '',
      size: map['size'] ?? '',
      clothType: map['clothType'] ?? '',
      subCategory: map['subCategory'] ?? '',
      availability: map['availability'] ?? '',
      status: map['status'] ?? '',
      price: map['price'] ?? 0,
      quantity: map['quantity'] ?? 0,
      discountPercent: map['discountPercent'] ?? 0,
      subtotal: map['subtotal'] ?? (map['price'] ?? 0),
      timestamp: map['timestamp'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'color': color,
      'size': size,
      'clothType': clothType,
      'subCategory': subCategory,
      'availability': availability,
      'status': status,
      'price': price,
      'quantity': quantity,
      'discountPercent': discountPercent,
      'subtotal': subtotal,
      'timestamp': timestamp,
    };
  }
}
