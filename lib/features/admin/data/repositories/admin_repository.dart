import 'package:flutter/material.dart';

/// Admin repository providing mock data for the admin dashboard.
///
/// Contains mock users, revenue data, staff info, filing statistics,
/// and analytics data for development and preview purposes.
class AdminRepository {
  /// Get all users with pagination.
  Future<List<AdminUser>> getUsers({
    String? search,
    String? planFilter,
    String? statusFilter,
    int page = 1,
    int perPage = 20,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    var users = List<AdminUser>.from(_mockUsers);

    if (search != null && search.isNotEmpty) {
      final query = search.toLowerCase();
      users = users
          .where((u) =>
              u.name.toLowerCase().contains(query) ||
              u.company.toLowerCase().contains(query) ||
              u.email.toLowerCase().contains(query))
          .toList();
    }

    if (planFilter != null && planFilter.isNotEmpty) {
      users = users.where((u) => u.plan == planFilter).toList();
    }

    if (statusFilter != null && statusFilter.isNotEmpty) {
      users = users.where((u) => u.status == statusFilter).toList();
    }

    return users;
  }

  /// Get monthly revenue data for the past 12 months.
  Future<List<MonthlyRevenue>> getRevenueData() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockRevenueData;
  }

  /// Get staff members list.
  Future<List<StaffMember>> getStaff() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockStaff;
  }

  /// Get all filings across users.
  Future<List<AdminFiling>> getFilings({
    String? typeFilter,
    String? statusFilter,
    String? assignedTo,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    var filings = List<AdminFiling>.from(_mockFilings);

    if (typeFilter != null && typeFilter.isNotEmpty) {
      filings = filings.where((f) => f.type == typeFilter).toList();
    }

    if (statusFilter != null && statusFilter.isNotEmpty) {
      filings = filings.where((f) => f.status == statusFilter).toList();
    }

    if (assignedTo != null && assignedTo.isNotEmpty) {
      filings = filings.where((f) => f.assignedTo == assignedTo).toList();
    }

    return filings;
  }

  /// Get admin dashboard KPI stats.
  Future<AdminStats> getStats() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const AdminStats(
      totalUsers: 1247,
      monthlyRevenue: 892500,
      activeServices: 3456,
      pendingTickets: 23,
      userGrowth: 12.5,
      revenueGrowth: 8.3,
      serviceGrowth: 15.2,
      ticketChange: -18.0,
    );
  }

  /// Get lead funnel data.
  Future<List<FunnelStage>> getFunnelData() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockFunnelData;
  }

  /// Get customer segment data.
  Future<List<CustomerSegment>> getCustomerSegments() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockCustomerSegments;
  }

  /// Get service analytics data.
  Future<List<ServiceAnalytics>> getServiceAnalytics() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _mockServiceAnalytics;
  }

  /// Get notification history.
  Future<List<AdminNotification>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockNotifications;
  }
}

// ─── Models ─────────────────────────────────────────────────────────────────

class AdminUser {
  const AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.company,
    required this.plan,
    required this.status,
    required this.joinedDate,
    this.avatar,
  });

  final String id;
  final String name;
  final String email;
  final String company;
  final String plan;
  final String status;
  final DateTime joinedDate;
  final String? avatar;
}

class MonthlyRevenue {
  const MonthlyRevenue({
    required this.month,
    required this.revenue,
    required this.previousRevenue,
  });

  final String month;
  final double revenue;
  final double previousRevenue;
}

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.assignedClients,
    required this.activeTasks,
    required this.rating,
    this.avatar,
  });

  final String id;
  final String name;
  final String role;
  final int assignedClients;
  final int activeTasks;
  final double rating;
  final String? avatar;
}

class AdminFiling {
  const AdminFiling({
    required this.id,
    required this.userName,
    required this.company,
    required this.type,
    required this.status,
    required this.dueDate,
    this.assignedTo,
  });

  final String id;
  final String userName;
  final String company;
  final String type;
  final String status;
  final DateTime dueDate;
  final String? assignedTo;
}

class AdminStats {
  const AdminStats({
    required this.totalUsers,
    required this.monthlyRevenue,
    required this.activeServices,
    required this.pendingTickets,
    required this.userGrowth,
    required this.revenueGrowth,
    required this.serviceGrowth,
    required this.ticketChange,
  });

  final int totalUsers;
  final double monthlyRevenue;
  final int activeServices;
  final int pendingTickets;
  final double userGrowth;
  final double revenueGrowth;
  final double serviceGrowth;
  final double ticketChange;
}

class FunnelStage {
  const FunnelStage({
    required this.name,
    required this.count,
    required this.percentage,
    required this.conversionRate,
  });

  final String name;
  final int count;
  final double percentage;
  final double conversionRate;
}

class CustomerSegment {
  const CustomerSegment({
    required this.name,
    required this.count,
    required this.trend,
    required this.color,
  });

  final String name;
  final int count;
  final double trend;
  final Color color;
}

class ServiceAnalytics {
  const ServiceAnalytics({
    required this.name,
    required this.revenue,
    required this.completionRate,
    required this.avgProcessingDays,
    required this.activeCount,
  });

  final String name;
  final double revenue;
  final double completionRate;
  final int avgProcessingDays;
  final int activeCount;
}

class AdminNotification {
  const AdminNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.segment,
    required this.sentAt,
    required this.readCount,
    required this.totalSent,
  });

  final String id;
  final String title;
  final String body;
  final String segment;
  final DateTime sentAt;
  final int readCount;
  final int totalSent;
}

// ─── Mock Data ──────────────────────────────────────────────────────────────

final _mockUsers = List.generate(20, (i) {
  final plans = ['Starter', 'Professional', 'Enterprise', 'Custom'];
  final statuses = ['Active', 'Active', 'Active', 'Inactive', 'Suspended'];
  final companies = [
    'TechCorp India',
    'Pinnacle Solutions',
    'GreenLeaf Exports',
    'Nova Fintech',
    'Skyline Traders',
    'Apex Industries',
    'Digital Dynamics',
    'CloudFirst Labs',
    'Metro Logistics',
    'Zenith Pharma',
    'Bright Ventures',
    'CoreTech Systems',
    'Omega Retail',
    'Vanguard Consulting',
    'Nexus Infra',
    'Stellar Foods',
    'Prism Analytics',
    'Quantum Energy',
    'Fusion Textiles',
    'Harmony Health',
  ];
  final names = [
    'Rajesh Kumar',
    'Priya Sharma',
    'Amit Patel',
    'Sneha Gupta',
    'Vikram Singh',
    'Anita Desai',
    'Suresh Nair',
    'Meera Joshi',
    'Karan Malhotra',
    'Deepa Reddy',
    'Arjun Verma',
    'Kavita Iyer',
    'Ravi Mehta',
    'Pooja Saxena',
    'Nikhil Rao',
    'Swati Bhatt',
    'Manish Kapoor',
    'Divya Pillai',
    'Gaurav Tiwari',
    'Neha Agarwal',
  ];

  return AdminUser(
    id: 'user_${i + 1}',
    name: names[i],
    email: '${names[i].toLowerCase().replaceAll(' ', '.')}@company.com',
    company: companies[i],
    plan: plans[i % plans.length],
    status: statuses[i % statuses.length],
    joinedDate: DateTime(2024, 1, 1).subtract(Duration(days: i * 15)),
  );
});

const _mockRevenueData = [
  MonthlyRevenue(month: 'Jan', revenue: 650000, previousRevenue: 580000),
  MonthlyRevenue(month: 'Feb', revenue: 720000, previousRevenue: 620000),
  MonthlyRevenue(month: 'Mar', revenue: 680000, previousRevenue: 640000),
  MonthlyRevenue(month: 'Apr', revenue: 750000, previousRevenue: 690000),
  MonthlyRevenue(month: 'May', revenue: 810000, previousRevenue: 710000),
  MonthlyRevenue(month: 'Jun', revenue: 780000, previousRevenue: 730000),
  MonthlyRevenue(month: 'Jul', revenue: 850000, previousRevenue: 760000),
  MonthlyRevenue(month: 'Aug', revenue: 820000, previousRevenue: 790000),
  MonthlyRevenue(month: 'Sep', revenue: 880000, previousRevenue: 810000),
  MonthlyRevenue(month: 'Oct', revenue: 920000, previousRevenue: 830000),
  MonthlyRevenue(month: 'Nov', revenue: 870000, previousRevenue: 850000),
  MonthlyRevenue(month: 'Dec', revenue: 892500, previousRevenue: 870000),
];

const _mockStaff = [
  StaffMember(
    id: 'staff_1',
    name: 'Arun Krishnamurthy',
    role: 'Admin',
    assignedClients: 0,
    activeTasks: 12,
    rating: 4.9,
  ),
  StaffMember(
    id: 'staff_2',
    name: 'Lakshmi Venkatesh',
    role: 'Manager',
    assignedClients: 45,
    activeTasks: 8,
    rating: 4.7,
  ),
  StaffMember(
    id: 'staff_3',
    name: 'Rohit Bansal',
    role: 'Relationship Manager',
    assignedClients: 32,
    activeTasks: 15,
    rating: 4.5,
  ),
  StaffMember(
    id: 'staff_4',
    name: 'Priyanka Nair',
    role: 'Relationship Manager',
    assignedClients: 28,
    activeTasks: 11,
    rating: 4.8,
  ),
  StaffMember(
    id: 'staff_5',
    name: 'Sanjay Mishra',
    role: 'Support',
    assignedClients: 0,
    activeTasks: 23,
    rating: 4.3,
  ),
  StaffMember(
    id: 'staff_6',
    name: 'Ananya Chatterjee',
    role: 'Support',
    assignedClients: 0,
    activeTasks: 19,
    rating: 4.6,
  ),
  StaffMember(
    id: 'staff_7',
    name: 'Vikash Yadav',
    role: 'Manager',
    assignedClients: 38,
    activeTasks: 6,
    rating: 4.4,
  ),
  StaffMember(
    id: 'staff_8',
    name: 'Divya Raghavan',
    role: 'Relationship Manager',
    assignedClients: 25,
    activeTasks: 14,
    rating: 4.7,
  ),
];

final _mockFilings = List.generate(30, (i) {
  final types = [
    'GST Return',
    'Income Tax',
    'TDS Filing',
    'ROC Annual',
    'PF Return',
    'ESI Return',
  ];
  final statuses = [
    'Pending',
    'In Progress',
    'Under Review',
    'Completed',
    'Overdue',
  ];
  final staffNames = [
    'Rohit Bansal',
    'Priyanka Nair',
    'Divya Raghavan',
    null,
  ];

  return AdminFiling(
    id: 'filing_${i + 1}',
    userName: _mockUsers[i % 20].name,
    company: _mockUsers[i % 20].company,
    type: types[i % types.length],
    status: statuses[i % statuses.length],
    dueDate: DateTime(2024, 12, 1).add(Duration(days: i * 3)),
    assignedTo: staffNames[i % staffNames.length],
  );
});

const _mockFunnelData = [
  FunnelStage(
    name: 'Inquiry',
    count: 520,
    percentage: 100,
    conversionRate: 100,
  ),
  FunnelStage(
    name: 'Consultation',
    count: 338,
    percentage: 65,
    conversionRate: 65,
  ),
  FunnelStage(
    name: 'Proposal',
    count: 208,
    percentage: 40,
    conversionRate: 61.5,
  ),
  FunnelStage(
    name: 'Closed Won',
    count: 130,
    percentage: 25,
    conversionRate: 62.5,
  ),
];

const _mockCustomerSegments = [
  CustomerSegment(
    name: 'New',
    count: 156,
    trend: 22.3,
    color: Color(0xFF1976D2),
  ),
  CustomerSegment(
    name: 'Active',
    count: 892,
    trend: 5.1,
    color: Color(0xFF2E7D5B),
  ),
  CustomerSegment(
    name: 'At-Risk',
    count: 124,
    trend: -3.2,
    color: Color(0xFFD4A017),
  ),
  CustomerSegment(
    name: 'Churned',
    count: 75,
    trend: -12.0,
    color: Color(0xFFC5392F),
  ),
];

const _mockServiceAnalytics = [
  ServiceAnalytics(
    name: 'GST Filing',
    revenue: 345000,
    completionRate: 94.5,
    avgProcessingDays: 3,
    activeCount: 456,
  ),
  ServiceAnalytics(
    name: 'Income Tax Returns',
    revenue: 280000,
    completionRate: 91.2,
    avgProcessingDays: 5,
    activeCount: 312,
  ),
  ServiceAnalytics(
    name: 'Company Registration',
    revenue: 125000,
    completionRate: 88.7,
    avgProcessingDays: 12,
    activeCount: 89,
  ),
  ServiceAnalytics(
    name: 'Trademark Filing',
    revenue: 98000,
    completionRate: 85.3,
    avgProcessingDays: 21,
    activeCount: 67,
  ),
  ServiceAnalytics(
    name: 'ROC Compliance',
    revenue: 75000,
    completionRate: 96.1,
    avgProcessingDays: 4,
    activeCount: 234,
  ),
];

final _mockNotifications = [
  AdminNotification(
    id: 'notif_1',
    title: 'GST Filing Deadline Reminder',
    body: 'Your GST return for Q3 is due in 5 days. Complete it now to avoid penalties.',
    segment: 'All Users',
    sentAt: DateTime.now().subtract(const Duration(hours: 2)),
    readCount: 834,
    totalSent: 1247,
  ),
  AdminNotification(
    id: 'notif_2',
    title: 'New Feature: AI Compliance Assistant',
    body: 'Try our new AI-powered compliance assistant for personalized recommendations.',
    segment: 'Professional Plan',
    sentAt: DateTime.now().subtract(const Duration(days: 1)),
    readCount: 412,
    totalSent: 680,
  ),
  AdminNotification(
    id: 'notif_3',
    title: 'Service Offer: 20% Off Annual Filing',
    body: 'Exclusive offer for Enterprise plan users. Get 20% off on annual ROC filing.',
    segment: 'Enterprise Plan',
    sentAt: DateTime.now().subtract(const Duration(days: 3)),
    readCount: 189,
    totalSent: 245,
  ),
  AdminNotification(
    id: 'notif_4',
    title: 'System Maintenance Notice',
    body: 'Scheduled maintenance on Dec 15, 2:00 AM - 4:00 AM IST. Services may be briefly unavailable.',
    segment: 'All Users',
    sentAt: DateTime.now().subtract(const Duration(days: 5)),
    readCount: 1102,
    totalSent: 1247,
  ),
];
