import 'package:flutter/material.dart';

class AppColors {
  final bool isDark;

  AppColors._(this.isDark);

  factory AppColors.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppColors._(isDark);
  }

  // ── Backgrounds ───────────────────────────────────────────
  Color get scaffold     => isDark ? const Color(0xFF121212) : const Color(0xFFF2F2F2);
  Color get card         => isDark ? const Color(0xFF1E1E1E) : Colors.white;
  Color get cardAlt      => isDark ? const Color(0xFF252525) : const Color(0xFFF5F5F5);
  Color get inputBg      => isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF5F5F5);

  // ── Text ──────────────────────────────────────────────────
  Color get textPrimary  => isDark ? Colors.white          : Colors.black87;
  Color get textSecondary=> isDark ? Colors.white60        : Colors.black54;
  Color get textHint     => isDark ? Colors.white38        : Colors.black38;

  // ── Borders & Dividers ────────────────────────────────────
  Color get border       => isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE0E0E0);
  Color get divider      => isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE0E0E0);

  // ── Nav bar ───────────────────────────────────────────────
  Color get navBg        => isDark ? const Color(0xFF1E1E1E) : Colors.white;
  Color get navSelected  => isDark ? Colors.white            : Colors.black;
  Color get navUnselected=> Colors.grey;

  // ── Brand ─────────────────────────────────────────────────
  static const Color purple = Color(0xFF393680);
  static const Color teal   = Color(0xFF00529C);
  static const Color orange = Color(0xFFB54C2E);
  static const Color red    = Color(0xFF9E3230);
  static const Color green  = Color(0xFF39AA3E);

  // ── Shadow ───────────────────────────────────────────────
  Color get shadow       => isDark
      ? Colors.black.withOpacity(0.3)
      : Colors.black.withOpacity(0.04);

  // ── Filter tab bar ────────────────────────────────────────
  Color get filterBg     => isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade300;
  Color get filterActive => isDark ? const Color(0xFF3A3A3A) : Colors.white;
}