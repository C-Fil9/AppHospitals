import 'package:equatable/equatable.dart';

abstract class AppointmentEvent extends Equatable {
  const AppointmentEvent();

  @override
  List<Object?> get props => [];
}

class BookNewAppointment extends AppointmentEvent {
  final String patientId;
  final String patientName;
  final String patientEmail;
  final String doctorId;
  final String doctorName;
  final DateTime dateTime;
  final String symptoms;
  final num price;
  final String paymentMethod; // 'qr' or 'counter'

  const BookNewAppointment({
    required this.patientId,
    required this.patientName,
    required this.patientEmail,
    required this.doctorId,
    required this.doctorName,
    required this.dateTime,
    required this.symptoms,
    this.price = 0,
    this.paymentMethod = 'counter',
  });

  @override
  List<Object?> get props =>
      [patientId, patientName, patientEmail, doctorId, doctorName, dateTime, symptoms, price, paymentMethod];
}

class LoadAppointments extends AppointmentEvent {
  final String patientId;

  const LoadAppointments(this.patientId);

  @override
  List<Object?> get props => [patientId];
}

class CancelAppointmentEvent extends AppointmentEvent {
  final String appointmentId;

  const CancelAppointmentEvent(this.appointmentId);

  @override
  List<Object?> get props => [appointmentId];
}
