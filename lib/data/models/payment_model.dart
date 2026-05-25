import 'package:mongo_dart/mongo_dart.dart' show ObjectId;
import '../../domain/entities/payment.dart';

class PaymentModel extends Payment {
  const PaymentModel({
    required super.id,
    required super.patientId,
    required super.appointmentId,
    required super.amount,
    required super.date,
    required super.status,
    required super.method,
    super.content,
  });

  static String _extractId(dynamic idVal) {
    if (idVal is ObjectId) return idVal.toHexString();
    return idVal?.toString() ?? '';
  }

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    if (json['date'] != null) {
      parsedDate = json['date'] is DateTime ? json['date'] : DateTime.parse(json['date'].toString());
    } else if (json['createdAt'] != null) {
      parsedDate = json['createdAt'] is DateTime ? json['createdAt'] : DateTime.parse(json['createdAt'].toString());
    } else {
      parsedDate = DateTime.now();
    }

    return PaymentModel(
      id: _extractId(json['_id']) != '' ? _extractId(json['_id']) : _extractId(json['id']),
      patientId: _extractId(json['userId']) != '' ? _extractId(json['userId']) : (json['patientId'] as String? ?? ''),
      appointmentId: _extractId(json['appointmentId']) != '' ? _extractId(json['appointmentId']) : (json['appointment_id'] as String? ?? ''),
      amount: json['amount'] as num? ?? 0,
      date: parsedDate,
      status: json['status'] as String? ?? 'pending',
      method: json['method'] as String? ?? 'counter',
      content: json['content'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': patientId.isNotEmpty ? ObjectId.fromHexString(patientId) : null,
      'appointmentId': appointmentId.isNotEmpty ? ObjectId.fromHexString(appointmentId) : null,
      'amount': amount,
      'method': method,
      'content': content,
      'status': status,
      'date': date,
    };
  }
}
