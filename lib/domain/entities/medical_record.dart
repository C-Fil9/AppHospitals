import 'package:equatable/equatable.dart';

class Prescription extends Equatable {
  final String name;
  final String dosage;
  final String instructions;

  const Prescription({
    required this.name,
    this.dosage = '',
    this.instructions = '',
  });

  @override
  List<Object?> get props => [name, dosage, instructions];
}

class MedicalRecord extends Equatable {
  final String id;
  final String patientId;
  final String doctorId;
  final String appointmentId;
  final String doctorName;
  final String diagnosis;
  final List<Prescription> prescription;
  final String notes;
  final DateTime date;
  final DateTime createdAt;

  const MedicalRecord({
    required this.id,
    required this.patientId,
    required this.doctorId,
    this.appointmentId = '',
    this.doctorName = '',
    required this.diagnosis,
    required this.prescription,
    this.notes = '',
    required this.date,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        patientId,
        doctorId,
        appointmentId,
        doctorName,
        diagnosis,
        prescription,
        notes,
        date,
        createdAt,
      ];
}
