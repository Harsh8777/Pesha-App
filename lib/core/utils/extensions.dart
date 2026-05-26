import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Useful extension methods for common Dart/Flutter types.

// ─── String Extensions ────────────────────────────────────────────────────────

extension StringExtensions on String {
  /// Capitalizes the first letter of the string.
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes each word in the string.
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Truncates string to [maxLength] and appends ellipsis if needed.
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }

  /// Returns initials from a name string (e.g., "John Doe" -> "JD").
  String get initials {
    if (isEmpty) return '';
    final parts = trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  /// Checks if string is a valid email format.
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  /// Checks if string is a valid phone number.
  bool get isValidPhone {
    return RegExp(r'^\+?[\d\s-]{10,}$').hasMatch(this);
  }
}

// ─── DateTime Extensions ──────────────────────────────────────────────────────

extension DateTimeExtensions on DateTime {
  /// Formats date as "Jan 15, 2024"
  String get formatted => DateFormat.yMMMd().format(this);

  /// Formats date as "January 15, 2024"
  String get formattedLong => DateFormat.yMMMMd().format(this);

  /// Formats date as "15/01/2024"
  String get formattedShort => DateFormat('dd/MM/yyyy').format(this);

  /// Formats time as "2:30 PM"
  String get formattedTime => DateFormat.jm().format(this);

  /// Formats date and time as "Jan 15, 2024 at 2:30 PM"
  String get formattedDateTime => '${DateFormat.yMMMd().format(this)} at ${DateFormat.jm().format(this)}';

  /// Returns relative time string (e.g., "2 hours ago", "yesterday")
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      if (days == 1) return 'Yesterday';
      return '$days days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    }
  }

  /// Returns true if this date is today.
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns true if this date is in the past.
  bool get isPast => isBefore(DateTime.now());

  /// Returns true if this date is in the future.
  bool get isFuture => isAfter(DateTime.now());
}

// ─── Num Extensions ───────────────────────────────────────────────────────────

extension NumExtensions on num {
  /// Formats number as currency (e.g., "KES 1,234.56")
  String toCurrency({String symbol = 'KES'}) {
    final format = NumberFormat.currency(symbol: '$symbol ', decimalDigits: 2);
    return format.format(this);
  }

  /// Formats number with commas (e.g., "1,234,567")
  String get formatted {
    return NumberFormat('#,##0').format(this);
  }

  /// Formats number as percentage (e.g., "85%")
  String get asPercentage => '${toStringAsFixed(0)}%';

  /// Formats number in compact form (e.g., "1.2K", "3.4M")
  String get compact => NumberFormat.compact().format(this);
}

// ─── BuildContext Extensions ──────────────────────────────────────────────────

extension BuildContextExtensions on BuildContext {
  /// Access the current theme data.
  ThemeData get theme => Theme.of(this);

  /// Access the current text theme.
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Access the current color scheme.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Get the screen size.
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Get screen width.
  double get screenWidth => screenSize.width;

  /// Get screen height.
  double get screenHeight => screenSize.height;

  /// Get the current brightness (light/dark).
  Brightness get brightness => Theme.of(this).brightness;

  /// Check if current theme is dark mode.
  bool get isDarkMode => brightness == Brightness.dark;

  /// Get safe area padding.
  EdgeInsets get padding => MediaQuery.paddingOf(this);

  /// Show a snackbar with the given message.
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
      ),
    );
  }
}

// ─── List Extensions ──────────────────────────────────────────────────────────

extension ListExtensions<T> on List<T> {
  /// Returns the list separated by [separator].
  List<T> separatedBy(T separator) {
    if (length <= 1) return this;
    final result = <T>[];
    for (var i = 0; i < length; i++) {
      result.add(this[i]);
      if (i < length - 1) result.add(separator);
    }
    return result;
  }
}
