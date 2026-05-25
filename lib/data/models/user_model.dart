import 'package:mongo_dart/mongo_dart.dart' show ObjectId;
import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phone,
    required super.password,
    super.role = 'patient',
    super.createdAt,
  });

  static String _extractId(dynamic idVal) {
    if (idVal is ObjectId) return idVal.toHexString();
    return idVal?.toString() ?? '';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    if (json['createdAt'] != null) {
      if (json['createdAt'] is DateTime) {
        parsedDate = json['createdAt'] as DateTime;
      } else {
        parsedDate =
            DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now();
      }
    } else {
      parsedDate = DateTime.now();
    }

    return UserModel(
      id:
          _extractId(json['_id']) != ''
              ? _extractId(json['_id'])
              : _extractId(json['id']),
      name: json['name'] as String? ?? json['username'] as String? ?? json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      password: json['password'] as String? ?? '',
      role: json['role'] as String? ?? 'patient',
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'username': name,
      'email': email,
      'phone': phone,
      'password': password,
      'role': role,
      'createdAt':
          createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}
