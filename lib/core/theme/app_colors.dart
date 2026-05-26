import 'package:flutter/material.dart';

/// Pesha design system color palette.
///
/// Premium fintech-grade palette inspired by Stripe, Mercury, and Linear.
/// Built around matte black, warm beige, soft gold, and premium off-white.
abstract final class AppColors {
  // ─── Primary Palette ────────────────────────────────────────────────────────

  /// Matte black - primary dark surface
  static const Color matteBlack = Color(0xFF1A1A1A);

  /// Warm beige - primary background (light mode)
  static const Color warmBeige = Color(0xFFF5F0E8);

  /// Soft gold - accent and interactive elements
  static const Color softGold = Color(0xFFC9A96E);

  /// Premium off-white - cards and elevated surfaces (light mode)
  static const Color premiumOffWhite = Color(0xFFFAFAF7);

  // ─── Extended Palette ───────────────────────────────────────────────────────

  /// Deep charcoal - darker variant of matte black
  static const Color deepCharcoal = Color(0xFF111111);

  /// Medium gray - secondary text, dividers
  static const Color mediumGray = Color(0xFF6B6B6B);

  /// Light gray - subtle backgrounds, disabled states
  static const Color lightGray = Color(0xFFE8E8E8);

  /// Pale gold - soft gold highlight
  static const Color paleGold = Color(0xFFE8D5A8);

  /// Dark gold - pressed/active gold state
  static const Color darkGold = Color(0xFFB08E4A);

  // ─── Dark Mode Surfaces ─────────────────────────────────────────────────────

  /// Dark surface - main background in dark mode
  static const Color darkSurface = Color(0xFF1A1A1A);

  /// Dark surface elevated - cards in dark mode
  static const Color darkSurfaceElevated = Color(0xFF242424);

  /// Dark surface highest - modals in dark mode
  static const Color darkSurfaceHighest = Color(0xFF2E2E2E);

  /// Dark border - subtle borders in dark mode
  static const Color darkBorder = Color(0xFF333333);

  // ─── Light Mode Surfaces ────────────────────────────────────────────────────

  /// Light surface - main background in light mode
  static const Color lightSurface = Color(0xFFF5F0E8);

  /// Light surface elevated - cards in light mode
  static const Color lightSurfaceElevated = Color(0xFFFAFAF7);

  /// Light border - subtle borders in light mode
  static const Color lightBorder = Color(0xFFE5E0D8);

  // ─── Semantic Colors ────────────────────────────────────────────────────────

  /// Success green
  static const Color success = Color(0xFF2E7D5B);

  /// Success green background
  static const Color successBackground = Color(0xFFE8F5E9);

  /// Warning amber
  static const Color warning = Color(0xFFD4A017);

  /// Warning amber background
  static const Color warningBackground = Color(0xFFFFF8E1);

  /// Error red
  static const Color error = Color(0xFFC5392F);

  /// Error red background
  static const Color errorBackground = Color(0xFFFFEBEE);

  /// Info blue
  static const Color info = Color(0xFF1976D2);

  /// Info blue background
  static const Color infoBackground = Color(0xFFE3F2FD);

  // ─── Text Colors ────────────────────────────────────────────────────────────

  /// Primary text - dark mode
  static const Color textPrimaryDark = Color(0xFFFAFAF7);

  /// Secondary text - dark mode
  static const Color textSecondaryDark = Color(0xFF9E9E9E);

  /// Tertiary text - dark mode
  static const Color textTertiaryDark = Color(0xFF6B6B6B);

  /// Primary text - light mode
  static const Color textPrimaryLight = Color(0xFF1A1A1A);

  /// Secondary text - light mode
  static const Color textSecondaryLight = Color(0xFF5A5A5A);

  /// Tertiary text - light mode
  static const Color textTertiaryLight = Color(0xFF8A8A8A);

  // ─── Gradient Definitions ───────────────────────────────────────────────────

  /// Premium gold gradient for CTAs and highlights
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD4B87A),
      Color(0xFFC9A96E),
      Color(0xFFB08E4A),
    ],
  );

  /// Dark surface gradient for premium depth
  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF242424),
      Color(0xFF1A1A1A),
    ],
  );

  /// Light shimmer gradient for skeleton loaders
  static const LinearGradient shimmerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFE8E8E8),
      Color(0xFFF5F5F5),
      Color(0xFFE8E8E8),
    ],
  );
}
