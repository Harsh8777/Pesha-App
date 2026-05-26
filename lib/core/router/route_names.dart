/// Route name constants for the Pesha application.
///
/// All route paths and names are defined here to prevent
/// magic strings throughout the codebase.
abstract final class RouteNames {
  // ─── Auth Routes ────────────────────────────────────────────────────────────

  static const String login = 'login';
  static const String loginPath = '/login';

  static const String register = 'register';
  static const String registerPath = '/register';

  static const String forgotPassword = 'forgot-password';
  static const String forgotPasswordPath = '/forgot-password';

  static const String onboarding = 'onboarding';
  static const String onboardingPath = '/onboarding';

  static const String otp = 'otp';
  static const String otpPath = '/otp';

  static const String businessSetup = 'business-setup';
  static const String businessSetupPath = '/business-setup';

  static const String splash = 'splash';
  static const String splashPath = '/splash';

  // ─── Main Shell Routes ──────────────────────────────────────────────────────

  static const String shell = 'shell';
  static const String shellPath = '/';

  // ─── Dashboard ──────────────────────────────────────────────────────────────

  static const String dashboard = 'dashboard';
  static const String dashboardPath = '/dashboard';

  // ─── Compliance ─────────────────────────────────────────────────────────────

  static const String compliance = 'compliance';
  static const String compliancePath = '/compliance';

  static const String complianceDetail = 'compliance-detail';
  static const String complianceDetailPath = 'detail/:id';

  static const String complianceChecklist = 'compliance-checklist';
  static const String complianceChecklistPath = 'checklist/:id';

  // ─── Services ───────────────────────────────────────────────────────────────

  static const String services = 'services';
  static const String servicesPath = '/services';

  static const String serviceDetail = 'service-detail';
  static const String serviceDetailPath = 'detail/:id';

  static const String serviceRequest = 'service-request';
  static const String serviceRequestPath = 'request/:id';

  // ─── Documents ──────────────────────────────────────────────────────────────

  static const String documents = 'documents';
  static const String documentsPath = '/documents';

  static const String documentDetail = 'document-detail';
  static const String documentDetailPath = 'detail/:id';

  static const String documentUpload = 'document-upload';
  static const String documentUploadPath = 'upload';

  // ─── Chat ───────────────────────────────────────────────────────────────────

  static const String chat = 'chat';
  static const String chatPath = '/chat';

  static const String chatConversation = 'chat-conversation';
  static const String chatConversationPath = 'conversation/:id';

  static const String chatTickets = 'chat-tickets';
  static const String chatTicketsPath = 'tickets';

  // ─── Billing ────────────────────────────────────────────────────────────────

  static const String billing = 'billing';
  static const String billingPath = '/billing';

  static const String billingHistory = 'billing-history';
  static const String billingHistoryPath = 'history';

  static const String billingPlan = 'billing-plan';
  static const String billingPlanPath = 'plan';

  static const String billingInvoiceDetail = 'billing-invoice-detail';
  static const String billingInvoiceDetailPath = 'invoices/:id';

  // ─── Admin ──────────────────────────────────────────────────────────────────

  static const String admin = 'admin';
  static const String adminPath = '/admin';

  static const String adminUsers = 'admin-users';
  static const String adminUsersPath = 'users';

  static const String adminFilings = 'admin-filings';
  static const String adminFilingsPath = 'filings';

  static const String adminStaff = 'admin-staff';
  static const String adminStaffPath = 'staff';

  static const String adminAnalytics = 'admin-analytics';
  static const String adminAnalyticsPath = 'analytics';

  static const String adminNotifications = 'admin-notifications';
  static const String adminNotificationsPath = 'notifications';

  static const String adminSettings = 'admin-settings';
  static const String adminSettingsPath = 'settings';

  // ─── AI Assistant ───────────────────────────────────────────────────────────

  static const String aiAssistant = 'ai-assistant';
  static const String aiAssistantPath = '/ai-assistant';

  // ─── Profile & Settings ─────────────────────────────────────────────────────

  static const String profile = 'profile';
  static const String profilePath = '/profile';

  static const String settings = 'settings';
  static const String settingsPath = '/settings';
}
