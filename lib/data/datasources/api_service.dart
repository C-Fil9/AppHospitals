import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Interceptor for logging
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          print('API Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('API Response: ${response.statusCode}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('API Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  // POST /api/appointments/book
  Future<Map<String, dynamic>> bookAppointment({
    required String patientId,
    required String doctorId,
    required String dateTime,
    required String symptoms,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.bookAppointmentEndpoint,
        data: {
          'patientId': patientId,
          'doctorId': doctorId,
          'dateTime': dateTime,
          'symptoms': symptoms,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data as Map<String, dynamic>;
      }

      throw ServerException(
        message: 'Unexpected response',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw ServerException(
          message: 'Bad Request: Invalid appointment data. Please check your input.',
          statusCode: 400,
        );
      } else if (e.response?.statusCode == 500) {
        throw ServerException(
          message: 'Server Error: Something went wrong on our end. Please try again later.',
          statusCode: 500,
        );
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException(message: 'Connection timeout. Please check your internet.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw NetworkException(message: 'No internet connection.');
      }
      throw ServerException(
        message: e.message ?? 'An unknown error occurred',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      if (e is ServerException || e is NetworkException) rethrow;
      throw ServerException(message: 'Unexpected error: $e');
    }
  }

  // GET Doctors
  Future<List<Map<String, dynamic>>> getDoctors() async {
    try {
      final response = await _dio.get(ApiConstants.doctorsEndpoint);
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to fetch doctors',
        statusCode: e.response?.statusCode,
      );
    }
  }

  // GET Medical Records
  Future<List<Map<String, dynamic>>> getMedicalRecords(String patientId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.medicalRecordsEndpoint}/$patientId',
      );
      return List<Map<String, dynamic>>.from(response.data);
    } on DioException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to fetch medical records',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
