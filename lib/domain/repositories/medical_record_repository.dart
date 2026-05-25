import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/medical_record.dart';

abstract class MedicalRecordRepository {
  Future<Either<Failure, List<MedicalRecord>>> getMedicalRecords(
      String patientId);
  Future<Either<Failure, MedicalRecord>> getMedicalRecordById(String id);
}
