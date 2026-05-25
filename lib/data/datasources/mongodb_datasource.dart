import 'package:flutter/foundation.dart';
import 'package:mongo_dart/mongo_dart.dart';
import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';
import '../models/doctor_model.dart';
import '../models/appointment_model.dart';
import '../models/medical_record_model.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/entities/medical_record.dart';

import '../models/user_model.dart';
import '../models/department_model.dart';
import '../models/payment_model.dart';
import '../models/contact_model.dart';

class MongoDbDatasource {
  Db? _db;

  // Connect to MongoDB
  Future<Db> get database async {
    // Platform check: mongo_dart DOES NOT work on Flutter Web
    if (kIsWeb) {
      throw DatabaseException(
        message:
            'MongoDB direct connection (mongo_dart) is not supported on Web. '
            'Please use a Backend API or MongoDB Atlas Data API for Web support.',
      );
    }

    if (_db != null && _db!.isConnected) {
      return _db!;
    }

    try {
      final connectionString = ApiConstants.mongoConnectionString;
      print('Attempting to connect to MongoDB Atlas...');

      // Detailed logging for debugging (mask password)
      final maskedUri = connectionString.replaceRange(
        connectionString.indexOf(':') + 3,
        connectionString.indexOf('@'),
        '****:****',
      );
      print('URI: $maskedUri');

      _db = await Db.create(connectionString);

      // Set a connection timeout
      await _db!.open().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception(
            'Connection to MongoDB timed out (SRV/DNS lookup may be failing)',
          );
        },
      );

      if (!_db!.isConnected) {
        throw DatabaseException(
          message: 'Failed to establish connection to MongoDB after opening.',
        );
      }

      print('Successfully connected to MongoDB Atlas!');
      return _db!;
    } catch (e) {
      print('MongoDB Connection Error: $e');

      if (e.toString().contains('dns.google.com')) {
        print('CRITICAL: DNS resolution for MongoDB Atlas SRV failed.');
        print(
          'FIX: Ensure your device has internet access and can reach dns.google.com.',
        );
        print(
          'ALTERNATE FIX: If this persists, try using a standard mongodb:// (non-SRV) connection string.',
        );
      }

      // Reset _db to allow retry
      _db = null;

      throw DatabaseException(
        message: 'Failed to connect to MongoDB: ${e.toString()}',
      );
    }
  }

  // Close connection
  Future<void> close() async {
    if (_db != null && _db!.isConnected) {
      await _db!.close();
    }
  }

  // ==================== DOCTORS ====================

  Future<List<DoctorModel>> getDoctors() async {
    if (kIsWeb) {
      // Mock data for Web
      return [
        DoctorModel(
          id: '1',
          name: 'Dr. Sarah Johnson',
          specialty: 'Cardiology',
          imageUrl: 'assets/images/doctor1.png',
          avatar: 'assets/images/doctor1.png',
          hospital: 'CFil Central Hospital',
          price: 500,
          rating: 4.8,
          experience: 15,
          about: 'Expert in heart-related conditions with 15 years experience.',
          isAvailable: true,
          symptoms: const ['Chest Pain', 'Shortness of Breath'],
          schedule: const ['Mon-Fri: 08:00 - 17:00'],
        ),
        DoctorModel(
          id: '2',
          name: 'Dr. Michael Chen',
          specialty: 'Pediatrics',
          imageUrl: 'assets/images/doctor2.png',
          avatar: 'assets/images/doctor2.png',
          hospital: 'CFil Children Clinic',
          price: 300,
          rating: 4.9,
          experience: 10,
          about: 'Specializes in child healthcare and vaccinations.',
          isAvailable: true,
          symptoms: const ['Fever', 'Cough', 'Growth monitoring'],
          schedule: const ['Mon-Sat: 09:00 - 18:00'],
        ),
        DoctorModel(
          id: '3',
          name: 'Dr. Emily Brown',
          specialty: 'Dermatology',
          imageUrl: 'assets/images/doctor3.png',
          avatar: 'assets/images/doctor3.png',
          hospital: 'CFil Skin Center',
          price: 400,
          rating: 4.7,
          experience: 8,
          about: 'Focuses on skin health and cosmetic treatments.',
          isAvailable: true,
          symptoms: const ['Acne', 'Rash', 'Skin Checkup'],
          schedule: const ['Tue-Sun: 10:00 - 19:00'],
        ),
      ];
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.doctorsCollection);
      final result = await collection.find().toList();
      return result.map((doc) => DoctorModel.fromJson(doc)).toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch doctors: $e');
    }
  }

  Future<List<DepartmentModel>> getDepartments() async {
    if (kIsWeb) {
      return [
        const DepartmentModel(
          id: '1',
          name: 'General',
          icon: 'medical_services',
        ),
        const DepartmentModel(
          id: '2',
          name: 'Dental',
          icon: 'sentiment_satisfied_alt',
        ),
        const DepartmentModel(id: '3', name: 'Cardiology', icon: 'favorite'),
        const DepartmentModel(id: '4', name: 'Pediatrics', icon: 'child_care'),
        const DepartmentModel(id: '5', name: 'Neurology', icon: 'psychology'),
        const DepartmentModel(
          id: '6',
          name: 'Orthopedics',
          icon: 'accessibility_new',
        ),
      ];
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.departmentsCollection);
      final result = await collection.find().toList();
      return result.map((json) => DepartmentModel.fromJson(json)).toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch departments: $e');
    }
  }

  Future<List<PaymentModel>> getPaymentsForUser(String userId) async {
    if (kIsWeb) {
      return [
        PaymentModel(
          id: 'pay1',
          patientId: userId,
          appointmentId: 'app1',
          amount: 500,
          date: DateTime.now().subtract(const Duration(days: 5)),
          status: 'Paid',
          method: 'Credit Card',
        ),
        PaymentModel(
          id: 'pay2',
          patientId: userId,
          appointmentId: 'app2',
          amount: 300,
          date: DateTime.now().subtract(const Duration(days: 12)),
          status: 'Paid',
          method: 'Insurance',
        ),
      ];
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.paymentsCollection);
      final result = await collection.find({'userId': ObjectId.parse(userId)}).toList();
      return result.map((json) => PaymentModel.fromJson(json)).toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch payments: $e');
    }
  }

  Future<List<DoctorModel>> searchDoctors(String query) async {
    if (kIsWeb) {
      final doctors = await getDoctors();
      return doctors
          .where((d) => d.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.doctorsCollection);
      final result =
          await collection
              .find(where.match('name', query, caseInsensitive: true))
              .toList();
      return result.map((doc) => DoctorModel.fromJson(doc)).toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to search doctors: $e');
    }
  }

  Future<List<DoctorModel>> filterBySpecialty(String specialty) async {
    if (kIsWeb) {
      final doctors = await getDoctors();
      return doctors.where((d) => d.specialty == specialty).toList();
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.doctorsCollection);
      final result =
          await collection.find(where.eq('specialty', specialty)).toList();
      return result.map((doc) => DoctorModel.fromJson(doc)).toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to filter doctors: $e');
    }
  }

  Future<DoctorModel> getDoctorById(String id) async {
    if (kIsWeb) {
      final doctors = await getDoctors();
      return doctors.firstWhere(
        (d) => d.id == id,
        orElse: () => throw DatabaseException(message: 'Doctor not found'),
      );
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.doctorsCollection);
      final result = await collection.findOne(
        where.eq('_id', ObjectId.parse(id)),
      );
      if (result == null) {
        throw DatabaseException(message: 'Doctor not found');
      }
      return DoctorModel.fromJson(result);
    } catch (e) {
      throw DatabaseException(message: 'Failed to get doctor: $e');
    }
  }

  // ==================== APPOINTMENTS ====================

  Future<AppointmentModel> bookAppointment(
    Map<String, dynamic> appointmentData,
  ) async {
    if (kIsWeb) {
      appointmentData['_id'] =
          'mock_id_${DateTime.now().millisecondsSinceEpoch}';
      return AppointmentModel.fromJson(appointmentData);
    }
    try {
      final db = await database;
      // print for debugging
      print('Inserting appointment data: $appointmentData');
      
      final collection = db.collection(ApiConstants.appointmentsCollection);
      final result = await collection.insertOne(appointmentData);
      
      if (result.isSuccess) {
        appointmentData['_id'] = result.id;
        try {
          return AppointmentModel.fromJson(appointmentData);
        } catch (parseError) {
          print('Error parsing AppointmentModel: $parseError');
          throw DatabaseException(message: 'Data parsing error: $parseError');
        }
      }
      
      final detailedError = result.writeError?.errmsg ?? 'Unknown MongoDB error';
      print('Insert failed. writeError: $detailedError');
      throw DatabaseException(message: 'Failed to book appointment: $detailedError');
    } catch (e, stack) {
      print('Exception in bookAppointment: $e\n$stack');
      if (e is DatabaseException) rethrow;
      throw DatabaseException(message: 'Failed to book appointment Exception: $e');
    }
  }

  Future<List<AppointmentModel>> getAppointments(String patientId) async {
    if (kIsWeb) {
      return [
        AppointmentModel(
          id: '101',
          patientId: patientId,
          patientName: 'Test Patient',
          doctorId: '1',
          doctorName: 'Dr. Sarah Johnson',
          dateTime: DateTime.now().add(const Duration(days: 1)),
          symptoms: 'Heard palpitations',
          status: AppointmentStatus.pending,
          createdAt: DateTime.now(),
        ),
      ];
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.appointmentsCollection);
      final result =
          await collection
              .find(
                where
                    .eq('userId', ObjectId.parse(patientId))
                    .sortBy('date', descending: true),
              )
              .toList();
      return result.map((doc) => AppointmentModel.fromJson(doc)).toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch appointments: $e');
    }
  }

  Future<void> cancelAppointment(String appointmentId) async {
    if (kIsWeb) return;
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.appointmentsCollection);
      await collection.updateOne(
        where.eq('_id', ObjectId.parse(appointmentId)),
        modify.set('status', 'cancelled'),
      );
    } catch (e) {
      throw DatabaseException(message: 'Failed to cancel appointment: $e');
    }
  }

  Future<void> updateAppointmentPayment({
    required String appointmentId,
    required String paymentStatus,
    String? transactionId,
  }) async {
    if (kIsWeb) return;
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.appointmentsCollection);
      var mods = modify
          .set('paymentStatus', paymentStatus)
          .set('updatedAt', DateTime.now().toIso8601String());
      if (transactionId != null) {
        mods = mods.set('transactionId', transactionId);
      }
      await collection.updateOne(
        where.eq('_id', ObjectId.parse(appointmentId)),
        mods,
      );
    } catch (e) {
      throw DatabaseException(
        message: 'Failed to update appointment payment: $e',
      );
    }
  }

  // ==================== PAYMENT CRUD ====================

  Future<PaymentModel> createPayment(Map<String, dynamic> paymentData) async {
    if (kIsWeb) {
      paymentData['_id'] = 'mock_pay_${DateTime.now().millisecondsSinceEpoch}';
      return PaymentModel.fromJson(paymentData);
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.paymentsCollection);
      final result = await collection.insertOne(paymentData);
      if (result.isSuccess) {
        paymentData['_id'] = result.id;
        return PaymentModel.fromJson(paymentData);
      }
      throw DatabaseException(message: 'Failed to create payment');
    } catch (e) {
      throw DatabaseException(message: 'Failed to create payment: $e');
    }
  }

  Future<void> updatePaymentStatus(String paymentId, String status) async {
    if (kIsWeb) return;
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.paymentsCollection);
      await collection.updateOne(
        where.eq('_id', ObjectId.parse(paymentId)),
        modify
            .set('status', status)
            .set('updatedAt', DateTime.now().toIso8601String()),
      );
    } catch (e) {
      throw DatabaseException(message: 'Failed to update payment status: $e');
    }
  }

  // ==================== MEDICAL RECORDS ====================

  Future<List<MedicalRecordModel>> getMedicalRecords(String patientId) async {
    if (kIsWeb) {
      return [
        MedicalRecordModel(
          id: 'm1',
          patientId: patientId,
          doctorId: '2',
          doctorName: 'Dr. Michael Chen',
          diagnosis: 'Common Flu',
          prescription: const [
            Prescription(name: 'Paracetamol 500mg', dosage: '1 viên', instructions: '3 lần/ngày sau ăn'),
            Prescription(name: 'Vitamin C', dosage: '1 viên', instructions: '1 lần/ngày'),
          ],
          notes: 'Patient felt better after 3 days.',
          date: DateTime.now().subtract(const Duration(days: 30)),
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
        ),
      ];
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.medicalRecordsCollection);
      final doctorsCollection = db.collection(ApiConstants.doctorsCollection);
      
      final result = await collection
          .find(
            where
                .eq('userId', ObjectId.parse(patientId))
                .sortBy('createdAt', descending: true),
          )
          .toList();
      
      // Look up doctor names
      final List<MedicalRecordModel> records = [];
      for (final doc in result) {
        String doctorName = '';
        try {
          final doctorId = doc['doctorId'];
          if (doctorId != null) {
            final doctorDoc = await doctorsCollection.findOne(
              where.eq('_id', doctorId is ObjectId ? doctorId : ObjectId.parse(doctorId.toString())),
            );
            if (doctorDoc != null) {
              doctorName = doctorDoc['name'] as String? ?? '';
            }
          }
        } catch (_) {}
        
        doc['doctorName'] = doctorName;
        records.add(MedicalRecordModel.fromJson(doc));
      }
      
      return records;
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch medical records: $e');
    }
  }

  Future<MedicalRecordModel> getMedicalRecordById(String id) async {
    if (kIsWeb) {
      final records = await getMedicalRecords('test_patient_id');
      return records.firstWhere(
        (r) => r.id == id,
        orElse:
            () => throw DatabaseException(message: 'Medical record not found'),
      );
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.medicalRecordsCollection);
      final result = await collection.findOne(
        where.eq('_id', ObjectId.parse(id)),
      );
      if (result == null) {
        throw DatabaseException(message: 'Medical record not found');
      }
      return MedicalRecordModel.fromJson(result);
    } catch (e) {
      throw DatabaseException(message: 'Failed to get medical record: $e');
    }
  }

  // ==================== AUTHENTICATION ====================

  Future<UserModel> register(UserModel user) async {
    if (kIsWeb) {
      // Mock for Web
      return user;
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.usersCollection);

      // Check if user already exists
      final existingUser = await collection.findOne(
        where.eq('email', user.email),
      );
      if (existingUser != null) {
        throw DatabaseException(message: 'User with this email already exists');
      }

      final userData = user.toJson();
      final result = await collection.insertOne(userData);

      if (result.isSuccess) {
        userData['_id'] = result.id;
        return UserModel.fromJson(userData);
      }
      throw DatabaseException(message: 'Failed to register user');
    } catch (e) {
      throw DatabaseException(message: 'Registration error: $e');
    }
  }

  Future<UserModel> login(String email, String password) async {
    if (kIsWeb) {
      // Mock for Web
      if (email == 'test@example.com' && password == 'password') {
        return UserModel(
          id: 'mock_user_id',
          name: 'Test User',
          email: email,
          phone: '0123456789',
          password: password,
        );
      }
      throw DatabaseException(message: 'Invalid credentials (Mock)');
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.usersCollection);
      final result = await collection.findOne(
        where.eq('email', email).and(where.eq('password', password)),
      );

      if (result == null) {
        throw DatabaseException(message: 'Invalid email or password');
      }
      return UserModel.fromJson(result);
    } catch (e) {
      throw DatabaseException(message: 'Login error: $e');
    }
  }

  Future<UserModel?> getUserById(String id) async {
    if (kIsWeb) return null;
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.usersCollection);
      final result = await collection.findOne(
        where.eq('_id', ObjectId.parse(id)),
      );
      if (result == null) return null;
      return UserModel.fromJson(result);
    } catch (e) {
      throw DatabaseException(message: 'Failed to get user: $e');
    }
  }

  Future<UserModel> updateUser(UserModel user) async {
    if (kIsWeb) return user;
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.usersCollection);
      
      await collection.updateOne(
        where.eq('_id', ObjectId.parse(user.id)),
        modify
          .set('name', user.name)
          .set('phone', user.phone)
          .set('password', user.password)
          .set('updatedAt', DateTime.now().toIso8601String()),
      );
      
      return user;
    } catch (e) {
      throw DatabaseException(message: 'Failed to update user: $e');
    }
  }

  Future<ContactModel> createContact(Map<String, dynamic> contactData) async {
    if (kIsWeb) {
      return ContactModel.fromJson({
        ...contactData,
        '_id': ObjectId().toHexString(),
        'status': 'pending',
        'createdAt': DateTime.now(),
      });
    }
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.contactsCollection);
      
      // Ensure specific fields are treated as DateTime for Mongo
      if (contactData['createdAt'] is String) {
        contactData['createdAt'] = DateTime.tryParse(contactData['createdAt']) ?? DateTime.now();
      }
      
      final result = await collection.insertOne(contactData);
      if (result.isSuccess) {
        final insertedId = result.id as ObjectId;
        final insertedDoc = await collection.findOne(where.id(insertedId));
        if (insertedDoc != null) {
          return ContactModel.fromJson(insertedDoc);
        }
      }
      throw DatabaseException(message: 'Failed to create contact');
    } catch (e) {
      throw DatabaseException(message: 'Failed to create contact: $e');
    }
  }

  Future<List<ContactModel>> getContactsByEmail(String email) async {
    if (kIsWeb) return [];
    try {
      final db = await database;
      final collection = db.collection(ApiConstants.contactsCollection);
      final result = await collection
          .find(where.eq('email', email).sortBy('createdAt', descending: false))
          .toList();
      return result.map((json) => ContactModel.fromJson(json)).toList();
    } catch (e) {
      throw DatabaseException(message: 'Failed to fetch contacts: $e');
    }
  }
}
