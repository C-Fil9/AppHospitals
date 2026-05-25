import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  // MongoDB Connection
  static String get mongoConnectionString =>
      dotenv.env['MONGODB_URI'] ?? 'mongodb://localhost:27017/cfil_clinic';
  static const String databaseName = 'BV';

  // Collections
  static const String doctorsCollection = 'doctors';
  static const String appointmentsCollection = 'appointments';
  static const String medicalRecordsCollection = 'medicalrecords';
  static const String patientsCollection = 'patients';
  static const String usersCollection = 'users';
  static const String departmentsCollection = 'departments';
  static const String paymentsCollection = 'payments';
  static const String contactsCollection = 'contacts';

  // API Base URL (if using REST API backend)
  static const String baseUrl = 'http://localhost:3000/api';

  // Endpoints
  static const String doctorsEndpoint = '/doctors';
  static const String appointmentsEndpoint = '/appointments';
  static const String bookAppointmentEndpoint = '/appointments/book';
  static const String medicalRecordsEndpoint = '/medical-records';
}
