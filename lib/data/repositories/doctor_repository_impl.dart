import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/doctor.dart';
import '../../domain/repositories/doctor_repository.dart';
import '../datasources/mongodb_datasource.dart';

class DoctorRepositoryImpl implements DoctorRepository {
  final MongoDbDatasource datasource;

  DoctorRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, List<Doctor>>> getDoctors() async {
    try {
      final doctors = await datasource.getDoctors();
      return Right(doctors);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Doctor>>> searchDoctors(String query) async {
    try {
      final doctors = await datasource.searchDoctors(query);
      return Right(doctors);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Doctor>>> filterBySpecialty(
      String specialty) async {
    try {
      final doctors = await datasource.filterBySpecialty(specialty);
      return Right(doctors);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Doctor>> getDoctorById(String id) async {
    try {
      final doctor = await datasource.getDoctorById(id);
      return Right(doctor);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
