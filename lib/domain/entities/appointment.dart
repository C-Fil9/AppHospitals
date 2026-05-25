import 'package:equatable/equatable.dart';

enum AppointmentStatus { pending, confirmed, completed, cancelled }

class Appointment extends Equatable {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final DateTime dateTime;
  final String symptoms;
  final AppointmentStatus status;
  final DateTime createdAt;
  // Payment fields
  final num price;
  final String paymentStatus; // 'unpaid', 'pending', 'paid'
  final String paymentMethod; // 'counter', 'qr'
  final String transactionId;

  const Appointment({
    required this.id,
    required this.patientId,
    this.patientName = '',
    required this.doctorId,
    this.doctorName = '',
    required this.dateTime,
    required this.symptoms,
    this.status = AppointmentStatus.pending,
    required this.createdAt,
    this.price = 0,
    this.paymentStatus = 'unpaid',
    this.paymentMethod = 'counter',
    this.transactionId = '',
  });

  @override
  List<Object?> get props => [
        id,
        patientId,
        patientName,
        doctorId,
        doctorName,
        dateTime,
        symptoms,
        status,
        createdAt,
        price,
        paymentStatus,
        paymentMethod,
        transactionId,
      ];
}
