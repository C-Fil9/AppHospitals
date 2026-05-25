import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_doctors.dart' as usecases;
import 'doctor_event.dart';
import 'doctor_state.dart';

class DoctorBloc extends Bloc<DoctorEvent, DoctorState> {
  final usecases.GetDoctors getDoctors;
  final usecases.SearchDoctors searchDoctors;
  final usecases.FilterDoctorsBySpecialty filterDoctorsBySpecialty;

  DoctorBloc({
    required this.getDoctors,
    required this.searchDoctors,
    required this.filterDoctorsBySpecialty,
  }) : super(DoctorInitial()) {
    on<LoadDoctors>(_onLoadDoctors);
    on<SearchDoctors>(_onSearchDoctors);
    on<FilterDoctorsBySpecialty>(_onFilterBySpecialty);
  }

  Future<void> _onLoadDoctors(
    LoadDoctors event,
    Emitter<DoctorState> emit,
  ) async {
    emit(DoctorLoading());
    final result = await getDoctors();
    result.fold(
      (failure) => emit(DoctorError(failure.message)),
      (doctors) => emit(DoctorLoaded(doctors: doctors)),
    );
  }

  Future<void> _onSearchDoctors(
    SearchDoctors event,
    Emitter<DoctorState> emit,
  ) async {
    emit(DoctorLoading());
    if (event.query.isEmpty) {
      final result = await getDoctors();
      result.fold(
        (failure) => emit(DoctorError(failure.message)),
        (doctors) => emit(DoctorLoaded(doctors: doctors)),
      );
    } else {
      final result = await searchDoctors(event.query);
      result.fold(
        (failure) => emit(DoctorError(failure.message)),
        (doctors) => emit(DoctorLoaded(doctors: doctors)),
      );
    }
  }

  Future<void> _onFilterBySpecialty(
    FilterDoctorsBySpecialty event,
    Emitter<DoctorState> emit,
  ) async {
    emit(DoctorLoading());
    if (event.specialty == 'All') {
      final result = await getDoctors();
      result.fold(
        (failure) => emit(DoctorError(failure.message)),
        (doctors) =>
            emit(DoctorLoaded(doctors: doctors, selectedSpecialty: 'All')),
      );
    } else {
      final result = await filterDoctorsBySpecialty(event.specialty);
      result.fold(
        (failure) => emit(DoctorError(failure.message)),
        (doctors) => emit(DoctorLoaded(
            doctors: doctors, selectedSpecialty: event.specialty)),
      );
    }
  }
}
