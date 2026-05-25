import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../datasources/mongodb_datasource.dart';
import '../../core/services/email_service.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final MongoDbDatasource datasource;

  AppointmentRepositoryImpl({required this.datasource});

  @override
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
  }) async {
    try {
      final dateStr = '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
      final timeStr = '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

      final appointmentData = {
        'userId': patientId,
        'patientName': patientName,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'dateTime': dateTime.toIso8601String(),
        'date': dateStr, // Thêm date để tránh lỗi index date_1_time_1
        'time': timeStr, // Thêm time để tránh lỗi index thời gian
        'symptoms': symptoms,
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
        'price': price,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentMethod == 'qr' ? 'pending' : 'unpaid',
      };
      final appointment = await datasource.bookAppointment(appointmentData);
      
      // Send confirmation email
      EmailService().sendAppointmentConfirmation(
        patientName: patientName,
        toEmail: patientEmail,
        doctorName: doctorName,
        dateTime: dateTime,
      );

      return Right(appointment);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Appointment>>> getAppointments(
      String patientId) async {
    try {
      final appointments = await datasource.getAppointments(patientId);
      return Right(appointments);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cancelAppointment(
      String appointmentId) async {
    try {
      await datasource.cancelAppointment(appointmentId);
      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
