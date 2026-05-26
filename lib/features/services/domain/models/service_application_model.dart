/// Service application state model for multi-step application flow.
///
/// Tracks the current step, form data, document upload status,
/// and overall application progress.
class ServiceApplicationModel {
  const ServiceApplicationModel({
    required this.serviceId,
    required this.serviceName,
    this.currentStep = ApplicationStep.details,
    this.businessName = '',
    this.contactPerson = '',
    this.email = '',
    this.phone = '',
    this.additionalNotes = '',
    this.selectedTier = ServiceTier.standard,
    this.documents = const [],
    this.isSubmitting = false,
    this.isSubmitted = false,
  });

  /// ID of the service being applied for.
  final String serviceId;

  /// Name of the service.
  final String serviceName;

  /// Current step in the application flow.
  final ApplicationStep currentStep;

  /// Business name from form.
  final String businessName;

  /// Contact person name.
  final String contactPerson;

  /// Contact email.
  final String email;

  /// Contact phone.
  final String phone;

  /// Additional notes or requirements.
  final String additionalNotes;

  /// Selected pricing tier.
  final ServiceTier selectedTier;

  /// List of uploaded/pending documents.
  final List<DocumentUpload> documents;

  /// Whether the application is currently being submitted.
  final bool isSubmitting;

  /// Whether the application has been submitted successfully.
  final bool isSubmitted;

  /// Current step index (0-based).
  int get stepIndex => currentStep.index;

  /// Total number of steps.
  int get totalSteps => ApplicationStep.values.length;

  /// Progress as a fraction (0.0 to 1.0).
  double get progress => (stepIndex + 1) / totalSteps;

  /// Whether all required documents are uploaded.
  bool get allDocumentsUploaded =>
      documents.isNotEmpty &&
      documents.every((doc) =>
          doc.status == UploadStatus.uploaded ||
          doc.status == UploadStatus.verified);

  /// Whether the details step is valid.
  bool get isDetailsValid =>
      businessName.isNotEmpty &&
      contactPerson.isNotEmpty &&
      email.isNotEmpty &&
      phone.isNotEmpty;

  /// Creates a copy with the given fields overridden.
  ServiceApplicationModel copyWith({
    String? serviceId,
    String? serviceName,
    ApplicationStep? currentStep,
    String? businessName,
    String? contactPerson,
    String? email,
    String? phone,
    String? additionalNotes,
    ServiceTier? selectedTier,
    List<DocumentUpload>? documents,
    bool? isSubmitting,
    bool? isSubmitted,
  }) {
    return ServiceApplicationModel(
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      currentStep: currentStep ?? this.currentStep,
      businessName: businessName ?? this.businessName,
      contactPerson: contactPerson ?? this.contactPerson,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      selectedTier: selectedTier ?? this.selectedTier,
      documents: documents ?? this.documents,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }
}

/// Steps in the service application flow.
enum ApplicationStep {
  details,
  documents,
  review,
  submit,
}

/// Service pricing tiers.
enum ServiceTier {
  basic,
  standard,
  premium,
}

/// Document upload model for tracking upload status.
class DocumentUpload {
  const DocumentUpload({
    required this.id,
    required this.name,
    required this.description,
    this.isRequired = true,
    this.status = UploadStatus.pending,
    this.fileName,
    this.fileSize,
    this.uploadedAt,
  });

  /// Unique document ID.
  final String id;

  /// Document type name.
  final String name;

  /// Description of what document is needed.
  final String description;

  /// Whether this document is required.
  final bool isRequired;

  /// Upload status.
  final UploadStatus status;

  /// Uploaded file name.
  final String? fileName;

  /// File size in bytes.
  final int? fileSize;

  /// Upload timestamp.
  final DateTime? uploadedAt;

  DocumentUpload copyWith({
    String? id,
    String? name,
    String? description,
    bool? isRequired,
    UploadStatus? status,
    String? fileName,
    int? fileSize,
    DateTime? uploadedAt,
  }) {
    return DocumentUpload(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isRequired: isRequired ?? this.isRequired,
      status: status ?? this.status,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }
}

/// Upload status for documents.
enum UploadStatus {
  pending,
  uploading,
  uploaded,
  verified,
  rejected,
}

/// Application progress status for tracking.
enum ApplicationProgressStatus {
  applied,
  inReview,
  processing,
  completed,
}
