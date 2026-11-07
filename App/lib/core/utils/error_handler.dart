import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is Exception) {
      final message = error.toString();
      
      // Network errors
      if (message.contains('SocketException')) {
        return 'No internet connection. Please check your network and try again.';
      } else if (message.contains('TimeoutException')) {
        return 'Request timed out. The server took too long to respond. Please try again.';
      } else if (message.contains('Connection refused')) {
        return 'Could not connect to server. Please check your internet and try again.';
      } else if (message.contains('Connection reset')) {
        return 'Connection was interrupted. Please try again.';
      }
      
      // Data errors
      else if (message.contains('FormatException')) {
        return 'Invalid data format received from server. Please try again.';
      } else if (message.contains('NoSuchMethodError')) {
        return 'Data parsing error. Please try again.';
      }
      
      // HTTP status errors
      else if (message.contains('401') || message.contains('Unauthorized')) {
        return 'Your session has expired. Please login again.';
      } else if (message.contains('403') || message.contains('Forbidden')) {
        return 'You do not have permission to access this resource.';
      } else if (message.contains('404') || message.contains('Not Found')) {
        return 'The requested resource was not found.';
      } else if (message.contains('409') || message.contains('Conflict')) {
        return 'This resource already exists or there is a conflict.';
      } else if (message.contains('422') || message.contains('Unprocessable')) {
        return 'Invalid data provided. Please check your input and try again.';
      } else if (message.contains('429') || message.contains('Too Many')) {
        return 'Too many requests. Please wait a moment and try again.';
      } else if (message.contains('500') || message.contains('Internal Server')) {
        return 'Server error. Our team has been notified. Please try again later.';
      } else if (message.contains('502') || message.contains('Bad Gateway')) {
        return 'Server is temporarily unavailable. Please try again later.';
      } else if (message.contains('503') || message.contains('Service Unavailable')) {
        return 'Service is temporarily unavailable. Please try again later.';
      } else if (message.contains('504') || message.contains('Gateway Timeout')) {
        return 'Server is not responding. Please try again later.';
      }
      
      // Generic HTTP errors
      else if (message.contains('HTTP')) {
        return 'Server error occurred. Please try again.';
      }
    }
    
    return error.toString().replaceAll('Exception: ', '');
  }

  static IconData getErrorIcon(dynamic error) {
    if (error is Exception) {
      final message = error.toString();
      
      if (message.contains('SocketException') || message.contains('Connection')) {
        return Icons.wifi_off_rounded;
      } else if (message.contains('Timeout')) {
        return Icons.schedule_rounded;
      } else if (message.contains('401') || message.contains('Unauthorized')) {
        return Icons.lock_outline_rounded;
      } else if (message.contains('403') || message.contains('Forbidden')) {
        return Icons.block_rounded;
      } else if (message.contains('404') || message.contains('Not Found')) {
        return Icons.search_off_rounded;
      } else if (message.contains('500') || message.contains('502') || message.contains('503')) {
        return Icons.cloud_off_rounded;
      }
    }
    
    return Icons.error_outline_rounded;
  }

  static void showErrorDialog(BuildContext context, dynamic error) {
    final message = getErrorMessage(error);
    final icon = getErrorIcon(error);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.red.shade700,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Error',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: Colors.red.shade900,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: Colors.red.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static void showErrorSnackBar(BuildContext context, dynamic error) {
    final message = getErrorMessage(error);
    final icon = getErrorIcon(error);
    
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
