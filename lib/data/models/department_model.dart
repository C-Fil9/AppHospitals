import 'package:mongo_dart/mongo_dart.dart' show ObjectId;
import '../../domain/entities/department.dart';

class DepartmentModel extends Department {
  const DepartmentModel({
    required super.id,
    required super.name,
    super.icon,
    super.description,
  });

  static String _extractId(dynamic idVal) {
    if (idVal is ObjectId) return idVal.toHexString();
    return idVal?.toString() ?? '';
  }

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: _extractId(json['_id']) != '' ? _extractId(json['_id']) : _extractId(json['id']),
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String? ?? 'medical_services',
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'icon': icon,
      'description': description,
    };
  }
}
