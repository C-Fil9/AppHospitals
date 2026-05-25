import '../../domain/entities/medical_record.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId;

class MedicalRecordModel extends MedicalRecord {
  const MedicalRecordModel({
    required super.id,
    required super.patientId,
    required super.doctorId,
    super.appointmentId,
    super.doctorName,
    required super.diagnosis,
    required super.prescription,
    super.notes,
    required super.date,
    required super.createdAt,
  });

  static String _extractId(dynamic idVal) {
    if (idVal is ObjectId) return idVal.toHexString();
    return idVal?.toString() ?? '';
  }

  static DateTime _parseDateTime(dynamic val) {
    if (val == null) return DateTime.now();
    if (val is DateTime) return val;
    return DateTime.tryParse(val.toString()) ?? DateTime.now();
  }

  /// Parse prescription field - handles Array of Objects from MongoDB
  /// Each object has: { name, dosage, instructions, _id }
  static List<Prescription> _parsePrescription(dynamic val) {
    if (val == null) return [];
    if (val is List) {
      return val.map((item) {
        if (item is Map<String, dynamic>) {
          return Prescription(
            name: item['name'] as String? ?? '',
            dosage: item['dosage'] as String? ?? '',
            instructions: item['instructions'] as String? ?? '',
          );
        }
        // Fallback: if it's a plain string
        return Prescription(name: item.toString());
      }).toList();
    }
    if (val is String && val.isNotEmpty) {
      return [Prescription(name: val)];
    }
    return [];
  }

  factory MedicalRecordModel.fromJson(Map<String, dynamic> json) {
    final createdAt = _parseDateTime(json['createdAt']);
    final date = json['date'] != null ? _parseDateTime(json['date']) : createdAt;

    return MedicalRecordModel(
      id: _extractId(json['_id']) != '' ? _extractId(json['_id']) : _extractId(json['id']),
      patientId: _extractId(json['userId']) != '' 
          ? _extractId(json['userId']) 
          : (json['patientId'] as String? ?? ''),
      doctorId: _extractId(json['doctorId']),
      appointmentId: _extractId(json['appointmentId']),
      doctorName: json['doctorName'] as String? ?? '',
      diagnosis: json['diagnosis'] as String? ?? '',
      prescription: _parsePrescription(json['prescription']),
      notes: json['doctorNotes'] as String? ?? json['notes'] as String? ?? '',
      date: date,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': patientId.isNotEmpty ? ObjectId.fromHexString(patientId) : null,
      'doctorId': doctorId.isNotEmpty ? ObjectId.fromHexString(doctorId) : null,
      'appointmentId': appointmentId.isNotEmpty ? ObjectId.fromHexString(appointmentId) : null,
      'doctorName': doctorName,
      'diagnosis': diagnosis,
      'prescription': prescription.map((p) => {
        'name': p.name,
        'dosage': p.dosage,
        'instructions': p.instructions,
      }).toList(),
      'doctorNotes': notes,
      'date': date,
      'createdAt': createdAt,
    };
  }
}
