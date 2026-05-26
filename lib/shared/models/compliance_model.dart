/// Compliance item data model for the Pesha application.
///
/// Represents a compliance requirement, permit, license, or
/// regulatory obligation that a business must maintain.
class ComplianceModel {
  const ComplianceModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    this.authority,
    this.referenceNumber,
    this.issueDate,
    this.expiryDate,
    this.renewalDate,
    this.documentIds = const [],
    this.checklistItems = const [],
    this.priority = CompliancePriority.medium,
    this.assignedTo,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  /// Unique compliance item identifier.
  final String id;

  /// Title of the compliance requirement.
  final String title;

  /// Detailed description.
  final String description;

  /// Category of the compliance item.
  final ComplianceCategory category;

  /// Current compliance status.
  final ComplianceStatus status;

  /// Issuing or regulatory authority.
  final String? authority;

  /// Reference or registration number.
  final String? referenceNumber;

  /// Date when the license/permit was issued.
  final DateTime? issueDate;

  /// Expiry date of the license/permit.
  final DateTime? expiryDate;

  /// Next renewal date.
  final DateTime? renewalDate;

  /// IDs of associated documents.
  final List<String> documentIds;

  /// Checklist items for this compliance requirement.
  final List<ChecklistItem> checklistItems;

  /// Priority level of this item.
  final CompliancePriority priority;

  /// User ID of the person assigned to this item.
  final String? assignedTo;

  /// Additional notes.
  final String? notes;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  /// Whether this item is expired.
  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  /// Whether this item is expiring soon (within 30 days).
  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final daysUntilExpiry = expiryDate!.difference(DateTime.now()).inDays;
    return daysUntilExpiry > 0 && daysUntilExpiry <= 30;
  }

  /// Days remaining until expiry.
  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  /// Checklist completion percentage (0.0 to 1.0).
  double get checklistProgress {
    if (checklistItems.isEmpty) return 0.0;
    final completed = checklistItems.where((item) => item.isCompleted).length;
    return completed / checklistItems.length;
  }

  /// Creates a copy with the given fields overridden.
  ComplianceModel copyWith({
    String? id,
    String? title,
    String? description,
    ComplianceCategory? category,
    ComplianceStatus? status,
    String? authority,
    String? referenceNumber,
    DateTime? issueDate,
    DateTime? expiryDate,
    DateTime? renewalDate,
    List<String>? documentIds,
    List<ChecklistItem>? checklistItems,
    CompliancePriority? priority,
    String? assignedTo,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ComplianceModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      status: status ?? this.status,
      authority: authority ?? this.authority,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      renewalDate: renewalDate ?? this.renewalDate,
      documentIds: documentIds ?? this.documentIds,
      checklistItems: checklistItems ?? this.checklistItems,
      priority: priority ?? this.priority,
      assignedTo: assignedTo ?? this.assignedTo,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Creates a ComplianceModel from a JSON map.
  factory ComplianceModel.fromJson(Map<String, dynamic> json) {
    return ComplianceModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: ComplianceCategory.fromString(json['category'] as String),
      status: ComplianceStatus.fromString(json['status'] as String),
      authority: json['authority'] as String?,
      referenceNumber: json['reference_number'] as String?,
      issueDate: json['issue_date'] != null
          ? DateTime.parse(json['issue_date'] as String)
          : null,
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : null,
      renewalDate: json['renewal_date'] != null
          ? DateTime.parse(json['renewal_date'] as String)
          : null,
      documentIds: (json['document_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      checklistItems: (json['checklist_items'] as List<dynamic>?)
              ?.map((e) => ChecklistItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      priority: CompliancePriority.fromString(
          json['priority'] as String? ?? 'medium'),
      assignedTo: json['assigned_to'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Converts the model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.value,
      'status': status.value,
      'authority': authority,
      'reference_number': referenceNumber,
      'issue_date': issueDate?.toIso8601String(),
      'expiry_date': expiryDate?.toIso8601String(),
      'renewal_date': renewalDate?.toIso8601String(),
      'document_ids': documentIds,
      'checklist_items': checklistItems.map((e) => e.toJson()).toList(),
      'priority': priority.value,
      'assigned_to': assignedTo,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

/// Checklist item within a compliance requirement.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.completedAt,
    this.completedBy,
  });

  final String id;
  final String title;
  final String? description;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? completedBy;

  ChecklistItem copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? completedAt,
    String? completedBy,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      completedBy: completedBy ?? this.completedBy,
    );
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      completedBy: json['completed_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'is_completed': isCompleted,
      'completed_at': completedAt?.toIso8601String(),
      'completed_by': completedBy,
    };
  }
}

/// Compliance status enumeration.
enum ComplianceStatus {
  compliant('compliant'),
  pending('pending'),
  expired('expired'),
  nonCompliant('non_compliant'),
  inProgress('in_progress'),
  notApplicable('not_applicable');

  const ComplianceStatus(this.value);
  final String value;

  static ComplianceStatus fromString(String value) {
    return ComplianceStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => ComplianceStatus.pending,
    );
  }

  String get label {
    switch (this) {
      case ComplianceStatus.compliant:
        return 'Compliant';
      case ComplianceStatus.pending:
        return 'Pending';
      case ComplianceStatus.expired:
        return 'Expired';
      case ComplianceStatus.nonCompliant:
        return 'Non-Compliant';
      case ComplianceStatus.inProgress:
        return 'In Progress';
      case ComplianceStatus.notApplicable:
        return 'Not Applicable';
    }
  }
}

/// Compliance category enumeration.
enum ComplianceCategory {
  license('license'),
  permit('permit'),
  tax('tax'),
  registration('registration'),
  insurance('insurance'),
  certification('certification'),
  healthSafety('health_safety'),
  environmental('environmental'),
  other('other');

  const ComplianceCategory(this.value);
  final String value;

  static ComplianceCategory fromString(String value) {
    return ComplianceCategory.values.firstWhere(
      (c) => c.value == value,
      orElse: () => ComplianceCategory.other,
    );
  }

  String get label {
    switch (this) {
      case ComplianceCategory.license:
        return 'License';
      case ComplianceCategory.permit:
        return 'Permit';
      case ComplianceCategory.tax:
        return 'Tax';
      case ComplianceCategory.registration:
        return 'Registration';
      case ComplianceCategory.insurance:
        return 'Insurance';
      case ComplianceCategory.certification:
        return 'Certification';
      case ComplianceCategory.healthSafety:
        return 'Health & Safety';
      case ComplianceCategory.environmental:
        return 'Environmental';
      case ComplianceCategory.other:
        return 'Other';
    }
  }
}

/// Compliance priority enumeration.
enum CompliancePriority {
  low('low'),
  medium('medium'),
  high('high'),
  critical('critical');

  const CompliancePriority(this.value);
  final String value;

  static CompliancePriority fromString(String value) {
    return CompliancePriority.values.firstWhere(
      (p) => p.value == value,
      orElse: () => CompliancePriority.medium,
    );
  }

  String get label {
    switch (this) {
      case CompliancePriority.low:
        return 'Low';
      case CompliancePriority.medium:
        return 'Medium';
      case CompliancePriority.high:
        return 'High';
      case CompliancePriority.critical:
        return 'Critical';
    }
  }
}
