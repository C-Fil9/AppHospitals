import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SepayService {
  final Dio _dio = Dio();

  // SePay config from .env
  String get _apiKey => dotenv.env['SEPAY_API_KEY'] ?? '';
  String get _bankAccount => dotenv.env['BANK_ACCOUNT'] ?? '';
  String get _bankName => dotenv.env['SEPAY_BANK'] ?? '';

  /// Generate a unique transaction content for matching
  String generateTransactionContent(String appointmentId) {
    return 'PAY $appointmentId';
  }

  /// Generate SePay QR code image URL
  String generateQrUrl({required num amount, required String content}) {
    final url =
        'https://qr.sepay.vn/img?acc=$_bankAccount&bank=$_bankName&amount=${amount.toInt()}&des=$content';
    print('SePay QR URL: $url');
    print('Bank Account: $_bankAccount, Bank: $_bankName');
    return url;
  }

  /// Get bank account info for manual transfer
  Map<String, String> getBankInfo() {
    return {'accountNumber': _bankAccount, 'bankName': _bankName};
  }

  /// Check SePay transactions to find matching payment
  /// Uses SePay API v2: GET /userapi/transactions/list
  Future<bool> checkTransaction({
    required String content,
    required num amount,
  }) async {
    try {
      final response = await _dio.get(
        'https://my.sepay.vn/userapi/transactions/list',
        queryParameters: {
          'transaction_date_min':
              DateTime.now()
                  .subtract(const Duration(minutes: 30))
                  .toIso8601String()
                  .split('T')[0],
          'amount_in': amount.toInt(),
          'limit': 20,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final transactions = data['transactions'] as List? ?? [];

        // Search for transaction with matching content
        for (final tx in transactions) {
          final txContent =
              (tx['transaction_content'] as String? ?? '').toUpperCase();
          final txAmount = tx['amount_in'] as num? ?? 0;

          if (txContent.contains(content.toUpperCase()) && txAmount >= amount) {
            print(
              'SePay: Found matching transaction! Content: $txContent, Amount: $txAmount',
            );
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      print('SePay API Error: $e');
      return false;
    }
  }
}
