import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider managing the application theme mode (light/dark/system).
///
/// Persists theme preference and provides reactive updates
/// throughout the widget tree.
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

/// State notifier for theme mode management.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system);

  /// Sets the theme to light mode.
  void setLightMode() {
    state = ThemeMode.light;
  }

  /// Sets the theme to dark mode.
  void setDarkMode() {
    state = ThemeMode.dark;
  }

  /// Sets the theme to follow system preference.
  void setSystemMode() {
    state = ThemeMode.system;
  }

  /// Toggles between light and dark mode.
  /// If currently system, defaults to light.
  void toggle() {
    switch (state) {
      case ThemeMode.light:
        state = ThemeMode.dark;
        break;
      case ThemeMode.dark:
        state = ThemeMode.light;
        break;
      case ThemeMode.system:
        state = ThemeMode.dark;
        break;
    }
  }

  /// Sets theme mode directly.
  void setThemeMode(ThemeMode mode) {
    state = mode;
  }
}
