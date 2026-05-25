import '../entities/payment.dart';
import '../repositories/payment_repository.dart';

class GetPaymentHistory {
  final PaymentRepository repository;

  GetPaymentHistory(this.repository);

  Future<List<Payment>> call(String userId) async {
    return await repository.getPaymentsForUser(userId);
  }
}
