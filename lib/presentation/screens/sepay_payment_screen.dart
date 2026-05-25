import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/sepay_service.dart';
import '../blocs/payment/payment_bloc.dart';
import '../blocs/payment/payment_event.dart';
import '../blocs/payment/payment_state.dart';

class SepayPaymentScreen extends StatefulWidget {
  final String appointmentId;
  final String userId;
  final num amount;
  final String doctorName;

  const SepayPaymentScreen({
    super.key,
    required this.appointmentId,
    required this.userId,
    required this.amount,
    required this.doctorName,
  });

  @override
  State<SepayPaymentScreen> createState() => _SepayPaymentScreenState();
}

class _SepayPaymentScreenState extends State<SepayPaymentScreen>
    with TickerProviderStateMixin {
  final SepayService _sepayService = SepayService();
  late String _transferContent;
  late String _qrUrl;
  Timer? _pollingTimer;
  Timer? _countdownTimer;
  int _remainingSeconds = 300; // 5 minutes
  bool _paymentSuccess = false;
  String? _paymentId;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _successController;
  late Animation<double> _successScaleAnimation;

  @override
  void initState() {
    super.initState();

    // Generate transaction content and QR
    _transferContent = _sepayService.generateTransactionContent(widget.appointmentId);
    _qrUrl = _sepayService.generateQrUrl(
      amount: widget.amount,
      content: _transferContent,
    );

    // Pulse animation for scanning indicator
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Success animation
    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _successScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );

    // Create payment record in DB
    context.read<PaymentBloc>().add(CreatePaymentEvent(
          appointmentId: widget.appointmentId,
          userId: widget.userId,
          amount: widget.amount,
          method: 'qr',
          content: _transferContent,
        ));
  }

  void _startPolling(String paymentId) {
    _paymentId = paymentId;

    // Start countdown timer
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _remainingSeconds--;
        });
        if (_remainingSeconds <= 0) {
          _countdownTimer?.cancel();
          _pollingTimer?.cancel();
          if (mounted && !_paymentSuccess) {
            _showTimeoutDialog();
          }
        }
      }
    });

    // Start polling SePay API every 5 seconds
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted && !_paymentSuccess) {
        context.read<PaymentBloc>().add(CheckPaymentStatusEvent(
              paymentId: paymentId,
              appointmentId: widget.appointmentId,
              content: _transferContent,
              amount: widget.amount,
            ));
      }
    });
  }

  void _showTimeoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        ),
        title: const Row(
          children: [
            Icon(Icons.timer_off_rounded, color: AppTheme.warningColor),
            SizedBox(width: 8),
            Text('Hết thời gian'),
          ],
        ),
        content: const Text(
          'Thời gian thanh toán đã hết. Bạn có muốn thử lại không?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _remainingSeconds = 300;
              });
              _startPolling(_paymentId!);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
            ),
            child: const Text('Thử lại', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _countdownTimer?.cancel();
    _pulseController.dispose();
    _successController.dispose();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_paymentSuccess,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _paymentSuccess) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () {
              if (_paymentSuccess) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              } else {
                _showCancelConfirm();
              }
            },
          ),
          title: const Text('Thanh toán SePay'),
          centerTitle: true,
        ),
        body: BlocListener<PaymentBloc, PaymentState>(
          listener: (context, state) {
            if (state is PaymentCreated) {
              _startPolling(state.payment.id);
            }
            if (state is PaymentSuccess) {
              setState(() {
                _paymentSuccess = true;
              });
              _pollingTimer?.cancel();
              _countdownTimer?.cancel();
              _pulseController.stop();
              _successController.forward();
            }
            if (state is PaymentError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            }
          },
          child: _paymentSuccess ? _buildSuccessView() : _buildPaymentView(),
        ),
      ),
    );
  }

  Widget _buildPaymentView() {
    final bankInfo = _sepayService.getBankInfo();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Timer countdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: _remainingSeconds <= 60
                  ? AppTheme.errorColor.withOpacity(0.1)
                  : AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusXL),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.timer_rounded,
                  color: _remainingSeconds <= 60
                      ? AppTheme.errorColor
                      : AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thời gian còn lại: ${_formatTime(_remainingSeconds)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _remainingSeconds <= 60
                        ? AppTheme.errorColor
                        : AppTheme.primaryColor,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Amount card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
            ),
            child: Column(
              children: [
                const Text(
                  'Số tiền thanh toán',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.amount.toStringAsFixed(0)} VND',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Khám bác sĩ ${widget.doctorName}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // QR Code
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
                boxShadow: AppTheme.elevatedShadow,
              ),
              child: Column(
                children: [
                  const Text(
                    'Quét mã QR để thanh toán',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppTheme.borderRadiusMedium),
                    child: Image.network(
                      _qrUrl,
                      width: 260,
                      height: 260,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const SizedBox(
                          width: 260,
                          height: 260,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        print("QR Load Error: $error");
                        return Container(
                          width: 260,
                          height: 260,
                          color: Colors.grey[200],
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error_outline, size: 48, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Không tải được QR',
                                  style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.1),
                      borderRadius:
                          BorderRadius.circular(AppTheme.borderRadiusSmall),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.successColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Đang chờ thanh toán...',
                          style: TextStyle(
                            color: AppTheme.successColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Transfer info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hoặc chuyển khoản thủ công',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Divider(height: 20),
                _buildInfoRow('Ngân hàng', bankInfo['bankName'] ?? ''),
                const SizedBox(height: 10),
                _buildInfoRow('Số tài khoản', bankInfo['accountNumber'] ?? '',
                    copiable: true),
                const SizedBox(height: 10),
                _buildInfoRow(
                    'Số tiền', '${widget.amount.toStringAsFixed(0)} VND'),
                const SizedBox(height: 10),
                _buildInfoRow('Nội dung CK', _transferContent, copiable: true),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Warning note
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(
                color: AppTheme.warningColor.withOpacity(0.3),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    color: AppTheme.warningColor, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Vui lòng nhập đúng nội dung chuyển khoản để hệ thống tự động xác nhận thanh toán.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool copiable = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
            if (copiable) ...[
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: value));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Đã sao chép: $value'),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Icon(Icons.copy_rounded,
                    size: 16, color: AppTheme.primaryColor),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ScaleTransition(
          scale: _successScaleAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.successColor,
                  size: 80,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Thanh toán thành công!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Đã thanh toán ${widget.amount.toStringAsFixed(0)} VND\ncho lịch khám bác sĩ ${widget.doctorName}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.successColor,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.borderRadiusMedium),
                    ),
                  ),
                  child: const Text(
                    'Về trang chủ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCancelConfirm() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        ),
        title: const Text('Hủy thanh toán?'),
        content: const Text(
          'Nếu bạn đã chuyển khoản, hệ thống vẫn sẽ tự động xác nhận. '
          'Bạn có chắc muốn rời khỏi màn hình này?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Ở lại'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<PaymentBloc>().add(StopPaymentPolling());
              Navigator.pop(context);
            },
            child: const Text('Rời đi', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}
