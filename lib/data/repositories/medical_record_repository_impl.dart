import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/medical_record.dart';
import '../../domain/repositories/medical_record_repository.dart';
import '../datasources/mongodb_datasource.dart';

class MedicalRecordRepositoryImpl implements MedicalRecordRepository {
  final MongoDbDatasource datasource;

  MedicalRecordRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, List<MedicalRecord>>> getMedicalRecords(
      String patientId) async {
    try {
      final records = await datasource.getMedicalRecords(patientId);
      return Right(records);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MedicalRecord>> getMedicalRecordById(
      String id) async {
    try {
      final record = await datasource.getMedicalRecordById(id);
      return Right(record);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
