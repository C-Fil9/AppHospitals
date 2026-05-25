import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_medical_records.dart';
import 'medical_record_event.dart';
import 'medical_record_state.dart';

class MedicalRecordBloc
    extends Bloc<MedicalRecordEvent, MedicalRecordState> {
  final GetMedicalRecords getMedicalRecords;

  MedicalRecordBloc({required this.getMedicalRecords})
      : super(MedicalRecordInitial()) {
    on<LoadMedicalRecords>(_onLoadMedicalRecords);
  }

  Future<void> _onLoadMedicalRecords(
    LoadMedicalRecords event,
    Emitter<MedicalRecordState> emit,
  ) async {
    emit(MedicalRecordLoading());
    final result = await getMedicalRecords(event.patientId);
    result.fold(
      (failure) => emit(MedicalRecordError(failure.message)),
      (records) => emit(MedicalRecordLoaded(records)),
    );
  }
}
