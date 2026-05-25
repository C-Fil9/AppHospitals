import 'package:equatable/equatable.dart';
import '../../../domain/entities/doctor.dart';

abstract class DoctorState extends Equatable {
  const DoctorState();

  @override
  List<Object?> get props => [];
}

class DoctorInitial extends DoctorState {}

class DoctorLoading extends DoctorState {}

class DoctorLoaded extends DoctorState {
  final List<Doctor> doctors;
  final String selectedSpecialty;

  const DoctorLoaded({
    required this.doctors,
    this.selectedSpecialty = 'All',
  });

  @override
  List<Object?> get props => [doctors, selectedSpecialty];
}

class DoctorError extends DoctorState {
  final String message;

  const DoctorError(this.message);

  @override
  List<Object?> get props => [message];
}
