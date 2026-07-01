class UserEntity {
  final String id;
  final String email;
  final String name;
  final String role;

  UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });
}

class UserModel extends UserEntity {
  UserModel({
    required super.id,
    required super.email,
    required super.name,
    required super.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      name: json['fullName']?.toString() ??
          json['name']?.toString() ??
          '',
      role: json['role']?.toString() ?? 'CUSTOMER',
    );
  }
}
