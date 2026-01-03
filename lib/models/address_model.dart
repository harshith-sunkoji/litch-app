class AddressModel {
  final String addressLine;
  final String city;
  final String houseNumber;
  final String locality;
  final String state;
  final int pincode;
  final int mobile;
  final String name;
  final String type;
  final bool isDefault;
  final bool openSaturday;
  final bool openSunday;
  final DateTime createdAt;

  AddressModel({
    required this.addressLine,
    required this.city,
    required this.houseNumber,
    required this.locality,
    required this.state,
    required this.pincode,
    required this.mobile,
    required this.name,
    required this.type,
    required this.isDefault,
    required this.openSaturday,
    required this.openSunday,
    required this.createdAt,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      addressLine: map['addressLine'] ?? '',
      city: map['city'] ?? '',
      houseNumber: map['houseNumber'] ?? '',
      locality: map['locality'] ?? '',
      state: map['state'] ?? '',
      pincode: map['pincode'] ?? 0,
      mobile: map['mobile'] ?? 0,
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      isDefault: map['isDefault'] ?? false,
      openSaturday: map['openSaturday'] ?? false,
      openSunday: map['openSunday'] ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(
            map['createdAtMillis'] ?? 0,
          ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'addressLine': addressLine,
      'city': city,
      'houseNumber': houseNumber,
      'locality': locality,
      'state': state,
      'pincode': pincode,
      'mobile': mobile,
      'name': name,
      'type': type,
      'isDefault': isDefault,
      'openSaturday': openSaturday,
      'openSunday': openSunday,
      'createdAt': createdAt.toIso8601String(),
      'createdAtMillis': createdAt.millisecondsSinceEpoch,
    };
  }
}
