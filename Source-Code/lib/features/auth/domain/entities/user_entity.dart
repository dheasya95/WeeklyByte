class UserEntity {
  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'customer',
    this.phoneNumber,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String? phoneNumber;
  final bool isActive;

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'].toString(),
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'customer',
      phoneNumber: json['phone_number'] as String?,
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }
}
