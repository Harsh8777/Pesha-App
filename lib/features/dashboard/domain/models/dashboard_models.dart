import 'package:flutter/material.dart';

/// Business health score model for the dashboard.
class BusinessHealthScore {
  const BusinessHealthScore({
    required this.score,
    required this.maxScore,
    required this.breakdown,
    this.trend,
    this.lastUpdated,
  });

  /// Current health score (0-100).
  final int score;

  /// Maximum possible score.
  final int maxScore;

  /// Breakdown of score components.
  final List<HealthScoreComponent> breakdown;

  /// Trend compared to last period.
  final double? trend;

  /// Last time the score was calculated.
  final DateTime? lastUpdated;

  /// Score as percentage (0.0 to 1.0).
  double get percentage => score / maxScore;

  /// Color based on score range.
  Color get scoreColor {
    if (score >= 80) return const Color(0xFF2E7D5B);
    if (score >= 60) return const Color(0xFFC9A96E);
    if (score >= 40) return const Color(0xFFD4A017);
    return const Color(0xFFC5392F);
  }

  /// Label based on score range.
  String get scoreLabel {
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Good';
    if (score >= 40) return 'Fair';
    return 'Needs Attention';
  }
}

/// Individual component of the health score breakdown.
class HealthScoreComponent {
  const HealthScoreComponent({
    required this.name,
    required this.score,
    required this.maxScore,
    required this.icon,
  });

  final String name;
  final int score;
  final int maxScore;
  final IconData icon;

  double get percentage => score / maxScore;
}

/// Upcoming task item for the dashboard.
class DashboardTask {
  const DashboardTask({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.priority,
    required this.category,
    this.isCompleted = false,
    this.assignedTo,
  });

  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskCategory category;
  final bool isCompleted;
  final String? assignedTo;

  /// Days remaining until due date.
  int get daysRemaining => dueDate.difference(DateTime.now()).inDays;

  /// Whether the task is overdue.
  bool get isOverdue => daysRemaining < 0;

  /// Whether the task is due today.
  bool get isDueToday => daysRemaining == 0;

  /// Color based on urgency.
  Color get urgencyColor {
    if (isOverdue) return const Color(0xFFC5392F);
    if (daysRemaining <= 3) return const Color(0xFFD4A017);
    if (daysRemaining <= 7) return const Color(0xFFC9A96E);
    return const Color(0xFF2E7D5B);
  }
}

/// Task priority levels.
enum TaskPriority {
  low,
  medium,
  high,
  critical;

  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.critical:
        return 'Critical';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.low:
        return const Color(0xFF6B6B6B);
      case TaskPriority.medium:
        return const Color(0xFFC9A96E);
      case TaskPriority.high:
        return const Color(0xFFD4A017);
      case TaskPriority.critical:
        return const Color(0xFFC5392F);
    }
  }
}

/// Task category types.
enum TaskCategory {
  gstFiling,
  rocFiling,
  incomeTax,
  tds,
  documentUpload,
  renewal,
  payment,
  other;

  String get label {
    switch (this) {
      case TaskCategory.gstFiling:
        return 'GST Filing';
      case TaskCategory.rocFiling:
        return 'ROC Filing';
      case TaskCategory.incomeTax:
        return 'Income Tax';
      case TaskCategory.tds:
        return 'TDS';
      case TaskCategory.documentUpload:
        return 'Document Upload';
      case TaskCategory.renewal:
        return 'Renewal';
      case TaskCategory.payment:
        return 'Payment';
      case TaskCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case TaskCategory.gstFiling:
        return Icons.receipt_long;
      case TaskCategory.rocFiling:
        return Icons.business;
      case TaskCategory.incomeTax:
        return Icons.account_balance;
      case TaskCategory.tds:
        return Icons.calculate;
      case TaskCategory.documentUpload:
        return Icons.upload_file;
      case TaskCategory.renewal:
        return Icons.autorenew;
      case TaskCategory.payment:
        return Icons.payment;
      case TaskCategory.other:
        return Icons.task_alt;
    }
  }
}

/// Activity item for the recent activity timeline.
class DashboardActivity {
  const DashboardActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.timestamp,
    this.metadata,
  });

  final String id;
  final String title;
  final String description;
  final ActivityType type;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  /// Formatted relative time.
  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }
}

/// Activity type enumeration.
enum ActivityType {
  filingSubmitted,
  documentUploaded,
  paymentMade,
  serviceRequested,
  complianceUpdated,
  taskCompleted,
  reminderSent;

  String get label {
    switch (this) {
      case ActivityType.filingSubmitted:
        return 'Filing Submitted';
      case ActivityType.documentUploaded:
        return 'Document Uploaded';
      case ActivityType.paymentMade:
        return 'Payment Made';
      case ActivityType.serviceRequested:
        return 'Service Requested';
      case ActivityType.complianceUpdated:
        return 'Compliance Updated';
      case ActivityType.taskCompleted:
        return 'Task Completed';
      case ActivityType.reminderSent:
        return 'Reminder Sent';
    }
  }

  IconData get icon {
    switch (this) {
      case ActivityType.filingSubmitted:
        return Icons.send;
      case ActivityType.documentUploaded:
        return Icons.cloud_upload;
      case ActivityType.paymentMade:
        return Icons.payment;
      case ActivityType.serviceRequested:
        return Icons.add_business;
      case ActivityType.complianceUpdated:
        return Icons.verified;
      case ActivityType.taskCompleted:
        return Icons.check_circle;
      case ActivityType.reminderSent:
        return Icons.notifications;
    }
  }

  Color get color {
    switch (this) {
      case ActivityType.filingSubmitted:
        return const Color(0xFF1976D2);
      case ActivityType.documentUploaded:
        return const Color(0xFF2E7D5B);
      case ActivityType.paymentMade:
        return const Color(0xFFC9A96E);
      case ActivityType.serviceRequested:
        return const Color(0xFF7B1FA2);
      case ActivityType.complianceUpdated:
        return const Color(0xFF2E7D5B);
      case ActivityType.taskCompleted:
        return const Color(0xFF2E7D5B);
      case ActivityType.reminderSent:
        return const Color(0xFFD4A017);
    }
  }
}

/// Relationship manager model.
class RelationshipManager {
  const RelationshipManager({
    required this.id,
    required this.name,
    required this.designation,
    this.photoUrl,
    required this.email,
    required this.phone,
    this.rating,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String designation;
  final String? photoUrl;
  final String email;
  final String phone;
  final double? rating;
  final bool isAvailable;

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '';
  }
}

/// Invoice summary model for the dashboard.
class InvoiceSummary {
  const InvoiceSummary({
    required this.id,
    required this.invoiceNumber,
    required this.amount,
    required this.status,
    required this.dueDate,
    this.serviceName,
  });

  final String id;
  final String invoiceNumber;
  final double amount;
  final InvoiceStatus status;
  final DateTime dueDate;
  final String? serviceName;

  String get formattedAmount => 'INR ${amount.toStringAsFixed(0)}';
}

/// Invoice status enumeration.
enum InvoiceStatus {
  paid,
  pending,
  overdue,
  cancelled;

  String get label {
    switch (this) {
      case InvoiceStatus.paid:
        return 'Paid';
      case InvoiceStatus.pending:
        return 'Pending';
      case InvoiceStatus.overdue:
        return 'Overdue';
      case InvoiceStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color get color {
    switch (this) {
      case InvoiceStatus.paid:
        return const Color(0xFF2E7D5B);
      case InvoiceStatus.pending:
        return const Color(0xFFD4A017);
      case InvoiceStatus.overdue:
        return const Color(0xFFC5392F);
      case InvoiceStatus.cancelled:
        return const Color(0xFF6B6B6B);
    }
  }
}

/// Active service status for the dashboard.
class ActiveService {
  const ActiveService({
    required this.id,
    required this.name,
    required this.status,
    required this.progress,
    this.estimatedCompletion,
    this.assignedTo,
  });

  final String id;
  final String name;
  final ServiceProgressStatus status;
  final double progress;
  final DateTime? estimatedCompletion;
  final String? assignedTo;
}

/// Service progress status.
enum ServiceProgressStatus {
  notStarted,
  inProgress,
  underReview,
  completed;

  String get label {
    switch (this) {
      case ServiceProgressStatus.notStarted:
        return 'Not Started';
      case ServiceProgressStatus.inProgress:
        return 'In Progress';
      case ServiceProgressStatus.underReview:
        return 'Under Review';
      case ServiceProgressStatus.completed:
        return 'Completed';
    }
  }

  Color get color {
    switch (this) {
      case ServiceProgressStatus.notStarted:
        return const Color(0xFF6B6B6B);
      case ServiceProgressStatus.inProgress:
        return const Color(0xFF1976D2);
      case ServiceProgressStatus.underReview:
        return const Color(0xFFD4A017);
      case ServiceProgressStatus.completed:
        return const Color(0xFF2E7D5B);
    }
  }
}

/// Notification model for the notification panel.
class DashboardNotification {
  const DashboardNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.actionRoute,
  });

  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? actionRoute;

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }
}

/// Notification type.
enum NotificationType {
  deadline,
  payment,
  update,
  alert,
  info;

  IconData get icon {
    switch (this) {
      case NotificationType.deadline:
        return Icons.schedule;
      case NotificationType.payment:
        return Icons.payment;
      case NotificationType.update:
        return Icons.update;
      case NotificationType.alert:
        return Icons.warning_amber;
      case NotificationType.info:
        return Icons.info_outline;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.deadline:
        return const Color(0xFFC5392F);
      case NotificationType.payment:
        return const Color(0xFFC9A96E);
      case NotificationType.update:
        return const Color(0xFF1976D2);
      case NotificationType.alert:
        return const Color(0xFFD4A017);
      case NotificationType.info:
        return const Color(0xFF6B6B6B);
    }
  }
}

/// Compliance filing item for the overview card.
class ComplianceFiling {
  const ComplianceFiling({
    required this.id,
    required this.title,
    required this.type,
    required this.dueDate,
    required this.status,
    this.period,
  });

  final String id;
  final String title;
  final FilingType type;
  final DateTime dueDate;
  final FilingStatus status;
  final String? period;

  int get daysRemaining => dueDate.difference(DateTime.now()).inDays;
  bool get isOverdue => daysRemaining < 0;
}

/// Filing type enumeration.
enum FilingType {
  gst,
  roc,
  incomeTax,
  tds,
  other;

  String get label {
    switch (this) {
      case FilingType.gst:
        return 'GST';
      case FilingType.roc:
        return 'ROC';
      case FilingType.incomeTax:
        return 'Income Tax';
      case FilingType.tds:
        return 'TDS';
      case FilingType.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case FilingType.gst:
        return Icons.receipt_long;
      case FilingType.roc:
        return Icons.business;
      case FilingType.incomeTax:
        return Icons.account_balance;
      case FilingType.tds:
        return Icons.calculate;
      case FilingType.other:
        return Icons.description;
    }
  }

  Color get color {
    switch (this) {
      case FilingType.gst:
        return const Color(0xFF1976D2);
      case FilingType.roc:
        return const Color(0xFF7B1FA2);
      case FilingType.incomeTax:
        return const Color(0xFF2E7D5B);
      case FilingType.tds:
        return const Color(0xFFD4A017);
      case FilingType.other:
        return const Color(0xFF6B6B6B);
    }
  }
}

/// Filing status.
enum FilingStatus {
  upcoming,
  due,
  overdue,
  filed,
  acknowledged;

  String get label {
    switch (this) {
      case FilingStatus.upcoming:
        return 'Upcoming';
      case FilingStatus.due:
        return 'Due';
      case FilingStatus.overdue:
        return 'Overdue';
      case FilingStatus.filed:
        return 'Filed';
      case FilingStatus.acknowledged:
        return 'Acknowledged';
    }
  }

  Color get color {
    switch (this) {
      case FilingStatus.upcoming:
        return const Color(0xFF1976D2);
      case FilingStatus.due:
        return const Color(0xFFD4A017);
      case FilingStatus.overdue:
        return const Color(0xFFC5392F);
      case FilingStatus.filed:
        return const Color(0xFF2E7D5B);
      case FilingStatus.acknowledged:
        return const Color(0xFF2E7D5B);
    }
  }
}
