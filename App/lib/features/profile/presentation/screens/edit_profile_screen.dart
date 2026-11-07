import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';

import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _firstNameCtrl;
  late TextEditingController _lastNameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _mobileCtrl;
  bool _isSaving = false;
  final Color primaryGreen = const Color(0xFF2D7D46);

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).value;
    _firstNameCtrl = TextEditingController(text: user?.firstname ?? '');
    _lastNameCtrl = TextEditingController(text: user?.lastname ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _mobileCtrl = TextEditingController(text: user?.mobile ?? '');
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    final data = await TokenService.getSavedUserData();
    if (data != null && mounted) {
      if (_firstNameCtrl.text.isEmpty) _firstNameCtrl.text = data['firstname'] ?? '';
      if (_lastNameCtrl.text.isEmpty) _lastNameCtrl.text = data['lastname'] ?? '';
      if (_emailCtrl.text.isEmpty) _emailCtrl.text = data['email'] ?? '';
      if (_mobileCtrl.text.isEmpty) _mobileCtrl.text = data['mobile'] ?? '';
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final fName = _firstNameCtrl.text.trim();
    final lName = _lastNameCtrl.text.trim();
    final mob = _mobileCtrl.text.trim();

    if (fName.isEmpty) {
      _snack(l10n.firstName + ' is required', isError: true);
      return;
    }

    setState(() => _isSaving = true);
    try {
      final userId = await TokenService.getUserId();
      final dio = ref.read(dioProvider);

      await dio.put(
        '${ApiEndpoints.base}api/user/$userId',
        data: {
          'profileInfo': {
            'firstname': fName,
            'lastname': lName,
            'mobile': mob,
          },
        },
      );

      final currentEmail = _emailCtrl.text.trim();
      await TokenService.updateProfileData(
        firstname: fName,
        lastname: lName,
        email: currentEmail,
        mobile: mob,
      );

      await ref.read(authProvider.notifier).refreshUser();

      if (mounted) {
        _snack(l10n.profileUpdated);
        Navigator.pop(context, true);
      }
    } catch (e) {
      String errorMessage = 'Failed to update profile. Please try again.';
      if (e is Exception) {
        final errStr = e.toString();
        if (errStr.contains('message:')) {
          errorMessage = errStr.split('message:').last.replaceAll('}', '').trim();
        } else {
          errorMessage = errStr.replaceAll('Exception: ', '').trim();
        }
      }
      if (mounted) _snack(errorMessage, isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.plusJakartaSans()),
        backgroundColor: isError ? Colors.red.shade700 : primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(l10n.editProfile, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: primaryGreen),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildField(l10n.firstName, _firstNameCtrl, Icons.person_outline, hint: 'Abebe')),
                const SizedBox(width: 15),
                Expanded(child: _buildField(l10n.lastName, _lastNameCtrl, Icons.person_outline, hint: 'Kebede')),
              ],
            ),
            const SizedBox(height: 20),
            _buildField(
              l10n.email,
              _emailCtrl,
              Icons.email_outlined,
              enabled: false,
              suffixIcon: Icons.lock_outline_rounded,
              hint: 'email@example.com',
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  l10n.emailCannotBeChanged,
                  style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey.shade500),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildField(
              l10n.mobile,
              _mobileCtrl,
              Icons.phone_outlined,
              type: TextInputType.phone,
              hint: '+251 91 234 5678',
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    : Text(l10n.saveChanges, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController ctrl,
    IconData icon, {
    TextInputType type = TextInputType.text,
    String? hint,
    bool enabled = true,
    IconData? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: enabled ? Colors.grey : Colors.grey.shade400)),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          enabled: enabled,
          keyboardType: type,
          style: GoogleFonts.plusJakartaSans(
            color: enabled ? Colors.black87 : Colors.grey.shade600,
            fontWeight: enabled ? FontWeight.normal : FontWeight.w500,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: enabled ? primaryGreen : Colors.grey.shade400),
            suffixIcon: suffixIcon != null ? Icon(suffixIcon, size: 18, color: Colors.grey.shade400) : null,
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            filled: true,
            fillColor: enabled ? primaryGreen.withOpacity(0.03) : Colors.grey.shade100,
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryGreen.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryGreen, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
