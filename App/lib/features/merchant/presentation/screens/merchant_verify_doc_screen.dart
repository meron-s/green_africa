import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/widgets/picked_image_preview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import '../providers/merchant_providers.dart';

class MerchantVerifyDocScreen extends ConsumerStatefulWidget {
  const MerchantVerifyDocScreen({super.key});

  @override
  ConsumerState<MerchantVerifyDocScreen> createState() => _MerchantVerifyDocScreenState();
}

class _MerchantVerifyDocScreenState extends ConsumerState<MerchantVerifyDocScreen> {
  final _tinController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _licenseImages = [];
  final List<XFile> _idImages = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _tinController.dispose();
    super.dispose();
  }

  Future<void> _pickLicenseImages() async {
    final picked = await _picker.pickMultiImage(imageQuality: 85);
    if (picked.isNotEmpty) {
      setState(() => _licenseImages.addAll(picked));
    }
  }

  Future<void> _pickIdImages() async {
    final picked = await _picker.pickMultiImage(imageQuality: 85);
    if (picked.isNotEmpty) {
      setState(() => _idImages.addAll(picked));
    }
  }

  Future<void> _submitVerification() async {
    final tin = _tinController.text.trim();
    if (tin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your TIN Number'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    if (_licenseImages.isEmpty || _idImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload both Business License and National ID photos'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final merchantApi = ref.read(merchantApiServiceProvider);
      final userId = await TokenService.getUserId();

      // Upload both sets of documents
      final licenseUploads = await merchantApi.uploadImages(_licenseImages);
      final idUploads = await merchantApi.uploadImages(_idImages);

      await merchantApi.submitVerificationDocument(
        tinNumber: tin,
        images: licenseUploads,
        idCardImages: idUploads,
        userId: userId ?? '',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Documents submitted for review! SuperAdmin will verify shortly.'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Submission error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF181712)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Document Verification',
          style: GoogleFonts.fraunces(
            color: const Color(0xFF181712),
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Colors.white),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _isLoading ? null : _submitVerification,
          child: _isLoading
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text(
                  'Submit Documents for Verification',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Instructions Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_rounded, color: AppColors.primaryGreen, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Get Verified Merchant Status',
                          style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.primaryGreen, fontSize: 14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Upload valid agricultural trade license and government ID to receive the trusted merchant badge on your products.',
                          style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // TIN Number Field
            Text(
              'Tax Identification Number (TIN)',
              style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF181712)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tinController,
              decoration: InputDecoration(
                hintText: 'Enter 10-digit TIN number',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 24),

            // Business License Upload
            Text(
              'Trade / Business License',
              style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF181712)),
            ),
            const SizedBox(height: 8),
            _buildUploader(
              title: 'Upload License Photos',
              files: _licenseImages,
              onPick: _pickLicenseImages,
              onRemove: (idx) => setState(() => _licenseImages.removeAt(idx)),
            ),
            const SizedBox(height: 24),

            // ID Card Upload
            Text(
              'National ID / Kebele Card',
              style: GoogleFonts.fraunces(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF181712)),
            ),
            const SizedBox(height: 8),
            _buildUploader(
              title: 'Upload National ID Photos',
              files: _idImages,
              onPick: _pickIdImages,
              onRemove: (idx) => setState(() => _idImages.removeAt(idx)),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildUploader({
    required String title,
    required List<XFile> files,
    required VoidCallback onPick,
    required Function(int) onRemove,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onPick,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.file_upload_outlined, color: AppColors.primaryGreen, size: 26),
                      const SizedBox(height: 4),
                      Text('Browse', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: files.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final f = entry.value;
                      return Container(
                        width: 90,
                        height: 90,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: SizedBox.expand(
                                child: PickedImagePreview(file: f),
                              ),
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: GestureDetector(
                                onTap: () => onRemove(idx),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
