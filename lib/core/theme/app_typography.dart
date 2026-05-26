import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pesha design system typography scale.
///
/// Uses Inter for body text (clean, modern, highly legible) and
/// Outfit for display/headings (geometric, premium feel).
/// Follows a harmonious typographic scale for hierarchy.
abstract final class AppTypography {
  // ─── Display Styles (Outfit - Geometric, Premium) ───────────────────────────

  /// Display Large - 48px, used for hero sections
  static TextStyle displayLarge = GoogleFonts.outfit(
    fontSize: 48,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.5,
    height: 1.1,
  );

  /// Display Medium - 36px, used for page titles
  static TextStyle displayMedium = GoogleFonts.outfit(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    height: 1.2,
  );

  /// Display Small - 28px, used for section titles
  static TextStyle displaySmall = GoogleFonts.outfit(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    height: 1.2,
  );

  // ─── Heading Styles (Outfit) ────────────────────────────────────────────────

  /// Heading Large - 24px
  static TextStyle headingLarge = GoogleFonts.outfit(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.3,
  );

  /// Heading Medium - 20px
  static TextStyle headingMedium = GoogleFonts.outfit(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
  );

  /// Heading Small - 18px
  static TextStyle headingSmall = GoogleFonts.outfit(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.4,
  );

  // ─── Body Styles (Inter - Clean, Legible) ───────────────────────────────────

  /// Body Large - 16px, primary content
  static TextStyle bodyLarge = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.5,
  );

  /// Body Medium - 14px, secondary content
  static TextStyle bodyMedium = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.5,
  );

  /// Body Small - 12px, captions and metadata
  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.4,
  );

  // ─── Label Styles (Inter - Semibold) ────────────────────────────────────────

  /// Label Large - 14px semibold, buttons and prominent labels
  static TextStyle labelLarge = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
    height: 1.4,
  );

  /// Label Medium - 12px semibold, tags and badges
  static TextStyle labelMedium = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    height: 1.4,
  );

  /// Label Small - 10px semibold, micro labels
  static TextStyle labelSmall = GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    height: 1.4,
  );

  // ─── Special Styles ─────────────────────────────────────────────────────────

  /// KPI value - large numeric display
  static TextStyle kpiValue = GoogleFonts.outfit(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.1,
  );

  /// Navigation label
  static TextStyle navLabel = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.2,
  );

  /// Code/monospace style
  static TextStyle code = GoogleFonts.jetBrainsMono(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.5,
  );
}
