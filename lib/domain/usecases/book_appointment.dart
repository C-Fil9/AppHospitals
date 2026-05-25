import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/appointment.dart';
import '../repositories/appointment_repository.dart';

class BookAppointment {
  final AppointmentRepository repository;

  BookAppointment(this.repository);

  Future<Either<Failure, Appointment>> call({
    required String patientId,
    required String patientName,
    required String patientEmail,
    required String doctorId,
    required String doctorName,
    required DateTime dateTime,
    required String symptoms,
    num price = 0,
    String paymentMethod = 'counter',
  }) async {
    return await repository.bookAppointment(
      patientId: patientId,
      patientName: patientName,
      patientEmail: patientEmail,
      doctorId: doctorId,
      doctorName: doctorName,
      dateTime: dateTime,
      symptoms: symptoms,
      price: price,
      paymentMethod: paymentMethod,
    );
  }
}

class GetAppointments {
  final AppointmentRepository repository;

  GetAppointments(this.repository);

  Future<Either<Failure, List<Appointment>>> call(String patientId) async {
    return await repository.getAppointments(patientId);
  }
}
