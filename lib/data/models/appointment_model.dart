import '../../domain/entities/appointment.dart';
import 'package:mongo_dart/mongo_dart.dart' show ObjectId;

class AppointmentModel extends Appointment {
  const AppointmentModel({
    required super.id,
    required super.patientId,
    super.patientName,
    required super.doctorId,
    super.doctorName,
    required super.dateTime,
    required super.symptoms,
    super.status,
    required super.createdAt,
    super.price,
    super.paymentStatus,
    super.paymentMethod,
    super.transactionId,
  });

  static String _extractId(dynamic idVal) {
    if (idVal is ObjectId) return idVal.toHexString();
    return idVal?.toString() ?? '';
  }

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDateTime;
    if (json['date'] != null) {
      if (json['date'] is DateTime) {
        parsedDateTime = json['date'] as DateTime;
      } else {
        parsedDateTime = DateTime.tryParse(json['date'].toString()) ?? DateTime.now();
      }
    } else if (json['dateTime'] != null) {
      if (json['dateTime'] is DateTime) {
        parsedDateTime = json['dateTime'] as DateTime;
      } else {
        parsedDateTime = DateTime.tryParse(json['dateTime'].toString()) ?? DateTime.now();
      }
    } else {
      parsedDateTime = DateTime.now();
    }

    DateTime parsedCreatedAt;
    if (json['createdAt'] != null) {
      if (json['createdAt'] is DateTime) {
        parsedCreatedAt = json['createdAt'] as DateTime;
      } else {
        parsedCreatedAt = DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now();
      }
    } else {
      parsedCreatedAt = DateTime.now();
    }

    return AppointmentModel(
      id: _extractId(json['_id']) != '' ? _extractId(json['_id']) : _extractId(json['id']),
      patientId: _extractId(json['userId']) != '' ? _extractId(json['userId']) : (json['patientId'] as String? ?? ''),
      patientName: json['fullName'] as String? ?? json['patientName'] as String? ?? '',
      doctorId: _extractId(json['doctorId']),
      doctorName: json['doctorName'] as String? ?? '',
      dateTime: parsedDateTime,
      symptoms: json['description'] as String? ?? json['symptoms'] as String? ?? '',
      status: _parseStatus(json['status'] as String?),
      createdAt: parsedCreatedAt,
      price: json['price'] as num? ?? 0,
      paymentStatus: json['paymentStatus'] as String? ?? 'unpaid',
      paymentMethod: json['paymentMethod'] as String? ?? 'counter',
      transactionId: json['transactionId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': patientId.isNotEmpty ? ObjectId.fromHexString(patientId) : null,
      'doctorId': doctorId.isNotEmpty ? ObjectId.fromHexString(doctorId) : null,
      'fullName': patientName,
      'doctorName': doctorName,
      'date': dateTime, // Store as DateTime for Mongo
      'time': '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}',
      'description': symptoms,
      'status': status.name.substring(0, 1).toUpperCase() + status.name.substring(1), // Capitalize
      'createdAt': createdAt,
      'price': price,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
    };
  }

  static AppointmentStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'confirmed':
        return AppointmentStatus.confirmed;
      case 'completed':
        return AppointmentStatus.completed;
      case 'cancelled':
        return AppointmentStatus.cancelled;
      case 'pending':
      default:
        return AppointmentStatus.pending;
    }
  }

  factory AppointmentModel.fromEntity(Appointment appointment) {
    return AppointmentModel(
      id: appointment.id,
      patientId: appointment.patientId,
      patientName: appointment.patientName,
      doctorId: appointment.doctorId,
      doctorName: appointment.doctorName,
      dateTime: appointment.dateTime,
      symptoms: appointment.symptoms,
      status: appointment.status,
      createdAt: appointment.createdAt,
      price: appointment.price,
      paymentStatus: appointment.paymentStatus,
      paymentMethod: appointment.paymentMethod,
      transactionId: appointment.transactionId,
    );
  }
}
