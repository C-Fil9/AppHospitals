import '../../domain/entities/payment.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/mongodb_datasource.dart';
import '../../core/services/sepay_service.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final MongoDbDatasource datasource;
  final SepayService sepayService;

  PaymentRepositoryImpl({
    required this.datasource,
    required this.sepayService,
  });

  @override
  Future<List<Payment>> getPaymentsForUser(String userId) async {
    return await datasource.getPaymentsForUser(userId);
  }

  @override
  Future<Payment> createPayment({
    required String appointmentId,
    required String userId,
    required num amount,
    required String method,
    required String content,
  }) async {
    final paymentData = {
      'appointmentId': appointmentId,
      'userId': userId,
      'amount': amount,
      'method': method,
      'content': content,
      'status': 'pending',
      'createdAt': DateTime.now().toIso8601String(),
    };
    return await datasource.createPayment(paymentData);
  }

  @override
  Future<void> updatePaymentStatus(String paymentId, String status) async {
    await datasource.updatePaymentStatus(paymentId, status);
  }

  @override
  Future<bool> checkSepayTransaction(String content, num amount) async {
    return await sepayService.checkTransaction(
      content: content,
      amount: amount,
    );
  }
}
