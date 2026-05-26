import 'package:flutter/material.dart';

import '../../../../shared/models/compliance_model.dart';

/// Repository for compliance calendar data.
///
/// Provides mock compliance data for development and defines
/// the interface for future API integration.
class ComplianceRepository {
  /// Fetches all compliance items.
  Future<List<ComplianceModel>> getComplianceItems() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _mockComplianceItems;
  }

  /// Fetches a single compliance item by ID.
  Future<ComplianceModel?> getComplianceById(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      return _mockComplianceItems.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Fetches compliance items for a specific date.
  Future<List<ComplianceModel>> getComplianceForDate(DateTime date) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockComplianceItems.where((item) {
      if (item.expiryDate == null) return false;
      return item.expiryDate!.year == date.year &&
          item.expiryDate!.month == date.month &&
          item.expiryDate!.day == date.day;
    }).toList();
  }

  /// Fetches compliance items filtered by category.
  Future<List<ComplianceModel>> getComplianceByCategory(
      ComplianceCategory category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockComplianceItems
        .where((item) => item.category == category)
        .toList();
  }

  /// Fetches compliance items filtered by status.
  Future<List<ComplianceModel>> getComplianceByStatus(
      ComplianceStatus status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockComplianceItems
        .where((item) => item.status == status)
        .toList();
  }

  /// Fetches overdue compliance items.
  Future<List<ComplianceModel>> getOverdueItems() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockComplianceItems.where((item) => item.isExpired).toList();
  }

  /// Fetches the most critical upcoming deadline.
  Future<ComplianceModel?> getCriticalDeadline() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final now = DateTime.now();
    final upcoming = _mockComplianceItems.where((item) {
      if (item.expiryDate == null) return false;
      final daysLeft = item.expiryDate!.difference(now).inDays;
      return daysLeft >= 0 && daysLeft <= 7 && item.status != ComplianceStatus.compliant;
    }).toList();
    if (upcoming.isEmpty) {
      // Return the first overdue item as critical
      final overdue = _mockComplianceItems.where((item) => item.isExpired).toList();
      return overdue.isEmpty ? null : overdue.first;
    }
    upcoming.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
    return upcoming.first;
  }

  /// Mock compliance items covering various types and statuses.
  static final List<ComplianceModel> _mockComplianceItems = [
    ComplianceModel(
      id: 'comp_001',
      title: 'GSTR-3B Return - October',
      description:
          'Monthly GST return filing for October 2024. Includes all B2B and B2C transactions.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.pending,
      authority: 'GST Portal',
      referenceNumber: 'GSTN/2024/10/3B',
      issueDate: DateTime.now().subtract(const Duration(days: 30)),
      expiryDate: DateTime.now().add(const Duration(days: 5)),
      renewalDate: DateTime.now().add(const Duration(days: 35)),
      priority: CompliancePriority.high,
      notes: 'Input tax credit reconciliation pending for 3 vendors.',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      checklistItems: [
        const ChecklistItem(
          id: 'cl_001',
          title: 'Reconcile purchase invoices',
          isCompleted: true,
        ),
        const ChecklistItem(
          id: 'cl_002',
          title: 'Verify output tax computation',
          isCompleted: true,
        ),
        const ChecklistItem(
          id: 'cl_003',
          title: 'Upload supporting documents',
          isCompleted: false,
        ),
        const ChecklistItem(
          id: 'cl_004',
          title: 'Submit return on portal',
          isCompleted: false,
        ),
      ],
    ),
    ComplianceModel(
      id: 'comp_002',
      title: 'TDS Return - Q2 (Form 24Q)',
      description:
          'Quarterly TDS return for salary payments. Period: July to September 2024.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.expired,
      authority: 'Income Tax Department',
      referenceNumber: 'TAN/DEL/Q2/2024',
      issueDate: DateTime.now().subtract(const Duration(days: 90)),
      expiryDate: DateTime.now().subtract(const Duration(days: 2)),
      priority: CompliancePriority.critical,
      notes: 'Overdue by 2 days. Late fee of INR 200/day applicable.',
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
      checklistItems: [
        const ChecklistItem(
          id: 'cl_005',
          title: 'Collect Form 16 data',
          isCompleted: true,
        ),
        const ChecklistItem(
          id: 'cl_006',
          title: 'Verify TDS deductions',
          isCompleted: true,
        ),
        const ChecklistItem(
          id: 'cl_007',
          title: 'Generate TDS certificate',
          isCompleted: false,
        ),
      ],
    ),
    ComplianceModel(
      id: 'comp_003',
      title: 'Annual ROC Filing (AOC-4)',
      description:
          'Annual filing of financial statements with Registrar of Companies for FY 2023-24.',
      category: ComplianceCategory.registration,
      status: ComplianceStatus.inProgress,
      authority: 'Ministry of Corporate Affairs',
      referenceNumber: 'CIN/U74999DL2020PTC123456',
      issueDate: DateTime.now().subtract(const Duration(days: 120)),
      expiryDate: DateTime.now().add(const Duration(days: 15)),
      priority: CompliancePriority.high,
      notes: 'Board resolution approved. Auditor sign-off pending.',
      createdAt: DateTime.now().subtract(const Duration(days: 150)),
      checklistItems: [
        const ChecklistItem(
          id: 'cl_008',
          title: 'Get audited financial statements',
          isCompleted: true,
        ),
        const ChecklistItem(
          id: 'cl_009',
          title: 'Board resolution for approval',
          isCompleted: true,
        ),
        const ChecklistItem(
          id: 'cl_010',
          title: 'Director DSC attestation',
          isCompleted: false,
        ),
        const ChecklistItem(
          id: 'cl_011',
          title: 'File on MCA portal',
          isCompleted: false,
        ),
      ],
    ),
    ComplianceModel(
      id: 'comp_004',
      title: 'Advance Tax - Q3 Installment',
      description:
          'Third installment of advance tax for FY 2024-25. Due by 15th December.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.pending,
      authority: 'Income Tax Department',
      referenceNumber: 'PAN/AXXXX1234X/AT/Q3',
      expiryDate: DateTime.now().add(const Duration(days: 25)),
      priority: CompliancePriority.medium,
      notes: 'Estimated liability: INR 2,50,000. Verify with CA.',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    ComplianceModel(
      id: 'comp_005',
      title: 'GST Annual Return (GSTR-9)',
      description:
          'Annual return summarizing all monthly/quarterly returns filed during FY 2023-24.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.pending,
      authority: 'GST Portal',
      referenceNumber: 'GSTN/2024/9/ANNUAL',
      expiryDate: DateTime.now().add(const Duration(days: 45)),
      priority: CompliancePriority.medium,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    ComplianceModel(
      id: 'comp_006',
      title: 'PF Monthly Contribution - October',
      description:
          'Monthly Provident Fund contribution for all employees for October 2024.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.compliant,
      authority: 'EPFO',
      referenceNumber: 'PF/DL/2024/10',
      issueDate: DateTime.now().subtract(const Duration(days: 10)),
      expiryDate: DateTime.now().subtract(const Duration(days: 5)),
      priority: CompliancePriority.medium,
      notes: 'Filed on time. Challan reference: ECR-2024-10-001.',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    ComplianceModel(
      id: 'comp_007',
      title: 'ESI Monthly Return - October',
      description:
          'Monthly ESI contribution return for eligible employees.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.compliant,
      authority: 'ESIC',
      referenceNumber: 'ESI/DL/2024/10',
      issueDate: DateTime.now().subtract(const Duration(days: 8)),
      expiryDate: DateTime.now().subtract(const Duration(days: 3)),
      priority: CompliancePriority.low,
      notes: 'All contributions deposited successfully.',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    ComplianceModel(
      id: 'comp_008',
      title: 'Shop & Establishment License Renewal',
      description:
          'Annual renewal of Shop & Establishment registration under Delhi Shops Act.',
      category: ComplianceCategory.license,
      status: ComplianceStatus.pending,
      authority: 'Delhi Labour Department',
      referenceNumber: 'S&E/DL/2024/5678',
      issueDate: DateTime(2023, 12, 1),
      expiryDate: DateTime.now().add(const Duration(days: 10)),
      renewalDate: DateTime.now().add(const Duration(days: 10)),
      priority: CompliancePriority.high,
      createdAt: DateTime(2023, 12, 1),
    ),
    ComplianceModel(
      id: 'comp_009',
      title: 'Trade License Renewal',
      description: 'Municipal trade license renewal for FY 2024-25.',
      category: ComplianceCategory.license,
      status: ComplianceStatus.compliant,
      authority: 'Municipal Corporation of Delhi',
      referenceNumber: 'TL/MCD/2024/9876',
      issueDate: DateTime(2024, 4, 1),
      expiryDate: DateTime(2025, 3, 31),
      priority: CompliancePriority.low,
      notes: 'Renewed until March 2025.',
      createdAt: DateTime(2024, 4, 1),
    ),
    ComplianceModel(
      id: 'comp_010',
      title: 'GSTR-1 Return - November',
      description:
          'Monthly outward supply return for November 2024. All sales invoices.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.pending,
      authority: 'GST Portal',
      referenceNumber: 'GSTN/2024/11/1',
      expiryDate: DateTime.now().add(const Duration(days: 20)),
      priority: CompliancePriority.medium,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    ComplianceModel(
      id: 'comp_011',
      title: 'Professional Tax - Q3',
      description:
          'Quarterly professional tax payment for employees in Delhi.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.compliant,
      authority: 'Delhi Government',
      referenceNumber: 'PT/DL/Q3/2024',
      issueDate: DateTime.now().subtract(const Duration(days: 15)),
      expiryDate: DateTime.now().subtract(const Duration(days: 10)),
      priority: CompliancePriority.low,
      notes: 'Paid on time for all 12 employees.',
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
    ComplianceModel(
      id: 'comp_012',
      title: 'Director KYC (DIR-3 KYC)',
      description:
          'Annual KYC update for all directors as mandated by MCA.',
      category: ComplianceCategory.registration,
      status: ComplianceStatus.compliant,
      authority: 'Ministry of Corporate Affairs',
      referenceNumber: 'DIR3/KYC/2024',
      issueDate: DateTime(2024, 9, 1),
      expiryDate: DateTime(2024, 9, 30),
      priority: CompliancePriority.medium,
      notes: 'Both directors completed KYC verification.',
      createdAt: DateTime(2024, 8, 1),
    ),
    ComplianceModel(
      id: 'comp_013',
      title: 'Fire Safety Certificate Renewal',
      description:
          'Annual fire safety NOC renewal for office premises.',
      category: ComplianceCategory.permit,
      status: ComplianceStatus.pending,
      authority: 'Delhi Fire Services',
      referenceNumber: 'FS/NOC/2024/4321',
      issueDate: DateTime(2023, 12, 15),
      expiryDate: DateTime.now().add(const Duration(days: 30)),
      priority: CompliancePriority.medium,
      createdAt: DateTime(2023, 12, 15),
    ),
    ComplianceModel(
      id: 'comp_014',
      title: 'TDS Return - Q2 (Form 26Q)',
      description:
          'Quarterly TDS return for non-salary payments. Period: July to September 2024.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.expired,
      authority: 'Income Tax Department',
      referenceNumber: 'TAN/DEL/26Q/Q2/2024',
      issueDate: DateTime.now().subtract(const Duration(days: 90)),
      expiryDate: DateTime.now().subtract(const Duration(days: 1)),
      priority: CompliancePriority.critical,
      notes: 'Covers vendor payments and rent TDS. File immediately.',
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
    ),
    ComplianceModel(
      id: 'comp_015',
      title: 'GSTR-3B Return - September',
      description:
          'Monthly GST return for September 2024. Filed successfully.',
      category: ComplianceCategory.tax,
      status: ComplianceStatus.compliant,
      authority: 'GST Portal',
      referenceNumber: 'GSTN/2024/09/3B',
      issueDate: DateTime.now().subtract(const Duration(days: 40)),
      expiryDate: DateTime.now().subtract(const Duration(days: 30)),
      priority: CompliancePriority.medium,
      notes: 'Filed on time. Tax paid: INR 45,200.',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
    ),
    ComplianceModel(
      id: 'comp_016',
      title: 'Pollution Control Board Certificate',
      description:
          'Consent to operate certificate from DPCC for office operations.',
      category: ComplianceCategory.environmental,
      status: ComplianceStatus.pending,
      authority: 'Delhi Pollution Control Committee',
      referenceNumber: 'DPCC/CTO/2024/7890',
      issueDate: DateTime(2024, 1, 1),
      expiryDate: DateTime.now().add(const Duration(days: 60)),
      priority: CompliancePriority.low,
      createdAt: DateTime(2024, 1, 1),
    ),
  ];
}
