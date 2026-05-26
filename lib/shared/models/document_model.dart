/// Document data model for the Pesha application.
///
/// Represents a document uploaded by users for compliance
/// purposes, including metadata about the file and its status.
class DocumentModel {
  const DocumentModel({
    required this.id,
    required this.name,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.category,
    required this.status,
    this.description,
    this.fileUrl,
    this.thumbnailUrl,
    this.uploadedBy,
    this.complianceItemId,
    this.tags = const [],
    this.version = 1,
    this.isArchived = false,
    this.expiryDate,
    required this.createdAt,
    this.updatedAt,
  });

  /// Unique document identifier.
  final String id;

  /// Display name for the document.
  final String name;

  /// Original file name.
  final String fileName;

  /// File MIME type or extension.
  final String fileType;

  /// File size in bytes.
  final int fileSize;

  /// Document category.
  final DocumentCategory category;

  /// Document processing/review status.
  final DocumentStatus status;

  /// Optional description.
  final String? description;

  /// URL to access the file.
  final String? fileUrl;

  /// URL to a thumbnail preview.
  final String? thumbnailUrl;

  /// ID of the user who uploaded the document.
  final String? uploadedBy;

  /// Associated compliance item ID.
  final String? complianceItemId;

  /// Tags for searchability.
  final List<String> tags;

  /// Document version number.
  final int version;

  /// Whether the document is archived.
  final bool isArchived;

  /// Document expiry date (if applicable).
  final DateTime? expiryDate;

  /// Upload timestamp.
  final DateTime createdAt;

  /// Last update timestamp.
  final DateTime? updatedAt;

  /// Human-readable file size string.
  String get formattedFileSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// File extension from file name.
  String get extension {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last.toUpperCase() : '';
  }

  /// Whether the document has expired.
  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  /// Creates a copy with the given fields overridden.
  DocumentModel copyWith({
    String? id,
    String? name,
    String? fileName,
    String? fileType,
    int? fileSize,
    DocumentCategory? category,
    DocumentStatus? status,
    String? description,
    String? fileUrl,
    String? thumbnailUrl,
    String? uploadedBy,
    String? complianceItemId,
    List<String>? tags,
    int? version,
    bool? isArchived,
    DateTime? expiryDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      category: category ?? this.category,
      status: status ?? this.status,
      description: description ?? this.description,
      fileUrl: fileUrl ?? this.fileUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      complianceItemId: complianceItemId ?? this.complianceItemId,
      tags: tags ?? this.tags,
      version: version ?? this.version,
      isArchived: isArchived ?? this.isArchived,
      expiryDate: expiryDate ?? this.expiryDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Creates a DocumentModel from a JSON map.
  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    return DocumentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      fileName: json['file_name'] as String,
      fileType: json['file_type'] as String,
      fileSize: json['file_size'] as int,
      category: DocumentCategory.fromString(json['category'] as String),
      status: DocumentStatus.fromString(json['status'] as String),
      description: json['description'] as String?,
      fileUrl: json['file_url'] as String?,
      thumbnailUrl: json['thumbnail_url'] as String?,
      uploadedBy: json['uploaded_by'] as String?,
      complianceItemId: json['compliance_item_id'] as String?,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      version: json['version'] as int? ?? 1,
      isArchived: json['is_archived'] as bool? ?? false,
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : null,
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
      'name': name,
      'file_name': fileName,
      'file_type': fileType,
      'file_size': fileSize,
      'category': category.value,
      'status': status.value,
      'description': description,
      'file_url': fileUrl,
      'thumbnail_url': thumbnailUrl,
      'uploaded_by': uploadedBy,
      'compliance_item_id': complianceItemId,
      'tags': tags,
      'version': version,
      'is_archived': isArchived,
      'expiry_date': expiryDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

/// Document category enumeration.
enum DocumentCategory {
  license('license'),
  permit('permit'),
  certificate('certificate'),
  taxDocument('tax_document'),
  contract('contract'),
  report('report'),
  identification('identification'),
  financial('financial'),
  correspondence('correspondence'),
  other('other');

  const DocumentCategory(this.value);
  final String value;

  static DocumentCategory fromString(String value) {
    return DocumentCategory.values.firstWhere(
      (c) => c.value == value,
      orElse: () => DocumentCategory.other,
    );
  }

  String get label {
    switch (this) {
      case DocumentCategory.license:
        return 'License';
      case DocumentCategory.permit:
        return 'Permit';
      case DocumentCategory.certificate:
        return 'Certificate';
      case DocumentCategory.taxDocument:
        return 'Tax Document';
      case DocumentCategory.contract:
        return 'Contract';
      case DocumentCategory.report:
        return 'Report';
      case DocumentCategory.identification:
        return 'Identification';
      case DocumentCategory.financial:
        return 'Financial';
      case DocumentCategory.correspondence:
        return 'Correspondence';
      case DocumentCategory.other:
        return 'Other';
    }
  }
}

/// Document status enumeration.
enum DocumentStatus {
  uploaded('uploaded'),
  processing('processing'),
  verified('verified'),
  rejected('rejected'),
  expired('expired'),
  archived('archived');

  const DocumentStatus(this.value);
  final String value;

  static DocumentStatus fromString(String value) {
    return DocumentStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => DocumentStatus.uploaded,
    );
  }

  String get label {
    switch (this) {
      case DocumentStatus.uploaded:
        return 'Uploaded';
      case DocumentStatus.processing:
        return 'Processing';
      case DocumentStatus.verified:
        return 'Verified';
      case DocumentStatus.rejected:
        return 'Rejected';
      case DocumentStatus.expired:
        return 'Expired';
      case DocumentStatus.archived:
        return 'Archived';
    }
  }
}
