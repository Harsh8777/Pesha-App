/// Asset path constants for the Pesha application.
///
/// Centralizes all asset references to prevent magic strings
/// and enable easy asset management.
abstract final class AssetPaths {
  // ─── Base Paths ─────────────────────────────────────────────────────────────

  static const String _images = 'assets/images';
  static const String _icons = 'assets/icons';
  static const String _illustrations = 'assets/illustrations';

  // ─── Logo & Branding ────────────────────────────────────────────────────────

  static const String logoFull = '$_images/logo_full.svg';
  static const String logoMark = '$_images/logo_mark.svg';
  static const String logoLight = '$_images/logo_light.svg';
  static const String logoDark = '$_images/logo_dark.svg';

  // ─── Illustrations ──────────────────────────────────────────────────────────

  static const String illustrationEmpty = '$_illustrations/empty_state.svg';
  static const String illustrationError = '$_illustrations/error_state.svg';
  static const String illustrationSuccess = '$_illustrations/success.svg';
  static const String illustrationOnboarding =
      '$_illustrations/onboarding.svg';
  static const String illustrationNoData = '$_illustrations/no_data.svg';
  static const String illustrationWelcome = '$_illustrations/welcome.svg';

  // ─── Navigation Icons ───────────────────────────────────────────────────────

  static const String iconDashboard = '$_icons/dashboard.svg';
  static const String iconCompliance = '$_icons/compliance.svg';
  static const String iconServices = '$_icons/services.svg';
  static const String iconDocuments = '$_icons/documents.svg';
  static const String iconChat = '$_icons/chat.svg';
  static const String iconBilling = '$_icons/billing.svg';
  static const String iconAdmin = '$_icons/admin.svg';
  static const String iconAiAssistant = '$_icons/ai_assistant.svg';
  static const String iconProfile = '$_icons/profile.svg';
  static const String iconSettings = '$_icons/settings.svg';

  // ─── Status Icons ───────────────────────────────────────────────────────────

  static const String iconStatusCompliant = '$_icons/status_compliant.svg';
  static const String iconStatusPending = '$_icons/status_pending.svg';
  static const String iconStatusExpired = '$_icons/status_expired.svg';
  static const String iconStatusWarning = '$_icons/status_warning.svg';

  // ─── Action Icons ───────────────────────────────────────────────────────────

  static const String iconUpload = '$_icons/upload.svg';
  static const String iconDownload = '$_icons/download.svg';
  static const String iconShare = '$_icons/share.svg';
  static const String iconFilter = '$_icons/filter.svg';
  static const String iconSearch = '$_icons/search.svg';
  static const String iconNotification = '$_icons/notification.svg';
}
