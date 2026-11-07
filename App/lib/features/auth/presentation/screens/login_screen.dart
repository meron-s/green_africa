import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/auth/presentation/widgets/auth_background.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/features/merchant/presentation/screens/merchant_shell_screen.dart';
import 'signup_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final bool initialIsMerchant;
  const LoginScreen({super.key, this.initialIsMerchant = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _errorMessage = null);
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      const msg = 'Please fill in all fields';
      setState(() => _errorMessage = msg);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(msg),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    // Enforce strict role matching per tab (Customer can only log in user role, Merchant only merchant role)
    final expectedRole = _isMerchant ? 'merchant' : 'user';
    await ref.read(authProvider.notifier).login(
          email: email,
          password: password,
          role: expectedRole,
        );
    final authState = ref.read(authProvider);

    authState.when(
      data: (user) {
        if (user != null && mounted) {
          final isMerchantAccount = user.role.trim().toLowerCase() == 'merchant';

          if (_isMerchant && !isMerchantAccount) {
            ref.read(authProvider.notifier).logout();
            const msg = 'This account is registered as a Customer. Please switch to Customer Sign In.';
            setState(() => _errorMessage = msg);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(msg),
                backgroundColor: Color(0xFFDC2626),
              ),
            );
            return;
          }

          if (!_isMerchant && isMerchantAccount) {
            ref.read(authProvider.notifier).logout();
            const msg = 'This account is registered as a Merchant. Please switch to Merchant Sign In.';
            setState(() => _errorMessage = msg);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(msg),
                backgroundColor: Color(0xFFDC2626),
              ),
            );
            return;
          }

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
      },
      error: (e, _) {
        final errText = e.toString().replaceAll('Exception: ', '');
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
      final expectedRole = _isMerchant ? 'merchant' : 'user';
      final user = await ref.read(authProvider.notifier).signInWithGoogle(role: expectedRole);
      if (user != null && mounted) {
        final isMerchantAccount = user.role.trim().toLowerCase() == 'merchant';

        if (_isMerchant && !isMerchantAccount) {
          await ref.read(authProvider.notifier).logout();
          if (!mounted) return;
          const msg = 'This Google account is registered as a Customer. Please switch to Customer Sign In.';
          setState(() => _errorMessage = msg);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(msg),
              backgroundColor: Color(0xFFDC2626),
            ),
          );
          return;
        }

        if (!_isMerchant && isMerchantAccount) {
          await ref.read(authProvider.notifier).logout();
          if (!mounted) return;
          const msg = 'This Google account is registered as a Merchant. Please switch to Merchant Sign In.';
          setState(() => _errorMessage = msg);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(msg),
              backgroundColor: Color(0xFFDC2626),
            ),
          );
          return;
        }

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
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;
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

                      // 2. PERSONA SELECTOR TABS (Customer vs Merchant)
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

                      // 3. WELCOME BACK TITLE & SUBTITLE
                      Text(
                        _isMerchant ? 'Merchant Portal' : 'Welcome back',
                        style: GoogleFonts.fraunces(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: textDark,
                          letterSpacing: -0.4,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _isMerchant
                            ? 'Log in to manage your harvest catalog, orders & finances.'
                            : 'Log in to shop fresh agricultural produce & track orders.',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: textDark.withValues(alpha: 0.65),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 22),

                      // 3. OPTIONAL IN-CARD ERROR BANNER (matching admin-react)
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

                      // 4. EMAIL FIELD
                      _buildFieldLabel(l10n?.email ?? 'Email Address'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _emailController,
                        hint: 'name@yourfarm.com',
                        icon: Icons.alternate_email_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 18),

                      // 5. PASSWORD FIELD
                      _buildFieldLabel(l10n?.password ?? 'Password'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _passwordController,
                        hint: 'Enter your password',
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
                      const SizedBox(height: 8),

                      // 6. FORGOT PASSWORD LINK
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ForgotPasswordScreen(isMerchant: _isMerchant),
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            l10n?.forgotPassword ?? 'Forgot Password?',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: brandGreen,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // 7. SUBMIT BUTTON (matching admin-react #E27331 terracotta)
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            disabledBackgroundColor: AppColors.primaryGreenDark,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            shadowColor: AppColors.primaryGreen.withValues(alpha: 0.35),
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
                                      'Logging In...',
                                      style: GoogleFonts.inter(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  l10n?.signIn ?? 'Log in',
                                  style: GoogleFonts.inter(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 8. DIVIDER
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

                      // 9. GOOGLE SIGN-IN BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: (isLoading || _isGoogleLoading) ? null : _handleGoogleSignIn,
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
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF16A34A)),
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

                      // 10. CREATE AN ACCOUNT LINK
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _isMerchant ? 'Want to sell on Green Africa Farm? ' : 'New to Green Africa Farm? ',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: textDark.withValues(alpha: 0.70),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SignupScreen(initialIsMerchant: _isMerchant),
                                ),
                              ),
                              child: Text(
                                _isMerchant ? 'Register Merchant Store' : 'Create an account',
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

                      // 11. BACK TO HOME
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
              fontSize: 14,
              color: textDark,
            ),
          ),
          const TextSpan(
            text: ' *',
            style: TextStyle(
              color: Color(0xFFDC2626),
              fontWeight: FontWeight.bold,
              fontSize: 14,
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
