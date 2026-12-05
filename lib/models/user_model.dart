class UserModel {
  final String id;
  final String name;
  final String phone;
  final String roomNumber;
  final String role; // 'customer' or 'admin'
  final bool approved;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.roomNumber,
    required this.role,
    required this.approved,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      roomNumber: map['roomNumber'] ?? '',
      role: map['role'] ?? 'customer',
      approved: map['approved'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'roomNumber': roomNumber,
      'role': role,
      'approved': approved,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isCustomer => role == 'customer';
}
