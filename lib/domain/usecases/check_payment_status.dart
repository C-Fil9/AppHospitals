import '../repositories/payment_repository.dart';

class CheckPaymentStatus {
  final PaymentRepository repository;

  CheckPaymentStatus(this.repository);

  /// Returns true if the SePay transaction matching [content] and [amount] is found
  Future<bool> call({
    required String content,
    required num amount,
  }) async {
    return await repository.checkSepayTransaction(content, amount);
  }
}
