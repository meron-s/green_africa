import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import '../providers/payment_provider.dart';

class PaymentVerificationScreen extends ConsumerStatefulWidget {
  final String txRef;

  const PaymentVerificationScreen({
    super.key,
    required this.txRef,
  });

  @override
  ConsumerState<PaymentVerificationScreen> createState() =>
      _PaymentVerificationScreenState();
}

class _PaymentVerificationScreenState
    extends ConsumerState<PaymentVerificationScreen> with WidgetsBindingObserver {
  
  Timer? _pollingTimer;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Give user 5 seconds to initiate payment, then verify occasionally
    Future.delayed(const Duration(seconds: 5), () {
      if (!_isDisposed) _startPolling();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _verifyPayment();
    }
  }

  void _startPolling() {
    _verifyPayment();
    _pollingTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      final status = ref.read(paymentStateProvider).status;
      if (status == PaymentStatus.success) {
        timer.cancel();
      } else {
        _verifyPayment();
      }
    });
  }

  void _verifyPayment() {
    if (_isDisposed) return;
    final status = ref.read(paymentStateProvider).status;
    if (status == PaymentStatus.success) return;
    
    // Don't verify if currently loading
    if (status == PaymentStatus.loading) return;

    ref.read(paymentStateProvider.notifier).verifyPayment(widget.txRef);
  }

  void _forceVerify() {
    ref.read(paymentStateProvider.notifier).verifyPayment(widget.txRef);
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = ref.watch(paymentStateProvider);
    final farmGreen = const Color(0xFF1B5E20);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.close_rounded, color: Colors.grey.shade700),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (paymentState.status == PaymentStatus.loading)
                _buildLoadingState(farmGreen)
              else if (paymentState.status == PaymentStatus.success)
                _buildSuccessState(farmGreen, context)
              else if (paymentState.status == PaymentStatus.failed)
                _buildFailedState(farmGreen, context)
              else
                _buildIdleState(farmGreen),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(Color farmGreen) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: farmGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              color: farmGreen,
              strokeWidth: 3,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          AppLocalizations.of(context)?.waitingForPayment ?? 'Waiting for Payment',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          AppLocalizations.of(context)?.waitingForPaymentDesc ??
              'Please complete the payment in your browser. We are waiting for confirmation...',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: Colors.grey.shade600,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessState(Color farmGreen, BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_circle_rounded,
            color: Colors.green.shade700,
            size: 80,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          AppLocalizations.of(context)?.paymentSuccessful ?? 'Payment Successful!',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          AppLocalizations.of(context)?.paymentSuccessDesc ??
              'Your payment has been verified successfully. Your order has been placed.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: Colors.grey.shade600,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context)?.refLabel(widget.txRef) ?? 'Ref: ${widget.txRef}',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            color: Colors.grey.shade400,
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: farmGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              (AppLocalizations.of(context)?.backToHome ?? 'BACK TO HOME').toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFailedState(Color farmGreen, BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.error_rounded,
            color: Colors.red.shade700,
            size: 80,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          AppLocalizations.of(context)?.paymentFailed ?? 'Payment Failed',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          AppLocalizations.of(context)?.paymentFailedDesc ??
              'We could not verify your payment. Have you completed it in the browser?',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: Colors.grey.shade600,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _forceVerify,
            style: ElevatedButton.styleFrom(
              backgroundColor: farmGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              (AppLocalizations.of(context)?.checkAgain ?? 'CHECK AGAIN').toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            (AppLocalizations.of(context)?.goBack ?? 'GO BACK').toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIdleState(Color farmGreen) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: farmGreen.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.payment_rounded,
            color: farmGreen,
            size: 80,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          AppLocalizations.of(context)?.completePayment ?? 'Complete Payment',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          AppLocalizations.of(context)?.completePaymentDesc ??
              'Please complete your payment in the browser window we just opened. Return here once you are done.',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color: Colors.grey.shade600,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _forceVerify,
            style: ElevatedButton.styleFrom(
              backgroundColor: farmGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              (AppLocalizations.of(context)?.iHavePaid ?? 'I HAVE PAID').toUpperCase(),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
