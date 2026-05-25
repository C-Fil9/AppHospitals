import 'package:equatable/equatable.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class LoadPaymentHistory extends PaymentEvent {
  final String userId;

  const LoadPaymentHistory(this.userId);

  @override
  List<Object?> get props => [userId];
}

class CreatePaymentEvent extends PaymentEvent {
  final String appointmentId;
  final String userId;
  final num amount;
  final String method;
  final String content;

  const CreatePaymentEvent({
    required this.appointmentId,
    required this.userId,
    required this.amount,
    required this.method,
    required this.content,
  });

  @override
  List<Object?> get props => [appointmentId, userId, amount, method, content];
}

class CheckPaymentStatusEvent extends PaymentEvent {
  final String paymentId;
  final String appointmentId;
  final String content;
  final num amount;

  const CheckPaymentStatusEvent({
    required this.paymentId,
    required this.appointmentId,
    required this.content,
    required this.amount,
  });

  @override
  List<Object?> get props => [paymentId, appointmentId, content, amount];
}

class StopPaymentPolling extends PaymentEvent {}
