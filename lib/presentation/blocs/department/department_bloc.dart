import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_departments.dart';
import 'department_event.dart';
import 'department_state.dart';

class DepartmentBloc extends Bloc<DepartmentEvent, DepartmentState> {
  final GetDepartments getDepartments;

  DepartmentBloc({required this.getDepartments}) : super(DepartmentInitial()) {
    on<LoadDepartments>(_onLoadDepartments);
  }

  Future<void> _onLoadDepartments(
      LoadDepartments event, Emitter<DepartmentState> emit) async {
    emit(DepartmentLoading());
    try {
      final departments = await getDepartments();
      emit(DepartmentLoaded(departments));
    } catch (e) {
      emit(DepartmentError(e.toString()));
    }
  }
}
