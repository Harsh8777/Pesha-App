import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/analytics_screen.dart';
import '../../features/admin/presentation/screens/filing_management_screen.dart';
import '../../features/admin/presentation/screens/notification_management_screen.dart';
import '../../features/admin/presentation/screens/staff_management_screen.dart';
import '../../features/admin/presentation/screens/user_management_screen.dart';
import '../../features/ai_assistant/presentation/screens/ai_assistant_screen.dart';
import '../../features/auth/presentation/screens/business_setup_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/billing/presentation/screens/invoice_detail_screen.dart';
import '../../features/billing/presentation/screens/invoice_list_screen.dart';
import '../../features/billing/presentation/screens/subscription_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/chat/presentation/screens/ticket_list_screen.dart';
import '../../features/compliance/presentation/screens/compliance_calendar_screen.dart';
import '../../features/compliance/presentation/screens/compliance_detail_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/documents/presentation/screens/document_preview_screen.dart';
import '../../features/documents/presentation/screens/document_vault_screen.dart';
import '../../features/services/presentation/screens/service_application_screen.dart';
import '../../features/services/presentation/screens/service_detail_screen.dart';
import '../../features/services/presentation/screens/service_marketplace_screen.dart';
import '../../shared/providers/auth_provider.dart';
import 'route_names.dart';

/// Global navigator key for GoRouter.
final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Shell navigator key for the main scaffold.
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// GoRouter provider for the Pesha application.
///
/// Configures all routes with authentication guards, redirects,
/// and nested navigation for the shell scaffold.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.dashboardPath,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == RouteNames.loginPath ||
          state.matchedLocation == RouteNames.registerPath ||
          state.matchedLocation == RouteNames.forgotPasswordPath ||
          state.matchedLocation == RouteNames.onboardingPath ||
          state.matchedLocation == RouteNames.otpPath ||
          state.matchedLocation == RouteNames.businessSetupPath ||
          state.matchedLocation == RouteNames.splashPath;

      // If not authenticated and not on auth route, redirect to login
      if (!isAuthenticated && !isAuthRoute) {
        return RouteNames.loginPath;
      }

      // If authenticated and on auth route, redirect to dashboard
      if (isAuthenticated && isAuthRoute) {
        return RouteNames.dashboardPath;
      }

      return null;
    },
    routes: [
      // ─── Auth Routes (no shell) ─────────────────────────────────────────
      GoRoute(
        path: RouteNames.splashPath,
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.loginPath,
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.registerPath,
        name: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.forgotPasswordPath,
        name: RouteNames.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.onboardingPath,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.otpPath,
        name: RouteNames.otp,
        builder: (context, state) => OtpVerificationScreen(
          phoneOrEmail: state.uri.queryParameters['contact'],
        ),
      ),
      GoRoute(
        path: RouteNames.businessSetupPath,
        name: RouteNames.businessSetup,
        builder: (context, state) => const BusinessSetupScreen(),
      ),

      // ─── Main Shell (authenticated routes) ──────────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => _ShellScaffold(child: child),
        routes: [
          // Dashboard
          GoRoute(
            path: RouteNames.dashboardPath,
            name: RouteNames.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),

          // Compliance
          GoRoute(
            path: RouteNames.compliancePath,
            name: RouteNames.compliance,
            builder: (context, state) => const ComplianceCalendarScreen(),
            routes: [
              GoRoute(
                path: RouteNames.complianceDetailPath,
                name: RouteNames.complianceDetail,
                builder: (context, state) => ComplianceDetailScreen(
                  complianceId: state.pathParameters['id'] ?? '',
                ),
              ),
              GoRoute(
                path: RouteNames.complianceChecklistPath,
                name: RouteNames.complianceChecklist,
                builder: (context, state) => _PlaceholderPage(
                  title: 'Checklist: ${state.pathParameters['id']}',
                ),
              ),
            ],
          ),

          // Services
          GoRoute(
            path: RouteNames.servicesPath,
            name: RouteNames.services,
            builder: (context, state) => const ServiceMarketplaceScreen(),
            routes: [
              GoRoute(
                path: RouteNames.serviceDetailPath,
                name: RouteNames.serviceDetail,
                builder: (context, state) => ServiceDetailScreen(
                  serviceId: state.pathParameters['id'] ?? '',
                ),
              ),
              GoRoute(
                path: RouteNames.serviceRequestPath,
                name: RouteNames.serviceRequest,
                builder: (context, state) => ServiceApplicationScreen(
                  serviceId: state.pathParameters['id'] ?? '',
                ),
              ),
            ],
          ),

          // Documents
          GoRoute(
            path: RouteNames.documentsPath,
            name: RouteNames.documents,
            builder: (context, state) => const DocumentVaultScreen(),
            routes: [
              GoRoute(
                path: RouteNames.documentDetailPath,
                name: RouteNames.documentDetail,
                builder: (context, state) => DocumentPreviewScreen(
                  documentId: state.pathParameters['id'] ?? '',
                ),
              ),
              GoRoute(
                path: RouteNames.documentUploadPath,
                name: RouteNames.documentUpload,
                builder: (context, state) =>
                    const _PlaceholderPage(title: 'Upload Document'),
              ),
            ],
          ),

          // Chat
          GoRoute(
            path: RouteNames.chatPath,
            name: RouteNames.chat,
            builder: (context, state) => const ChatListScreen(),
            routes: [
              GoRoute(
                path: RouteNames.chatConversationPath,
                name: RouteNames.chatConversation,
                builder: (context, state) => ChatScreen(
                  conversationId: state.pathParameters['id'] ?? '',
                ),
              ),
              GoRoute(
                path: RouteNames.chatTicketsPath,
                name: RouteNames.chatTickets,
                builder: (context, state) => const TicketListScreen(),
              ),
            ],
          ),

          // Billing
          GoRoute(
            path: RouteNames.billingPath,
            name: RouteNames.billing,
            builder: (context, state) => const SubscriptionScreen(),
            routes: [
              GoRoute(
                path: RouteNames.billingHistoryPath,
                name: RouteNames.billingHistory,
                builder: (context, state) => const InvoiceListScreen(),
              ),
              GoRoute(
                path: RouteNames.billingInvoiceDetailPath,
                name: RouteNames.billingInvoiceDetail,
                builder: (context, state) => InvoiceDetailScreen(
                  invoiceId: state.pathParameters['id'] ?? '',
                ),
              ),
              GoRoute(
                path: RouteNames.billingPlanPath,
                name: RouteNames.billingPlan,
                builder: (context, state) =>
                    const _PlaceholderPage(title: 'Subscription Plan'),
              ),
            ],
          ),

          // Admin
          GoRoute(
            path: RouteNames.adminPath,
            name: RouteNames.admin,
            builder: (context, state) => const AdminDashboardScreen(),
            routes: [
              GoRoute(
                path: RouteNames.adminUsersPath,
                name: RouteNames.adminUsers,
                builder: (context, state) => const UserManagementScreen(),
              ),
              GoRoute(
                path: RouteNames.adminFilingsPath,
                name: RouteNames.adminFilings,
                builder: (context, state) => const FilingManagementScreen(),
              ),
              GoRoute(
                path: RouteNames.adminStaffPath,
                name: RouteNames.adminStaff,
                builder: (context, state) => const StaffManagementScreen(),
              ),
              GoRoute(
                path: RouteNames.adminAnalyticsPath,
                name: RouteNames.adminAnalytics,
                builder: (context, state) => const AnalyticsScreen(),
              ),
              GoRoute(
                path: RouteNames.adminNotificationsPath,
                name: RouteNames.adminNotifications,
                builder: (context, state) =>
                    const NotificationManagementScreen(),
              ),
              GoRoute(
                path: RouteNames.adminSettingsPath,
                name: RouteNames.adminSettings,
                builder: (context, state) =>
                    const _PlaceholderPage(title: 'Admin Settings'),
              ),
            ],
          ),

          // AI Assistant
          GoRoute(
            path: RouteNames.aiAssistantPath,
            name: RouteNames.aiAssistant,
            builder: (context, state) => const AiAssistantScreen(),
          ),

          // Profile
          GoRoute(
            path: RouteNames.profilePath,
            name: RouteNames.profile,
            builder: (context, state) =>
                const _PlaceholderPage(title: 'Profile'),
          ),

          // Settings
          GoRoute(
            path: RouteNames.settingsPath,
            name: RouteNames.settings,
            builder: (context, state) =>
                const _PlaceholderPage(title: 'Settings'),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => _PlaceholderPage(
      title: '404 - Page Not Found',
    ),
  );
});

/// Temporary shell scaffold placeholder.
/// This will be replaced by PeshaScaffold in the shared widgets.
class _ShellScaffold extends StatelessWidget {
  const _ShellScaffold({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: child);
  }
}

/// Placeholder page widget used for routes without dedicated screens yet
/// (profile, settings, admin settings, compliance checklist, document upload).
class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          title,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}
