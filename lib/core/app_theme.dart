import 'package:flutter/material.dart';

abstract final class ClinicColors {
  static const primaryTeal = Color(0xFF0D9488);
  static const darkTeal = Color(0xFF0F766E);
  static const softTealBg = Color(0xFFE8F5F3);
  static const scaffoldBg = Color(0xFFF8FAFC);
  static const darkText = Color(0xFF0F172A);
  static const mutedText = Color(0xFF475569);
  static const borderLight = Color(0xFFE2E8F0);
  static const borderInput = Color(0xFFCBD5E1);
  static const dangerRed = Color(0xFFDC2626);
  static const dangerSoftBg = Color(0xFFFEF2F2);
  static const dangerBorder = Color(0xFFFECACA);
}

abstract final class ClinicTheme {
  static InputDecoration inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(
        color: ClinicColors.mutedText,
        fontSize: 13.5,
      ),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
      prefixIcon: Icon(icon, color: ClinicColors.primaryTeal, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: ClinicColors.borderInput),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: ClinicColors.borderInput),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: ClinicColors.primaryTeal,
          width: 1.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: ClinicColors.dangerRed),
      ),
    );
  }
}
