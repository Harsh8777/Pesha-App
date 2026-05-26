import 'package:flutter/material.dart';

import '../../../../shared/models/user_model.dart';
import '../../domain/models/dashboard_models.dart';

/// Repository for dashboard data.
///
/// Provides mock data for development and defines the interface
/// for future API integration.
class DashboardRepository {
  /// Fetches the current user profile.
  Future<UserModel> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return UserModel(
      id: 'usr_001',
      email: 'rajesh.kumar@techventures.in',
      firstName: 'Rajesh',
      lastName: 'Kumar',
      phone: '+91 98765 43210',
      role: UserRole.businessOwner,
      companyName: 'TechVentures Pvt Ltd',
      companyId: 'comp_001',
      isEmailVerified: true,
      isPhoneVerified: true,
      createdAt: DateTime(2023, 3, 15),
      lastLoginAt: DateTime.now(),
    );
  }

  /// Fetches the business health score.
  Future<BusinessHealthScore> getBusinessHealthScore() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return BusinessHealthScore(
      score: 78,
      maxScore: 100,
      breakdown: [
        const HealthScoreComponent(
          name: 'Tax Compliance',
          score: 85,
          maxScore: 100,
          icon: Icons.receipt_long,
        ),
        const HealthScoreComponent(
          name: 'ROC Filings',
          score: 90,
          maxScore: 100,
          icon: Icons.business,
        ),
        const HealthScoreComponent(
          name: 'Licenses',
          score: 65,
          maxScore: 100,
          icon: Icons.verified,
        ),
        const HealthScoreComponent(
          name: 'Documentation',
          score: 72,
          maxScore: 100,
          icon: Icons.folder,
        ),
      ],
      trend: 5.2,
      lastUpdated: DateTime.now().subtract(const Duration(hours: 2)),
    );
  }

  /// Fetches upcoming compliance filings.
  Future<List<ComplianceFiling>> getUpcomingFilings() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      ComplianceFiling(
        id: 'fil_001',
        title: 'GSTR-3B Return',
        type: FilingType.gst,
        dueDate: DateTime.now().add(const Duration(days: 5)),
        status: FilingStatus.due,
        period: 'October 2024',
      ),
      ComplianceFiling(
        id: 'fil_002',
        title: 'Annual ROC Filing (AOC-4)',
        type: FilingType.roc,
        dueDate: DateTime.now().add(const Duration(days: 15)),
        status: FilingStatus.upcoming,
        period: 'FY 2023-24',
      ),
      ComplianceFiling(
        id: 'fil_003',
        title: 'Advance Tax - Q3',
        type: FilingType.incomeTax,
        dueDate: DateTime.now().add(const Duration(days: 25)),
        status: FilingStatus.upcoming,
        period: 'Dec 2024',
      ),
      ComplianceFiling(
        id: 'fil_004',
        title: 'TDS Return - Q2',
        type: FilingType.tds,
        dueDate: DateTime.now().subtract(const Duration(days: 2)),
        status: FilingStatus.overdue,
        period: 'Jul-Sep 2024',
      ),
    ];
  }

  /// Fetches upcoming tasks.
  Future<List<DashboardTask>> getUpcomingTasks() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return [
      DashboardTask(
        id: 'task_001',
        title: 'Upload GST invoices for October',
        description: 'Upload all purchase and sales invoices for GSTR-3B filing',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        priority: TaskPriority.high,
        category: TaskCategory.documentUpload,
      ),
      DashboardTask(
        id: 'task_002',
        title: 'Review TDS computation sheet',
        description: 'Verify TDS amounts deducted for Q2 before filing',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: TaskPriority.critical,
        category: TaskCategory.tds,
      ),
      DashboardTask(
        id: 'task_003',
        title: 'Renew Shop & Establishment License',
        description: 'License expires in 10 days, initiate renewal process',
        dueDate: DateTime.now().add(const Duration(days: 10)),
        priority: TaskPriority.medium,
        category: TaskCategory.renewal,
      ),
      DashboardTask(
        id: 'task_004',
        title: 'Pay GST liability',
        description: 'Pay INR 45,200 GST liability for October',
        dueDate: DateTime.now().add(const Duration(days: 5)),
        priority: TaskPriority.high,
        category: TaskCategory.payment,
      ),
      DashboardTask(
        id: 'task_005',
        title: 'Submit ROC annual return documents',
        description: 'Prepare and submit balance sheet and profit & loss',
        dueDate: DateTime.now().add(const Duration(days: 14)),
        priority: TaskPriority.medium,
        category: TaskCategory.rocFiling,
      ),
    ];
  }

  /// Fetches recent activity items.
  Future<List<DashboardActivity>> getRecentActivities() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      DashboardActivity(
        id: 'act_001',
        title: 'GSTR-1 Filed Successfully',
        description: 'October 2024 return filed with 45 invoices',
        type: ActivityType.filingSubmitted,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      DashboardActivity(
        id: 'act_002',
        title: 'Payment Received',
        description: 'Invoice #INV-2024-089 - INR 15,000',
        type: ActivityType.paymentMade,
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      DashboardActivity(
        id: 'act_003',
        title: 'PAN Card Uploaded',
        description: 'Company PAN card document verified',
        type: ActivityType.documentUploaded,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      DashboardActivity(
        id: 'act_004',
        title: 'GST Registration Service',
        description: 'New service request submitted for branch office',
        type: ActivityType.serviceRequested,
        timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
      ),
      DashboardActivity(
        id: 'act_005',
        title: 'Compliance Status Updated',
        description: 'Trade License marked as renewed until Dec 2025',
        type: ActivityType.complianceUpdated,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
      ),
      DashboardActivity(
        id: 'act_006',
        title: 'TDS Challan Generated',
        description: 'Q2 TDS challan ready for payment',
        type: ActivityType.taskCompleted,
        timestamp: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  /// Fetches the relationship manager info.
  Future<RelationshipManager> getRelationshipManager() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const RelationshipManager(
      id: 'rm_001',
      name: 'Priya Sharma',
      designation: 'Senior Compliance Advisor',
      email: 'priya.sharma@pesha.in',
      phone: '+91 98765 12345',
      rating: 4.8,
      isAvailable: true,
    );
  }

  /// Fetches recent invoices.
  Future<List<InvoiceSummary>> getRecentInvoices() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      InvoiceSummary(
        id: 'inv_001',
        invoiceNumber: 'INV-2024-092',
        amount: 25000,
        status: InvoiceStatus.pending,
        dueDate: DateTime.now().add(const Duration(days: 7)),
        serviceName: 'GST Return Filing - Oct',
      ),
      InvoiceSummary(
        id: 'inv_002',
        invoiceNumber: 'INV-2024-089',
        amount: 15000,
        status: InvoiceStatus.paid,
        dueDate: DateTime.now().subtract(const Duration(days: 3)),
        serviceName: 'Annual ROC Compliance',
      ),
      InvoiceSummary(
        id: 'inv_003',
        invoiceNumber: 'INV-2024-085',
        amount: 8500,
        status: InvoiceStatus.overdue,
        dueDate: DateTime.now().subtract(const Duration(days: 10)),
        serviceName: 'TDS Filing - Q2',
      ),
    ];
  }

  /// Fetches active services.
  Future<List<ActiveService>> getActiveServices() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return [
      ActiveService(
        id: 'svc_001',
        name: 'GST Monthly Return',
        status: ServiceProgressStatus.inProgress,
        progress: 0.65,
        estimatedCompletion: DateTime.now().add(const Duration(days: 3)),
        assignedTo: 'Priya Sharma',
      ),
      ActiveService(
        id: 'svc_002',
        name: 'ROC Annual Filing',
        status: ServiceProgressStatus.underReview,
        progress: 0.85,
        estimatedCompletion: DateTime.now().add(const Duration(days: 7)),
        assignedTo: 'Amit Patel',
      ),
      ActiveService(
        id: 'svc_003',
        name: 'Trade License Renewal',
        status: ServiceProgressStatus.notStarted,
        progress: 0.0,
        estimatedCompletion: DateTime.now().add(const Duration(days: 15)),
        assignedTo: 'Priya Sharma',
      ),
    ];
  }

  /// Fetches notifications.
  Future<List<DashboardNotification>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      DashboardNotification(
        id: 'notif_001',
        title: 'TDS Return Overdue',
        message: 'Your Q2 TDS return is 2 days overdue. File now to avoid penalties.',
        type: NotificationType.deadline,
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        actionRoute: '/compliance',
      ),
      DashboardNotification(
        id: 'notif_002',
        title: 'Payment Due',
        message: 'Invoice INV-2024-092 of INR 25,000 is due in 7 days.',
        type: NotificationType.payment,
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        actionRoute: '/billing',
      ),
      DashboardNotification(
        id: 'notif_003',
        title: 'GSTR-1 Filing Acknowledged',
        message: 'Your October GSTR-1 return has been acknowledged by the portal.',
        type: NotificationType.update,
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        isRead: true,
      ),
      DashboardNotification(
        id: 'notif_004',
        title: 'License Expiring Soon',
        message: 'Shop & Establishment License expires in 10 days.',
        type: NotificationType.alert,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      DashboardNotification(
        id: 'notif_005',
        title: 'New Service Available',
        message: 'Import Export Code (IEC) registration now available on Pesha.',
        type: NotificationType.info,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        isRead: true,
      ),
    ];
  }

  /// Fetches KPI data.
  Future<Map<String, dynamic>> getKpiData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return {
      'pendingFilings': 4,
      'pendingFilingsTrend': -2,
      'documentsNeeded': 3,
      'documentsNeededTrend': 1,
      'activeServices': 3,
      'activeServicesTrend': 0,
      'overdueItems': 1,
      'overdueItemsTrend': -1,
    };
  }
}
