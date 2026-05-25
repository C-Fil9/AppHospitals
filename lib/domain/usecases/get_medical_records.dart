import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/medical_record.dart';
import '../repositories/medical_record_repository.dart';

class GetMedicalRecords {
  final MedicalRecordRepository repository;

  GetMedicalRecords(this.repository);

  Future<Either<Failure, List<MedicalRecord>>> call(String patientId) async {
    return await repository.getMedicalRecords(patientId);
  }
}
