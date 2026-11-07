
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:flutter/foundation.dart';

class TelegramJoinPopup extends StatelessWidget {
  final String telegramUsername; // e.g., 'your_channel_name'

  const TelegramJoinPopup({
    super.key,
    required this.telegramUsername,
  });

  // Function to launch the Telegram link
  Future<void> _launchTelegram() async {
    final Uri url = Uri.parse('https://t.me/$telegramUsername');
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) {
        return;
      }
      // Fallback: try default mode
      await launchUrl(url);
    } catch (e) {
      print('Error launching Telegram: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dialog = Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.transparent,
      child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Telegram Icon with Brand Color
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: const Color(0xFF26A8E5).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.telegram,
                  color: Color(0xFF26A8E5),
                  size: 45,
                ),
              ),
              const SizedBox(height: 20),
              // Title
              const Text(
                "Join Our Community",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(height: 10),
              // Description
              Text(
                "Stay updated with the latest traditional designs and exclusive offers.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              // Buttons Row
              Row(
                children: [
                  // "Maybe Later" Button
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Maybe Later",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // "Join Now" Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _launchTelegram,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF1744), // Vibrant Red accent
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Join Now",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

    if (kIsWeb) {
      return dialog;
    }

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: dialog,
    );
  }
}