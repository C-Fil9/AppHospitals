import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/book_appointment.dart' as usecases;
import '../../../domain/repositories/appointment_repository.dart';
import 'appointment_event.dart';
import 'appointment_state.dart';

class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  final usecases.BookAppointment bookAppointment;
  final usecases.GetAppointments getAppointments;
  final AppointmentRepository repository;

  AppointmentBloc({
    required this.bookAppointment,
    required this.getAppointments,
    required this.repository,
  }) : super(AppointmentInitial()) {
    on<BookNewAppointment>(_onBookAppointment);
    on<LoadAppointments>(_onLoadAppointments);
    on<CancelAppointmentEvent>(_onCancelAppointment);
  }

  Future<void> _onBookAppointment(
    BookNewAppointment event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(AppointmentLoading());
    final result = await bookAppointment(
      patientId: event.patientId,
      patientName: event.patientName,
      patientEmail: event.patientEmail,
      doctorId: event.doctorId,
      doctorName: event.doctorName,
      dateTime: event.dateTime,
      symptoms: event.symptoms,
      price: event.price,
      paymentMethod: event.paymentMethod,
    );
    result.fold(
      (failure) => emit(AppointmentError(failure.message)),
      (appointment) => emit(AppointmentBooked(appointment)),
    );
  }

  Future<void> _onLoadAppointments(
    LoadAppointments event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(AppointmentLoading());
    final result = await getAppointments(event.patientId);
    result.fold(
      (failure) => emit(AppointmentError(failure.message)),
      (appointments) => emit(AppointmentsLoaded(appointments)),
    );
  }

  Future<void> _onCancelAppointment(
    CancelAppointmentEvent event,
    Emitter<AppointmentState> emit,
  ) async {
    emit(AppointmentLoading());
    final result = await repository.cancelAppointment(event.appointmentId);
    result.fold(
      (failure) => emit(AppointmentError(failure.message)),
      (_) => add(const LoadAppointments('patient_001')),
    );
  }
}
