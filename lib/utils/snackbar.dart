import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Severity levels for the app's snackbars.
///
/// - [info]    : neutral / informational (blue)
/// - [success] : operation succeeded (green)
/// - [warning] : something needs attention but isn't an error (amber)
/// - [danger]  : operation failed / error (red)
enum SnackType { info, success, warning, danger }

/// A reusable, severity-aware snackbar.
///
/// Usage:
/// ```dart
/// showAppSnack(context, 'Saved', type: SnackType.success);
/// showAppSnack(context, 'Invalid OTP', type: SnackType.danger);
/// ```
void showAppSnack(
  BuildContext context,
  String message, {
  SnackType type = SnackType.info,
  Duration duration = const Duration(seconds: 3),
  SnackBarAction? action,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  // Replace whatever is currently showing so rapid taps don't queue up.
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_iconFor(type), color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: _colorFor(type),
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        action: action,
        // Dismiss on swipe — good for long messages.
        dismissDirection: DismissDirection.horizontal,
      ),
    );
}

Color _colorFor(SnackType type) {
  switch (type) {
    case SnackType.info:
      return const Color(0xFF2196F3); // blue
    case SnackType.success:
      return const Color(0xFF2BB673); // matches your _green
    case SnackType.warning:
      return const Color(0xFFF5A623); // amber
    case SnackType.danger:
      return const Color(0xFFE53935); // red
  }
}

IconData _iconFor(SnackType type) {
  switch (type) {
    case SnackType.info:
      return Icons.info_outline;
    case SnackType.success:
      return Icons.check_circle_outline;
    case SnackType.warning:
      return Icons.warning_amber_rounded;
    case SnackType.danger:
      return Icons.error_outline;
  }
}
