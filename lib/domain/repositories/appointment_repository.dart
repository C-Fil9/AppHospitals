import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/appointment.dart';

abstract class AppointmentRepository {
  Future<Either<Failure, Appointment>> bookAppointment({
    required String patientId,
    required String patientName,
    required String patientEmail,
    required String doctorId,
    required String doctorName,
    required DateTime dateTime,
    required String symptoms,
    num price = 0,
    String paymentMethod = 'counter',
  });

  Future<Either<Failure, List<Appointment>>> getAppointments(String patientId);
  Future<Either<Failure, void>> cancelAppointment(String appointmentId);
}
