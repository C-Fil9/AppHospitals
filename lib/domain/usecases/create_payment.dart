import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

class CreatePayment {
  final PaymentRepository repository;

  CreatePayment(this.repository);

  Future<Payment> call({
    required String appointmentId,
    required String userId,
    required num amount,
    required String method,
    required String content,
  }) async {
    return await repository.createPayment(
      appointmentId: appointmentId,
      userId: userId,
      amount: amount,
      method: method,
      content: content,
    );
  }
}
