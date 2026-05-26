import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Responsive design utilities for the Pesha application.
///
/// Provides breakpoint detection, responsive value selection,
/// and layout helpers for mobile, tablet, and desktop layouts.
abstract final class ResponsiveUtils {
  /// Returns true if the screen width is mobile (<600px).
  static bool isMobile(BuildContext context) {
    return MediaQuery.sizeOf(context).width < AppConstants.mobileBreakpoint;
  }

  /// Returns true if the screen width is tablet (600-1200px).
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= AppConstants.mobileBreakpoint &&
        width < AppConstants.tabletBreakpoint;
  }

  /// Returns true if the screen width is desktop (>1200px).
  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= AppConstants.tabletBreakpoint;
  }

  /// Returns the appropriate value based on screen size.
  ///
  /// Falls back gracefully: if [tablet] is null, uses [mobile].
  /// If [desktop] is null, uses [tablet] then [mobile].
  static T responsive<T>(
    BuildContext context, {
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop(context)) {
      return desktop ?? tablet ?? mobile;
    }
    if (isTablet(context)) {
      return tablet ?? mobile;
    }
    return mobile;
  }

  /// Returns the number of grid columns based on screen size.
  static int gridColumns(BuildContext context) {
    return responsive(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 3,
    );
  }

  /// Returns horizontal padding based on screen size.
  static double horizontalPadding(BuildContext context) {
    return responsive(
      context,
      mobile: 16.0,
      tablet: 24.0,
      desktop: 32.0,
    );
  }

  /// Returns the cross-axis count for grid layouts.
  static int crossAxisCount(BuildContext context, {int? maxColumns}) {
    final columns = responsive(
      context,
      mobile: 1,
      tablet: 2,
      desktop: maxColumns ?? 3,
    );
    return columns;
  }

  /// Returns maximum content width, constrained for readability.
  static double maxContentWidth(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    if (screenWidth > AppConstants.maxContentWidth) {
      return AppConstants.maxContentWidth;
    }
    return screenWidth;
  }

  /// Returns true if navigation should use a rail (desktop/tablet).
  static bool shouldShowNavRail(BuildContext context) {
    return !isMobile(context);
  }

  /// Returns true if navigation should use bottom bar (mobile only).
  static bool shouldShowBottomNav(BuildContext context) {
    return isMobile(context);
  }

  /// Returns the navigation rail width based on platform.
  static double navRailWidth(BuildContext context) {
    return responsive(
      context,
      mobile: 0,
      tablet: 72,
      desktop: 256,
    );
  }

  /// Returns whether the nav rail should show extended labels.
  static bool isNavRailExtended(BuildContext context) {
    return isDesktop(context);
  }
}

/// A responsive builder widget that rebuilds based on breakpoints.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  /// Widget to show on mobile screens (<600px).
  final Widget mobile;

  /// Widget to show on tablet screens (600-1200px).
  /// Falls back to [mobile] if null.
  final Widget? tablet;

  /// Widget to show on desktop screens (>1200px).
  /// Falls back to [tablet] then [mobile] if null.
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    return ResponsiveUtils.responsive(
      context,
      mobile: mobile,
      tablet: tablet,
      desktop: desktop,
    );
  }
}
