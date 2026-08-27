// lib/models/user_model.dart
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String status;
  final String avatar;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    this.avatar = '',
  });

  factory UserModel.admin() {
    return const UserModel(
      id: '1',
      name: 'Admin User',
      email: 'admin@vicoba.com',
      role: 'Admin',
      status: 'Active',
    );
  }
}