import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ═══════════════════════════════════════════════════════════
  // GREEN AFRICA FARM — Unified Color System
  // Matches Admin Dashboard & Landing Page
  // ═══════════════════════════════════════════════════════════

  // ── Primary Brand Greens ──
  static const Color primaryGreen = Color(
    0xFF176B3A,
  ); // Forest Green (primary brand color)
  static const Color primaryGreenDark = Color(0xFF0E4624); // Darkest forest green
  static const Color accentGreen = Color(
    0xFF176B3A,
  ); // Forest Green (accent)
  static const Color greenSoft = Color(
    0xFFEDF5EF,
  ); // Soft green tint (hover/chip bg)
  static const Color greenSubmenu = Color(
    0xFFF1F7F1,
  ); // Soft natural green (submenu/card bg)

  // ── Emerald Scale (kept for fine-grain usage) ──
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald100 = Color(0xFFD1FAE5);
  static const Color emerald200 = Color(0xFFA7F3D0);
  static const Color emerald500 = Color(0xFF10B981);
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald700 = Color(0xFF047857);
  static const Color emerald800 = Color(0xFF065F46);

  // ── Neutral Surfaces (green-tinted) ──
  static const Color greenWhite = Color(
    0xFFF1F7F1,
  ); // Soft Natural Green #F1F7F1 (main background)
  /// Header / logo tile background — sampled directly from [assets/images/icon.png] surround.
  static const Color logoHeaderBackground = Color(0xFFD5C6B6);
  /// Subtle divider border tailored for [logoHeaderBackground].
  static const Color logoHeaderBorder = Color(0xFFC4B3A2);
  /// Home / Categories scroll canvas (scaffold + category blocks).
  static const Color marketplaceCanvas = Color(0xFFF1F7F1); // Soft Natural Green #F1F7F1
  static const Color borderLight = Color(0xFFE2EBE3); // Subtle Green #E2EBE3 (card border)
  static const Color borderSoft = Color(0xFFE2EBE3); // Subtle Green #E2EBE3

  // ── Slate (legacy compat — still used for some neutrals) ──
  static const Color slate50 = Color(0xFFF1F7F1); // Remapped to Soft Natural Green
  static const Color slate100 = Color(0xFFE8F1E9); // Remapped to pale sage
  static const Color slate200 = Color(0xFFE2EBE3); // Remapped to borderLight (Subtle Green)
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF7A8F82); // Remapped to muted sage
  static const Color slate600 = Color(0xFF475569);
  static const Color slate800 = Color(
    0xFF1A2E23,
  ); // Remapped to dark green text
  static const Color slate900 = Color(0xFF111827); // Near black

  // ── Text Colors ──
  static const Color textPrimary = Color(0xFF111827); // Near black
  static const Color textDark = Color(0xFF1A2E23); // Dark green text
  static const Color textBody = Color(0xFF3D5A4C); // Body text
  static const Color textMuted = Color(0xFF7A8F82); // Muted sage
  static const Color textLight = Color(0xFFC8D6CC); // Light sage

  // ── Semantic Colors ──
  static const Color error = Color(0xFFDC2626); // Red (errors)
  static const Color heartRed = Color(0xFFB91C1C); // Red for favorites
  static const Color heartBg = Color(
    0xFFFEE2E2,
  ); // Light red bg for heart buttons
  static const Color warning = Color(0xFFD97706); // Amber warnings
  static const Color success = Color(0xFF16A34A); // Bright green success

  // ── Blue (info, links — kept for edge cases) ──
  static const Color blue50 = Color(0xFFEFF6FF);
  static const Color blue200 = Color(0xFFBFDBFE);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue700 = Color(0xFF1D4ED8);

  // ── Semantic Aliases (used by theme & components) ──
  static const Color primary = primaryGreen;
  static const Color primaryVariant = primaryGreenDark;
  static const Color secondary = accentGreen;
  static const Color background = greenWhite;
  static const Color surface = Colors.white;

  // ── Legacy aliases (for backward compat — mapped to green) ──
  static const Color brandOrange = primaryGreen;
  static const Color brandOrangeDark = primaryGreenDark;
  static const Color orangeSoft = greenSoft;
  static const Color darkGreenBg = emerald800;
  static const Color accentLime = Color(0xFFB6FF4D);
}
