import '../entities/payment.dart';

abstract class PaymentRepository {
  Future<List<Payment>> getPaymentsForUser(String userId);
  Future<Payment> createPayment({
    required String appointmentId,
    required String userId,
    required num amount,
    required String method,
    required String content,
  });
  Future<void> updatePaymentStatus(String paymentId, String status);
  Future<bool> checkSepayTransaction(String content, num amount);
}
