import 'package:equatable/equatable.dart';
import '../../../domain/entities/medical_record.dart';

abstract class MedicalRecordState extends Equatable {
  const MedicalRecordState();

  @override
  List<Object?> get props => [];
}

class MedicalRecordInitial extends MedicalRecordState {}

class MedicalRecordLoading extends MedicalRecordState {}

class MedicalRecordLoaded extends MedicalRecordState {
  final List<MedicalRecord> records;

  const MedicalRecordLoaded(this.records);

  @override
  List<Object?> get props => [records];
}

class MedicalRecordError extends MedicalRecordState {
  final String message;

  const MedicalRecordError(this.message);

  @override
  List<Object?> get props => [message];
}
