import '../../domain/entities/doctor.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId;

class DoctorModel extends Doctor {
  const DoctorModel({
    required super.id,
    required super.name,
    required super.specialty,
    required super.rating,
    super.imageUrl,
    super.avatar,
    super.hospital,
    super.price,
    super.isAvailable,
    required super.experience,
    super.about,
    super.phone,
    super.symptoms,
    super.schedule,
  });

  static String _extractId(dynamic idVal) {
    if (idVal is ObjectId) return idVal.toHexString();
    return idVal?.toString() ?? '';
  }

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: _extractId(json['_id']) != '' ? _extractId(json['_id']) : _extractId(json['id']),
      name: json['name'] as String? ?? '',
      specialty: json['specialty'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String? ?? json['avatar'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      hospital: json['hospital'] as String? ?? '',
      price: json['price'] as num? ?? 0,
      isAvailable: json['isAvailable'] as bool? ?? true,
      experience: json['experience'] as int? ?? 0,
      about: json['about'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      symptoms: (json['symptoms'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      schedule: json['schedule'] as List? ?? const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'specialty': specialty,
      'rating': rating,
      'imageUrl': imageUrl,
      'avatar': avatar,
      'hospital': hospital,
      'price': price,
      'isAvailable': isAvailable,
      'experience': experience,
      'about': about,
      'phone': phone,
      'symptoms': symptoms,
      'schedule': schedule,
    };
  }

  factory DoctorModel.fromEntity(Doctor doctor) {
    return DoctorModel(
      id: doctor.id,
      name: doctor.name,
      specialty: doctor.specialty,
      rating: doctor.rating,
      imageUrl: doctor.imageUrl,
      avatar: doctor.avatar,
      hospital: doctor.hospital,
      price: doctor.price,
      isAvailable: doctor.isAvailable,
      experience: doctor.experience,
      about: doctor.about,
      phone: doctor.phone,
      symptoms: doctor.symptoms,
      schedule: doctor.schedule,
    );
  }
}
