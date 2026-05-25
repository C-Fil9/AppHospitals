import 'package:equatable/equatable.dart';

abstract class MedicalRecordEvent extends Equatable {
  const MedicalRecordEvent();

  @override
  List<Object?> get props => [];
}

class LoadMedicalRecords extends MedicalRecordEvent {
  final String patientId;

  const LoadMedicalRecords(this.patientId);

  @override
  List<Object?> get props => [patientId];
}
