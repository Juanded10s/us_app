import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ToastService {
  static void showSuccess(BuildContext context, String message) {
    _showCustomToast(
      context,
      message,
      Colors.green.shade400,
      Icons.check_circle_rounded,
    );
  }

  static void showError(BuildContext context, String message) {
    _showCustomToast(
      context,
      message,
      Colors.red.shade400,
      Icons.error_rounded,
    );
  }

  static void showInfo(BuildContext context, String message) {
    _showCustomToast(
      context,
      message,
      Colors.blue.shade400,
      Icons.info_rounded,
    );
  }

  static void showLove(BuildContext context, String message) {
    _showCustomToast(
      context,
      message,
      const Color(0xFFFF4081),
      Icons.favorite_rounded,
    );
  }

  static void _showCustomToast(
    BuildContext context,
    String message,
    Color color,
    IconData icon,
  ) {
    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 160, // Flota ARRIBA
          left: 20,
          right: 20,
        ),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  message,
                  style: GoogleFonts.nunito(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
