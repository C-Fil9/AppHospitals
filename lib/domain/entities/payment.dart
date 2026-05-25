import 'package:equatable/equatable.dart';

class Payment extends Equatable {
  final String id;
  final String patientId;
  final String appointmentId;
  final num amount;
  final DateTime date;
  final String status; // 'pending', 'paid', 'cancelled'
  final String method; // 'qr', 'counter'
  final String content; // Transfer description for SePay matching

  const Payment({
    required this.id,
    required this.patientId,
    required this.appointmentId,
    required this.amount,
    required this.date,
    required this.status,
    required this.method,
    this.content = '',
  });

  @override
  List<Object?> get props => [id, patientId, appointmentId, amount, date, status, method, content];
}
