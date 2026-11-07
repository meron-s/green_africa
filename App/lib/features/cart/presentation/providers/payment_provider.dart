import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/features/cart/data/services/payment_service.dart';
import 'package:ecommerce_app_1/features/cart/presentation/providers/cart_provider.dart';
import 'package:ecommerce_app_1/features/profile/presentation/screens/my_orders_screen.dart';

enum PaymentStatus { idle, loading, success, failed }

class PaymentState {
  final PaymentStatus status;
  final String? message;
  final String? txRef;

  PaymentState({
    this.status = PaymentStatus.idle,
    this.message,
    this.txRef,
  });

  PaymentState copyWith({
    PaymentStatus? status,
    String? message,
    String? txRef,
  }) {
    return PaymentState(
      status: status ?? this.status,
      message: message ?? this.message,
      txRef: txRef ?? this.txRef,
    );
  }
}

class PaymentNotifier extends Notifier<PaymentState> {
  late PaymentService _paymentService;

  @override
  PaymentState build() {
    _paymentService = ref.watch(paymentServiceProvider);
    return PaymentState();
  }

  Future<void> verifyPayment(String txRef) async {
    state = state.copyWith(status: PaymentStatus.loading, txRef: txRef);
    try {
      final isVerified = await _paymentService.verifyPayment(txRef);
      if (isVerified) {
        ref.read(cartProvider.notifier).clearCart();
        ref.invalidate(myOrdersProvider);
        
        state = state.copyWith(
          status: PaymentStatus.success,
          message: 'Payment verified successfully',
        );
      } else {
        state = state.copyWith(
          status: PaymentStatus.failed,
          message: 'Payment verification failed',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: PaymentStatus.failed,
        message: e.toString(),
      );
    }
  }

  void resetPaymentState() {
    state = PaymentState();
  }
}

final paymentStateProvider = NotifierProvider<PaymentNotifier, PaymentState>(() {
  return PaymentNotifier();
});
