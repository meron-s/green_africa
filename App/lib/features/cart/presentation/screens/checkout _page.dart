import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/cart_provider.dart';
import '../../data/services/payment_service.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'payment_verification_screen.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final Color farmGreen = const Color(0xFF1B5E20);
  final Color bgLight = const Color(0xFFF8F9FA);

  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'Ethiopia');

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).value;
    if (user != null) {
      _firstNameCtrl.text = user.firstname;
      _lastNameCtrl.text = user.lastname;
      _emailCtrl.text = user.email;
      _phoneCtrl.text = user.mobile;
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _postalCtrl.dispose();
    _countryCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final cartItems = ref.read(cartProvider);
      if (cartItems.isEmpty) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n?.emptyCart ?? 'Your cart is empty'),
            backgroundColor: Colors.red.shade700,
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      final txRef = 'GAF-${DateTime.now().millisecondsSinceEpoch}';
      final total = cartItems.fold<double>(0, (s, i) => s + i.price * i.quantity);

      try {
        final user = ref.read(authProvider).value;
        final userId = user?.id;
        
        final paymentResponse = await ref.read(paymentServiceProvider).initializePayment(
              totalPrice: total,
              email: _emailCtrl.text.trim(),
              firstName: _firstNameCtrl.text.trim(),
              lastName: _lastNameCtrl.text.trim(),
              phoneNumber: _phoneCtrl.text.trim(),
              address: _addressCtrl.text.trim(),
              city: _cityCtrl.text.trim(),
              country: _countryCtrl.text.trim(),
              txRef: txRef,
              cart: cartItems
                  .map((i) => {'product': i.id, 'quantity': i.quantity, 'price': i.price, 'size': 'default'})
                  .toList(),
              userId: userId,
            );

        final paymentUrl = paymentResponse['payment_url'] as String;
        final uri = Uri.parse(paymentUrl);
        if (await canLaunchUrl(uri)) {
          // Clear cart before opening payment
          ref.read(cartProvider.notifier).clearCart();
          
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          
          if (mounted) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PaymentVerificationScreen(txRef: txRef),
              ),
            );
          }
        } else {
          throw Exception('Could not open payment page');
        }
      } catch (e) {
        final errorMessage = e.toString();
        
        // Check if it's an authorization error
        final l10n = AppLocalizations.of(context);
        if (errorMessage.contains('401') || errorMessage.contains('not authorized') || errorMessage.contains('token')) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n?.sessionExpired ?? 'Your session has expired. Please login again.'),
                backgroundColor: Colors.red.shade700,
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: l10n?.login ?? 'Login',
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                  },
                ),
              ),
            );
          }
        } else {
          if (mounted) {
            final cleanedError = errorMessage.replaceAll('Exception: ', '');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n?.errorWithMessage(cleanedError) ?? 'Error: $cleanedError'),
                backgroundColor: Colors.red.shade700,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }



  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cartItems = ref.watch(cartProvider);
    final double subtotal = cartItems.fold(0, (s, i) => s + i.price * i.quantity);
    const double deliveryFee = 0.0;
    final double total = subtotal + deliveryFee;

    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(l10n?.checkout ?? 'Checkout', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.black, fontSize: 18)),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(l10n?.orderSummary ?? 'Order Summary', Icons.receipt_long_rounded),
              _buildOrderSummaryCard(subtotal, deliveryFee, total),
              const SizedBox(height: 32),
              _buildSectionHeader(l10n?.shippingInfo ?? 'Shipping Information', Icons.local_shipping_rounded),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildField('${l10n?.firstName ?? 'First Name'} *', 'Abebe', _firstNameCtrl)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField('${l10n?.lastName ?? 'Last Name'} *', 'Kebede', _lastNameCtrl)),
                ],
              ),
              _buildField('${l10n?.email ?? 'Email'} *', 'abebe@example.com', _emailCtrl, type: TextInputType.emailAddress),
              _buildField('${l10n?.phone ?? 'Phone Number'} *', '+251 91 234 5678', _phoneCtrl, type: TextInputType.phone),
              _buildField('${l10n?.address ?? 'Address'} *', 'Bole, House No. 123', _addressCtrl),
              Row(
                children: [
                  Expanded(child: _buildField('${l10n?.city ?? 'City'} *', 'Addis Ababa', _cityCtrl)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(l10n?.postalCode ?? 'Postal Code', '1000', _postalCtrl, required: false)),
                ],
              ),
              _buildField('${l10n?.country ?? 'Country'} *', 'Ethiopia', _countryCtrl),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomAction(total),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: farmGreen),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A1A))),
      ],
    );
  }

  Widget _buildOrderSummaryCard(double subtotal, double delivery, double total) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: farmGreen.withOpacity(0.06), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          _summaryRow(AppLocalizations.of(context)?.subtotal ?? 'Subtotal', '${subtotal.toStringAsFixed(0)} ETB'),
          const SizedBox(height: 12),
          _summaryRow(
            AppLocalizations.of(context)?.deliveryFee ?? 'Delivery Fee',
            delivery == 0 ? (AppLocalizations.of(context)?.free ?? 'FREE') : '${delivery.toStringAsFixed(0)} ETB',
            isGreen: true,
          ),
          Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Divider(color: Colors.grey.shade100, thickness: 1.5)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)?.totalAmount ?? 'Total Amount', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 15)),
              Text('${total.toStringAsFixed(0)} ETB', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 22, color: farmGreen)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isGreen = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
        Text(value, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: isGreen ? farmGreen : Colors.black)),
      ],
    );
  }

  Widget _buildField(String label, String hint, TextEditingController controller, {TextInputType type = TextInputType.text, bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.grey.shade700)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: type,
            validator: required ? (v) => (v == null || v.isEmpty) ? (AppLocalizations.of(context)?.requiredField ?? 'Required field') : null : null,
            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 14),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: farmGreen, width: 1.5)),
              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent)),
              focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(double total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 62,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: farmGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: farmGreen.withOpacity(0.4),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.verified_user_outlined, size: 20),
                          const SizedBox(width: 12),
                          Text(AppLocalizations.of(context)?.payViaChapa(total.toStringAsFixed(0)) ?? 'PAY ${total.toStringAsFixed(0)} ETB via Chapa', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.5)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context)?.securePayment ?? 'Secure payment powered by Chapa', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
