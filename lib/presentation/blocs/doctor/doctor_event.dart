import 'package:equatable/equatable.dart';

abstract class DoctorEvent extends Equatable {
  const DoctorEvent();

  @override
  List<Object?> get props => [];
}

class LoadDoctors extends DoctorEvent {}

class SearchDoctors extends DoctorEvent {
  final String query;

  const SearchDoctors(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterDoctorsBySpecialty extends DoctorEvent {
  final String specialty;

  const FilterDoctorsBySpecialty(this.specialty);

  @override
  List<Object?> get props => [specialty];
}
