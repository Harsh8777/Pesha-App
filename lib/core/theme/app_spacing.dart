import 'package:flutter/material.dart';

/// Pesha design system spacing constants.
///
/// Uses a 4px base grid for consistent, harmonious spacing
/// throughout the application. All spacing values are multiples of 4.
abstract final class AppSpacing {
  // ─── Base Unit ──────────────────────────────────────────────────────────────

  /// Base spacing unit (4px)
  static const double unit = 4.0;

  // ─── Spacing Scale ──────────────────────────────────────────────────────────

  /// 2px - hairline spacing
  static const double xxs = 2.0;

  /// 4px - minimal spacing
  static const double xs = 4.0;

  /// 8px - compact spacing
  static const double sm = 8.0;

  /// 12px - tight spacing
  static const double md = 12.0;

  /// 16px - standard spacing
  static const double lg = 16.0;

  /// 20px - comfortable spacing
  static const double xl = 20.0;

  /// 24px - section spacing
  static const double xxl = 24.0;

  /// 32px - group spacing
  static const double xxxl = 32.0;

  /// 40px - large section spacing
  static const double huge = 40.0;

  /// 48px - page section spacing
  static const double massive = 48.0;

  /// 64px - major section breaks
  static const double gigantic = 64.0;

  // ─── Border Radius ──────────────────────────────────────────────────────────

  /// 4px radius - subtle rounding (tags, badges)
  static const double radiusXs = 4.0;

  /// 8px radius - standard rounding (buttons, inputs)
  static const double radiusSm = 8.0;

  /// 12px radius - card rounding
  static const double radiusMd = 12.0;

  /// 16px radius - prominent rounding (modals, sheets)
  static const double radiusLg = 16.0;

  /// 20px radius - extra rounded (pills, floating elements)
  static const double radiusXl = 20.0;

  /// 24px radius - maximum rounding
  static const double radiusXxl = 24.0;

  /// Full circle radius
  static const double radiusFull = 999.0;

  // ─── Border Radius Helpers ──────────────────────────────────────────────────

  static const BorderRadius borderRadiusXs = BorderRadius.all(
    Radius.circular(radiusXs),
  );

  static const BorderRadius borderRadiusSm = BorderRadius.all(
    Radius.circular(radiusSm),
  );

  static const BorderRadius borderRadiusMd = BorderRadius.all(
    Radius.circular(radiusMd),
  );

  static const BorderRadius borderRadiusLg = BorderRadius.all(
    Radius.circular(radiusLg),
  );

  static const BorderRadius borderRadiusXl = BorderRadius.all(
    Radius.circular(radiusXl),
  );

  // ─── Padding Helpers ────────────────────────────────────────────────────────

  /// Standard page padding (horizontal: 16, vertical: 16)
  static const EdgeInsets pagePadding = EdgeInsets.all(lg);

  /// Standard card padding (16px all around)
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);

  /// Compact card padding (12px all around)
  static const EdgeInsets cardPaddingCompact = EdgeInsets.all(md);

  /// Input field padding
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );

  /// Section padding (vertical only)
  static const EdgeInsets sectionPadding = EdgeInsets.symmetric(
    vertical: xxl,
  );

  /// List item padding
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );

  // ─── Elevation / Shadow ─────────────────────────────────────────────────────

  /// Subtle shadow for cards
  static const List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Medium shadow for elevated elements
  static const List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  /// Large shadow for modals and floating elements
  static const List<BoxShadow> shadowLg = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 32,
      offset: Offset(0, 8),
    ),
  ];

  /// Gold glow shadow for premium elements
  static const List<BoxShadow> shadowGold = [
    BoxShadow(
      color: Color(0x33C9A96E),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}
