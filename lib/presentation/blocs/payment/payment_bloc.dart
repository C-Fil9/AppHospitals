import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/get_payments.dart';
import '../../../domain/usecases/create_payment.dart';
import '../../../domain/usecases/check_payment_status.dart';
import '../../../domain/repositories/payment_repository.dart';
import '../../../domain/entities/payment.dart';
import '../../../data/datasources/mongodb_datasource.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final GetPaymentHistory getPaymentHistory;
  final CreatePayment createPayment;
  final CheckPaymentStatus checkPaymentStatus;
  final PaymentRepository paymentRepository;
  final MongoDbDatasource datasource;
  
  Timer? _pollingTimer;
  // Store the created payment to avoid losing it
  Payment? _currentPayment;

  PaymentBloc({
    required this.getPaymentHistory,
    required this.createPayment,
    required this.checkPaymentStatus,
    required this.paymentRepository,
    required this.datasource,
  }) : super(PaymentInitial()) {
    on<LoadPaymentHistory>(_onLoadPaymentHistory);
    on<CreatePaymentEvent>(_onCreatePayment);
    on<CheckPaymentStatusEvent>(_onCheckPaymentStatus);
    on<StopPaymentPolling>(_onStopPolling);
  }

  Future<void> _onLoadPaymentHistory(
      LoadPaymentHistory event, Emitter<PaymentState> emit) async {
    emit(PaymentLoading());
    try {
      final payments = await getPaymentHistory(event.userId);
      emit(PaymentLoaded(payments));
    } catch (e) {
      emit(PaymentError(e.toString()));
    }
  }

  Future<void> _onCreatePayment(
      CreatePaymentEvent event, Emitter<PaymentState> emit) async {
    // Don't emit PaymentLoading here - the UI is already showing the QR
    try {
      final payment = await createPayment(
        appointmentId: event.appointmentId,
        userId: event.userId,
        amount: event.amount,
        method: event.method,
        content: event.content,
      );
      _currentPayment = payment;
      emit(PaymentCreated(payment));
    } catch (e) {
      emit(PaymentError('Lỗi tạo thanh toán: ${e.toString()}'));
    }
  }

  Future<void> _onCheckPaymentStatus(
      CheckPaymentStatusEvent event, Emitter<PaymentState> emit) async {
    try {
      final found = await checkPaymentStatus(
        content: event.content,
        amount: event.amount,
      );

      if (found) {
        // Payment confirmed! Update status in DB
        _pollingTimer?.cancel();
        
        try {
          await paymentRepository.updatePaymentStatus(event.paymentId, 'paid');
        } catch (_) {
          // Non-critical - continue even if DB update fails
        }
        
        try {
          await datasource.updateAppointmentPayment(
            appointmentId: event.appointmentId,
            paymentStatus: 'paid',
            transactionId: event.content,
          );
        } catch (_) {
          // Non-critical - continue even if DB update fails
        }

        // Use stored payment or create a simple success payment object
        final successPayment = _currentPayment ?? Payment(
          id: event.paymentId,
          patientId: '',
          appointmentId: event.appointmentId,
          amount: event.amount,
          date: DateTime.now(),
          status: 'paid',
          method: 'qr',
          content: event.content,
        );
        
        emit(PaymentSuccess(successPayment));
      }
      // If not found, do nothing - the polling timer will try again
    } catch (e) {
      // Don't emit error for polling failures - just log and let timer retry
      print('SePay polling error: $e');
    }
  }

  void _onStopPolling(StopPaymentPolling event, Emitter<PaymentState> emit) {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
