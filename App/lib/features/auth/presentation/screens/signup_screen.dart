import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/auth/presentation/widgets/auth_background.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';
import 'package:ecommerce_app_1/features/merchant/presentation/screens/merchant_shell_screen.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'verify_email_screen.dart';

class SignupScreen extends ConsumerStatefulWidget {
  final bool initialIsMerchant;
  const SignupScreen({super.key, this.initialIsMerchant = false});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _storeNameController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isGoogleLoading = false;
  late bool _isMerchant;
  String? _errorMessage;

  // Signature colors matching admin dashboard
  static const Color brandGreenDark = Color(0xFF0B4A2D);
  static const Color brandGreen = Color(0xFF1B7A4A);
  static const Color textDark = Color(0xFF111827);
  static const Color inputBg = Color(0xFFFAFCFA);

  @override
  void initState() {
    super.initState();
    _isMerchant = widget.initialIsMerchant;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _storeNameController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    setState(() => _errorMessage = null);
    final firstname = _firstNameController.text.trim();
    final lastname = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final mobile = _mobileController.text.trim();
    final password = _passwordController.text.trim();
    final storeName = _storeNameController.text.trim();

    if (firstname.isEmpty ||
        lastname.isEmpty ||
        email.isEmpty ||
        mobile.isEmpty ||
        password.isEmpty ||
        (_isMerchant && storeName.isEmpty)) {
      const msg = 'Please fill in all required fields';
      setState(() => _errorMessage = msg);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(msg),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    final role = _isMerchant ? 'merchant' : 'user';
    await ref.read(authProvider.notifier).register(
          firstname: firstname,
          lastname: lastname,
          email: email,
          password: password,
          mobile: mobile,
          role: role,
          storeName: _isMerchant ? storeName : null,
        );

    final authState = ref.read(authProvider);
    authState.when(
      data: (_) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => VerifyEmailScreen(email: email)),
          );
        }
      },
      error: (e, _) {
        final errText = e.toString();
        setState(() => _errorMessage = errText);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errText),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      },
      loading: () {},
    );
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
    });

    try {
      final role = _isMerchant ? 'merchant' : 'user';
      final user = await ref.read(authProvider.notifier).signInWithGoogle(role: role);
      if (user != null && mounted) {
        final isMerchantAccount = user.role.trim().toLowerCase() == 'merchant';
        if (isMerchantAccount) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MerchantShellScreen()),
            (_) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
            (_) => false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        final errText = e.toString().replaceAll('Exception: ', '');
        setState(() => _errorMessage = errText);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errText),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGoogleLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authProvider).isLoading;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: textDark.withValues(alpha: 0.12),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: textDark.withValues(alpha: 0.10),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                        spreadRadius: -8,
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 28.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. BRAND HEADER WITH OFFICIAL LOGO (matching admin-react)
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryGreen.withValues(alpha: 0.30),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            padding: const EdgeInsets.all(5),
                            child: Image.asset(
                              'assets/images/icon.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Image.asset(
                                'assets/images/agri_shop_logo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Green Africa Farm',
                                style: GoogleFonts.fraunces(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: textDark,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              Text(
                                'FARM TO MARKET',
                                style: GoogleFonts.inter(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: brandGreen,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 2. PERSONA SELECTOR TABS
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _isMerchant = false),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: !_isMerchant ? Colors.white : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: !_isMerchant
                                        ? [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.06),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.shopping_bag_outlined,
                                        size: 17,
                                        color: !_isMerchant ? brandGreenDark : const Color(0xFF64748B),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Customer',
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          fontWeight: !_isMerchant ? FontWeight.w700 : FontWeight.w500,
                                          color: !_isMerchant ? brandGreenDark : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _isMerchant = true),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _isMerchant ? AppColors.primaryGreen : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: _isMerchant
                                        ? [
                                            BoxShadow(
                                              color: AppColors.primaryGreen.withValues(alpha: 0.25),
                                              blurRadius: 6,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.storefront_rounded,
                                        size: 17,
                                        color: _isMerchant ? Colors.white : const Color(0xFF64748B),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Merchant Hub',
                                        style: GoogleFonts.inter(
                                          fontSize: 13.5,
                                          fontWeight: _isMerchant ? FontWeight.w700 : FontWeight.w500,
                                          color: _isMerchant ? Colors.white : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // 3. CREATE ACCOUNT TITLE & SUBTITLE
                      Text(
                        _isMerchant ? 'Register Merchant Store' : (l10n?.createAccount ?? 'Create an account'),
                        style: GoogleFonts.fraunces(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: textDark,
                          letterSpacing: -0.4,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isMerchant
                            ? 'Set up your farmer or supplier storefront on Green Africa Farm.'
                            : 'Join the Green Africa Farm community today. Free & fast!',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: textDark.withValues(alpha: 0.65),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // 3. ERROR BANNER (if any)
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: Color(0xFFDC2626), size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFDC2626),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // 4. FIRST NAME & LAST NAME (Side by side)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel(l10n?.firstName ?? 'First Name'),
                                const SizedBox(height: 8),
                                _buildTextField(
                                  controller: _firstNameController,
                                  hint: 'Abebe',
                                  icon: Icons.person_outline_rounded,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildFieldLabel(l10n?.lastName ?? 'Last Name'),
                                const SizedBox(height: 8),
                                _buildTextField(
                                  controller: _lastNameController,
                                  hint: 'Kebede',
                                  icon: Icons.person_outline_rounded,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // CONDITIONAL MERCHANT STORE NAME
                      if (_isMerchant) ...[
                        _buildFieldLabel('Store / Farm / Business Name'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _storeNameController,
                          hint: 'e.g. Green Valley Farm Supplies',
                          icon: Icons.storefront_rounded,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 5. EMAIL FIELD
                      _buildFieldLabel(l10n?.email ?? 'Email Address'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _emailController,
                        hint: 'john.doe@example.com',
                        icon: Icons.alternate_email_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),

                      // 6. MOBILE NUMBER FIELD
                      _buildFieldLabel(l10n?.mobile ?? 'Mobile Number'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _mobileController,
                        hint: '+251 91 234 5678',
                        icon: Icons.phone_android_rounded,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),

                      // 7. PASSWORD FIELD
                      _buildFieldLabel(l10n?.password ?? 'Password'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _passwordController,
                        hint: '••••••••',
                        icon: Icons.lock_outline_rounded,
                        isPassword: true,
                        suffix: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            color: textDark.withValues(alpha: 0.45),
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _isPasswordVisible = !_isPasswordVisible),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 8. SUBMIT BUTTON (matching admin-react #E27331 terracotta)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandGreenDark,
                            disabledBackgroundColor: brandGreenDark.withValues(alpha: 0.5),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            shadowColor: brandGreenDark.withValues(alpha: 0.35),
                          ),
                          child: isLoading
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.2,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Creating Account...',
                                      style: GoogleFonts.inter(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  l10n != null ? l10n.createAccount.toUpperCase() : 'CREATE ACCOUNT',
                                  style: GoogleFonts.inter(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 9. DIVIDER
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              color: textDark.withValues(alpha: 0.12),
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'or',
                              style: GoogleFonts.inter(
                                color: textDark.withValues(alpha: 0.40),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: textDark.withValues(alpha: 0.12),
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 10. GOOGLE SIGN-IN BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: _isGoogleLoading ? null : _handleGoogleSignIn,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: textDark.withValues(alpha: 0.14),
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isGoogleLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(brandGreenDark),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.account_circle_outlined,
                                      color: textDark.withValues(alpha: 0.65),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n?.continueWithGoogle ?? 'Continue with Google',
                                      style: GoogleFonts.inter(
                                        color: textDark,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 11. ALREADY HAVE AN ACCOUNT LINK
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n?.alreadyHaveAccount != null
                                  ? '${l10n!.alreadyHaveAccount} '
                                  : 'Already have an account? ',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: textDark.withValues(alpha: 0.70),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Text(
                                l10n?.login ?? 'Log in',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: brandGreenDark,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 12. BACK TO HOME
                      Center(
                        child: TextButton(
                          onPressed: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const HomePage()),
                              );
                            }
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          child: Text(
                            '← Back to Home',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: textDark.withValues(alpha: 0.60),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: label,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: textDark,
            ),
          ),
          const TextSpan(
            text: ' *',
            style: TextStyle(
              color: Color(0xFFDC2626),
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    Widget? suffix,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && !_isPasswordVisible,
      keyboardType: keyboardType,
      style: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: textDark,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(
          color: textDark.withValues(alpha: 0.35),
          fontSize: 14.5,
        ),
        prefixIcon: Icon(icon, color: brandGreen, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: textDark.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: brandGreen,
            width: 1.8,
          ),
        ),
      ),
    );
  }
}
