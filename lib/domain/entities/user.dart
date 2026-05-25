import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;
  final String role; // patient or doctor
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
    this.role = 'patient',
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, email, phone, role, createdAt];
}
