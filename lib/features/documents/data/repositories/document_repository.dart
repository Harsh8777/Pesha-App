import '../../../../shared/models/document_model.dart';

/// Repository for document vault data.
///
/// Provides mock document data for development and defines
/// the interface for future API integration.
class DocumentRepository {
  /// Fetches all documents.
  Future<List<DocumentModel>> getDocuments() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _mockDocuments;
  }

  /// Fetches a single document by ID.
  Future<DocumentModel?> getDocumentById(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      return _mockDocuments.firstWhere((doc) => doc.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Fetches documents by category.
  Future<List<DocumentModel>> getDocumentsByCategory(
      DocumentCategory category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockDocuments
        .where((doc) => doc.category == category)
        .toList();
  }

  /// Fetches documents expiring within the given number of days.
  Future<List<DocumentModel>> getExpiringDocuments(int withinDays) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();
    return _mockDocuments.where((doc) {
      if (doc.expiryDate == null) return false;
      final daysUntilExpiry = doc.expiryDate!.difference(now).inDays;
      return daysUntilExpiry >= 0 && daysUntilExpiry <= withinDays;
    }).toList();
  }

  /// Searches documents by query string.
  Future<List<DocumentModel>> searchDocuments(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final lowerQuery = query.toLowerCase();
    return _mockDocuments.where((doc) {
      return doc.name.toLowerCase().contains(lowerQuery) ||
          doc.fileName.toLowerCase().contains(lowerQuery) ||
          doc.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
          (doc.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  /// Simulates uploading a document.
  Future<DocumentModel> uploadDocument({
    required String name,
    required String fileName,
    required String fileType,
    required int fileSize,
    required DocumentCategory category,
    List<String> tags = const [],
    String? description,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1500));
    final doc = DocumentModel(
      id: 'doc_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      fileName: fileName,
      fileType: fileType,
      fileSize: fileSize,
      category: category,
      status: DocumentStatus.uploaded,
      description: description,
      tags: tags,
      createdAt: DateTime.now(),
    );
    _mockDocuments.add(doc);
    return doc;
  }

  /// Simulates deleting a document.
  Future<void> deleteDocument(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockDocuments.removeWhere((doc) => doc.id == id);
  }

  /// Mock documents covering various categories and states.
  static final List<DocumentModel> _mockDocuments = [
    DocumentModel(
      id: 'doc_001',
      name: 'GST Registration Certificate',
      fileName: 'gst_registration_cert.pdf',
      fileType: 'application/pdf',
      fileSize: 245760,
      category: DocumentCategory.certificate,
      status: DocumentStatus.verified,
      description: 'GST Registration Certificate for FY 2024-25',
      tags: ['gst', 'registration', 'mandatory'],
      expiryDate: DateTime.now().add(const Duration(days: 365)),
      createdAt: DateTime.now().subtract(const Duration(days: 180)),
      updatedAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    DocumentModel(
      id: 'doc_002',
      name: 'PAN Card',
      fileName: 'company_pan_card.pdf',
      fileType: 'application/pdf',
      fileSize: 102400,
      category: DocumentCategory.identification,
      status: DocumentStatus.verified,
      description: 'Company PAN card - AXXXX1234X',
      tags: ['pan', 'identity', 'permanent'],
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
    ),
    DocumentModel(
      id: 'doc_003',
      name: 'Trade License 2024',
      fileName: 'trade_license_2024.pdf',
      fileType: 'application/pdf',
      fileSize: 512000,
      category: DocumentCategory.license,
      status: DocumentStatus.verified,
      description: 'Municipal trade license for FY 2024-25',
      tags: ['license', 'municipal', 'annual'],
      expiryDate: DateTime.now().add(const Duration(days: 120)),
      createdAt: DateTime.now().subtract(const Duration(days: 200)),
    ),
    DocumentModel(
      id: 'doc_004',
      name: 'Income Tax Return AY2024',
      fileName: 'itr_ay2024_v2.pdf',
      fileType: 'application/pdf',
      fileSize: 1048576,
      category: DocumentCategory.taxDocument,
      status: DocumentStatus.verified,
      description: 'Income Tax Return for Assessment Year 2024-25',
      tags: ['itr', 'income-tax', 'annual'],
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    ),
    DocumentModel(
      id: 'doc_005',
      name: 'Fire Safety Certificate',
      fileName: 'fire_safety_noc.pdf',
      fileType: 'application/pdf',
      fileSize: 358400,
      category: DocumentCategory.certificate,
      status: DocumentStatus.verified,
      description: 'Fire safety NOC for office premises',
      tags: ['fire-safety', 'noc', 'office'],
      expiryDate: DateTime.now().add(const Duration(days: 15)),
      createdAt: DateTime.now().subtract(const Duration(days: 340)),
    ),
    DocumentModel(
      id: 'doc_006',
      name: 'Rent Agreement',
      fileName: 'rent_agreement_2024.pdf',
      fileType: 'application/pdf',
      fileSize: 2097152,
      category: DocumentCategory.contract,
      status: DocumentStatus.verified,
      description: 'Office rent agreement with landlord',
      tags: ['rent', 'agreement', 'office', 'legal'],
      expiryDate: DateTime.now().add(const Duration(days: 22)),
      createdAt: DateTime.now().subtract(const Duration(days: 300)),
    ),
    DocumentModel(
      id: 'doc_007',
      name: 'Director ID Proof',
      fileName: 'director_aadhaar.jpg',
      fileType: 'image/jpeg',
      fileSize: 819200,
      category: DocumentCategory.identification,
      status: DocumentStatus.verified,
      description: 'Aadhaar card of Director - Rajesh Kumar',
      tags: ['aadhaar', 'director', 'identity'],
      createdAt: DateTime.now().subtract(const Duration(days: 400)),
    ),
    DocumentModel(
      id: 'doc_008',
      name: 'MSME Certificate',
      fileName: 'msme_udyam_registration.pdf',
      fileType: 'application/pdf',
      fileSize: 153600,
      category: DocumentCategory.certificate,
      status: DocumentStatus.verified,
      description: 'Udyam Registration Certificate - MSME',
      tags: ['msme', 'udyam', 'registration'],
      createdAt: DateTime.now().subtract(const Duration(days: 250)),
    ),
    DocumentModel(
      id: 'doc_009',
      name: 'Bank Statement - Oct 2024',
      fileName: 'bank_statement_oct_2024.pdf',
      fileType: 'application/pdf',
      fileSize: 409600,
      category: DocumentCategory.financial,
      status: DocumentStatus.uploaded,
      description: 'Current account statement for October 2024',
      tags: ['bank', 'statement', 'monthly'],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    DocumentModel(
      id: 'doc_010',
      name: 'GST Return GSTR-3B Sep',
      fileName: 'gstr3b_sep_2024.pdf',
      fileType: 'application/pdf',
      fileSize: 204800,
      category: DocumentCategory.taxDocument,
      status: DocumentStatus.verified,
      description: 'GSTR-3B filed return for September 2024',
      tags: ['gst', 'gstr-3b', 'monthly', 'return'],
      createdAt: DateTime.now().subtract(const Duration(days: 35)),
    ),
    DocumentModel(
      id: 'doc_011',
      name: 'Shop & Establishment License',
      fileName: 'shop_establishment_license.pdf',
      fileType: 'application/pdf',
      fileSize: 307200,
      category: DocumentCategory.license,
      status: DocumentStatus.verified,
      description: 'Shop & Establishment registration under Delhi Shops Act',
      tags: ['shop', 'establishment', 'license'],
      expiryDate: DateTime.now().add(const Duration(days: 8)),
      createdAt: DateTime.now().subtract(const Duration(days: 350)),
    ),
    DocumentModel(
      id: 'doc_012',
      name: 'Certificate of Incorporation',
      fileName: 'coi_mca.pdf',
      fileType: 'application/pdf',
      fileSize: 184320,
      category: DocumentCategory.certificate,
      status: DocumentStatus.verified,
      description: 'Certificate of Incorporation issued by MCA',
      tags: ['incorporation', 'mca', 'permanent', 'company'],
      createdAt: DateTime.now().subtract(const Duration(days: 730)),
    ),
    DocumentModel(
      id: 'doc_013',
      name: 'TDS Certificate 16A',
      fileName: 'form_16a_q2_2024.pdf',
      fileType: 'application/pdf',
      fileSize: 133120,
      category: DocumentCategory.taxDocument,
      status: DocumentStatus.processing,
      description: 'Form 16A - TDS Certificate for Q2 2024',
      tags: ['tds', 'form-16a', 'quarterly'],
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    DocumentModel(
      id: 'doc_014',
      name: 'Office Insurance Policy',
      fileName: 'office_insurance_policy.pdf',
      fileType: 'application/pdf',
      fileSize: 716800,
      category: DocumentCategory.contract,
      status: DocumentStatus.verified,
      description: 'Commercial property insurance policy document',
      tags: ['insurance', 'office', 'policy'],
      expiryDate: DateTime.now().add(const Duration(days: 180)),
      createdAt: DateTime.now().subtract(const Duration(days: 185)),
    ),
  ];
}
