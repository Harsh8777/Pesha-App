/// Application-wide constants for the Pesha platform.
///
/// Contains configuration values, limits, and string constants
/// used across multiple features.
abstract final class AppConstants {
  // ─── App Info ───────────────────────────────────────────────────────────────

  /// Application name
  static const String appName = 'Pesha';

  /// Application tagline
  static const String appTagline = 'Business Compliance, Simplified.';

  /// Application version
  static const String appVersion = '1.0.0';

  /// Minimum supported app version
  static const String minSupportedVersion = '1.0.0';

  // ─── API Configuration ──────────────────────────────────────────────────────

  /// Base API URL (placeholder - configured per environment)
  static const String apiBaseUrl = 'https://api.pesha.app/v1';

  /// API request timeout in seconds
  static const int apiTimeout = 30;

  /// Maximum retry attempts for failed requests
  static const int maxRetryAttempts = 3;

  // ─── Pagination ─────────────────────────────────────────────────────────────

  /// Default page size for list queries
  static const int defaultPageSize = 20;

  /// Maximum page size allowed
  static const int maxPageSize = 100;

  // ─── File Uploads ───────────────────────────────────────────────────────────

  /// Maximum file upload size in MB
  static const int maxFileUploadSizeMb = 25;

  /// Maximum file upload size in bytes
  static const int maxFileUploadSizeBytes = maxFileUploadSizeMb * 1024 * 1024;

  /// Allowed document file extensions
  static const List<String> allowedDocumentExtensions = [
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'png',
    'jpg',
    'jpeg',
  ];

  /// Allowed image file extensions
  static const List<String> allowedImageExtensions = [
    'png',
    'jpg',
    'jpeg',
    'webp',
  ];

  // ─── Chat ───────────────────────────────────────────────────────────────────

  /// Maximum chat message length
  static const int maxMessageLength = 2000;

  /// Maximum messages to load per batch
  static const int messagesBatchSize = 50;

  // ─── Authentication ─────────────────────────────────────────────────────────

  /// Minimum password length
  static const int minPasswordLength = 8;

  /// Maximum login attempts before lockout
  static const int maxLoginAttempts = 5;

  /// Lockout duration in minutes
  static const int lockoutDurationMinutes = 15;

  /// Token refresh threshold in seconds (refresh 5 min before expiry)
  static const int tokenRefreshThreshold = 300;

  // ─── Cache ──────────────────────────────────────────────────────────────────

  /// Cache duration for user data in minutes
  static const int userCacheDurationMinutes = 30;

  /// Cache duration for compliance data in minutes
  static const int complianceCacheDurationMinutes = 15;

  // ─── Animation Durations ────────────────────────────────────────────────────

  /// Fast animation duration (150ms)
  static const Duration animationFast = Duration(milliseconds: 150);

  /// Normal animation duration (300ms)
  static const Duration animationNormal = Duration(milliseconds: 300);

  /// Slow animation duration (500ms)
  static const Duration animationSlow = Duration(milliseconds: 500);

  /// Page transition duration
  static const Duration pageTransition = Duration(milliseconds: 350);

  // ─── Responsive Breakpoints ─────────────────────────────────────────────────

  /// Mobile breakpoint max width
  static const double mobileBreakpoint = 600;

  /// Tablet breakpoint max width
  static const double tabletBreakpoint = 1200;

  /// Maximum content width for readability
  static const double maxContentWidth = 1400;

  // ─── SharedPreferences Keys ─────────────────────────────────────────────────

  static const String prefKeyThemeMode = 'theme_mode';
  static const String prefKeyAuthToken = 'auth_token';
  static const String prefKeyRefreshToken = 'refresh_token';
  static const String prefKeyUserId = 'user_id';
  static const String prefKeyOnboardingComplete = 'onboarding_complete';
  static const String prefKeyLastSync = 'last_sync';
}
