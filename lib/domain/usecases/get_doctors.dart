import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/doctor.dart';
import '../repositories/doctor_repository.dart';

class GetDoctors {
  final DoctorRepository repository;

  GetDoctors(this.repository);

  Future<Either<Failure, List<Doctor>>> call() async {
    return await repository.getDoctors();
  }
}

class SearchDoctors {
  final DoctorRepository repository;

  SearchDoctors(this.repository);

  Future<Either<Failure, List<Doctor>>> call(String query) async {
    return await repository.searchDoctors(query);
  }
}

class FilterDoctorsBySpecialty {
  final DoctorRepository repository;

  FilterDoctorsBySpecialty(this.repository);

  Future<Either<Failure, List<Doctor>>> call(String specialty) async {
    return await repository.filterBySpecialty(specialty);
  }
}
