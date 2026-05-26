import '../../../../shared/models/service_model.dart';

/// Repository for service marketplace data.
///
/// Provides mock data for 10+ services covering registration,
/// tax, compliance, IP, and licenses categories.
class ServiceRepository {
  /// Fetches all available services.
  Future<List<ServiceModel>> getServices() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _mockServices;
  }

  /// Fetches a single service by ID.
  Future<ServiceModel?> getServiceById(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    try {
      return _mockServices.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Fetches services by category.
  Future<List<ServiceModel>> getServicesByCategory(
      ServiceCategory category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockServices
        .where((s) => s.category == category)
        .toList();
  }

  /// Fetches popular services.
  Future<List<ServiceModel>> getPopularServices() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockServices.where((s) => s.isPopular).toList();
  }

  /// Searches services by name or description.
  Future<List<ServiceModel>> searchServices(String query) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final lowerQuery = query.toLowerCase();
    return _mockServices
        .where((s) =>
            s.name.toLowerCase().contains(lowerQuery) ||
            s.description.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Mock services data covering all required categories.
  static final List<ServiceModel> _mockServices = [
    ServiceModel(
      id: 'svc_pvt_ltd',
      name: 'Private Limited Company Registration',
      description:
          'Complete Pvt Ltd company incorporation with ROC, PAN, TAN, and all statutory registrations. Includes DIN for directors, digital signature certificates, and MOA/AOA drafting.',
      category: ServiceCategory.companyRegistration,
      price: 14999,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 10,
      rating: 4.8,
      reviewCount: 342,
      isPopular: true,
      features: [
        'Company Name Approval',
        'DIN for 2 Directors',
        'Digital Signature Certificate',
        'MOA & AOA Drafting',
        'Certificate of Incorporation',
        'PAN & TAN Registration',
        'Bank Account Opening Support',
      ],
      requirements: [
        'Aadhaar & PAN of Directors',
        'Address Proof of Directors',
        'Registered Office Address Proof',
        'Passport Size Photos',
        'NOC from Property Owner',
      ],
      deliverables: [
        'Certificate of Incorporation',
        'Company PAN Card',
        'Company TAN',
        'Digital Signatures',
        'MOA & AOA',
      ],
      provider: 'Pesha Legal',
      createdAt: DateTime(2024, 1, 1),
    ),
    ServiceModel(
      id: 'svc_gst',
      name: 'GST Registration',
      description:
          'Quick GST registration for businesses with turnover above threshold. Complete assistance with application filing, document verification, and GSTIN allocation.',
      category: ServiceCategory.taxCompliance,
      price: 2499,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 5,
      rating: 4.7,
      reviewCount: 856,
      isPopular: true,
      features: [
        'Application Preparation',
        'Document Verification',
        'ARN Generation',
        'GSTIN Allocation',
        'Post-Registration Support',
        'GST Software Setup',
      ],
      requirements: [
        'PAN Card of Business',
        'Aadhaar of Proprietor/Partners',
        'Business Address Proof',
        'Bank Account Statement',
        'Constitution Document',
      ],
      deliverables: [
        'GSTIN Certificate',
        'Login Credentials',
        'Filing Calendar',
      ],
      provider: 'Pesha Tax',
      createdAt: DateTime(2024, 1, 1),
    ),
    ServiceModel(
      id: 'svc_trademark',
      name: 'Trademark Registration',
      description:
          'Protect your brand identity with trademark registration. Includes comprehensive search, application filing, and response handling throughout the registration process.',
      category: ServiceCategory.legalServices,
      price: 7999,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 3,
      rating: 4.6,
      reviewCount: 234,
      isPopular: true,
      features: [
        'Trademark Search & Analysis',
        'Class Identification',
        'Application Drafting',
        'Filing with Registry',
        'Objection Handling',
        'Registration Certificate',
      ],
      requirements: [
        'Brand Name / Logo',
        'Business Description',
        'Applicant ID Proof',
        'Business Registration Proof',
        'Power of Attorney',
      ],
      deliverables: [
        'TM Application Receipt',
        'Trademark Certificate',
        'Registration Report',
      ],
      provider: 'Pesha IP',
      createdAt: DateTime(2024, 2, 1),
    ),
    ServiceModel(
      id: 'svc_iec',
      name: 'Import Export Code (IEC)',
      description:
          'IEC registration for businesses looking to import or export goods and services. Mandatory for all import-export transactions.',
      category: ServiceCategory.licenses,
      price: 3499,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 4,
      rating: 4.5,
      reviewCount: 167,
      isPopular: false,
      features: [
        'IEC Application Filing',
        'DGFT Portal Registration',
        'IEC Certificate',
        'AD Code Registration',
        'RCMC Guidance',
      ],
      requirements: [
        'PAN Card',
        'Aadhaar Card',
        'Bank Certificate/Cancelled Cheque',
        'Business Address Proof',
        'Constitution Document',
      ],
      deliverables: [
        'IEC Certificate',
        'DGFT Login Credentials',
      ],
      provider: 'Pesha Trade',
      createdAt: DateTime(2024, 2, 1),
    ),
    ServiceModel(
      id: 'svc_fssai',
      name: 'FSSAI License',
      description:
          'Food safety license/registration for food businesses. Applicable for manufacturers, distributors, retailers, and food service operators.',
      category: ServiceCategory.licenses,
      price: 4999,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 15,
      rating: 4.4,
      reviewCount: 198,
      isPopular: false,
      features: [
        'License Category Assessment',
        'Application Preparation',
        'Document Review',
        'Online Filing',
        'Inspection Coordination',
        'License Certificate',
      ],
      requirements: [
        'Photo ID of FBO',
        'Business Constitution Proof',
        'Address Proof of Premises',
        'Food Safety Plan',
        'NOC from Municipality',
        'Water Test Report',
      ],
      deliverables: [
        'FSSAI License/Registration',
        'FBO Login Credentials',
        'Compliance Calendar',
      ],
      provider: 'Pesha Food Compliance',
      createdAt: DateTime(2024, 3, 1),
    ),
    ServiceModel(
      id: 'svc_startup_india',
      name: 'Startup India Registration',
      description:
          'DPIIT recognition for startups under Startup India scheme. Get tax exemptions, easier compliance, IPR benefits, and access to government tenders.',
      category: ServiceCategory.companyRegistration,
      price: 5999,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 7,
      rating: 4.7,
      reviewCount: 289,
      isPopular: true,
      features: [
        'Eligibility Assessment',
        'Application Preparation',
        'DPIIT Recognition',
        'Tax Exemption (80IAC)',
        'Angel Tax Exemption',
        'Self-Certification Compliance',
        'Fund Access Guidance',
      ],
      requirements: [
        'Company Registration Certificate',
        'PAN Card',
        'Innovation Description',
        'Pitch Deck / Business Plan',
        'Recommendation Letter / Patent',
      ],
      deliverables: [
        'DPIIT Recognition Certificate',
        'Startup India Portal Access',
        'Benefits Guide',
      ],
      provider: 'Pesha Startup',
      createdAt: DateTime(2024, 3, 1),
    ),
    ServiceModel(
      id: 'svc_tax_filing',
      name: 'Income Tax Return Filing',
      description:
          'Professional ITR filing for businesses and individuals. Includes tax computation, deduction optimization, and e-filing with acknowledgment.',
      category: ServiceCategory.taxCompliance,
      price: 1999,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 3,
      rating: 4.8,
      reviewCount: 1205,
      isPopular: true,
      features: [
        'Tax Computation',
        'Deduction Optimization',
        'Form Selection',
        'E-Filing',
        'E-Verification',
        'Acknowledgment Receipt',
        'Revision Support',
      ],
      requirements: [
        'Form 16 / Salary Slips',
        'Bank Statements',
        'Investment Proofs',
        'PAN Card',
        'Previous Year ITR',
      ],
      deliverables: [
        'ITR Filing Acknowledgment',
        'Tax Computation Sheet',
        'E-Verification Confirmation',
      ],
      provider: 'Pesha Tax',
      createdAt: DateTime(2024, 1, 1),
    ),
    ServiceModel(
      id: 'svc_virtual_cfo',
      name: 'Virtual CFO Services',
      description:
          'On-demand CFO services for growing businesses. Get strategic financial advice, MIS reporting, fundraising support, and compliance management.',
      category: ServiceCategory.accounting,
      price: 15000,
      currency: 'INR',
      pricingType: PricingType.monthly,
      rating: 4.9,
      reviewCount: 87,
      isPopular: false,
      features: [
        'Monthly MIS Reports',
        'Cash Flow Management',
        'Budgeting & Forecasting',
        'Fundraising Support',
        'Board Meeting Preparation',
        'Compliance Calendar Management',
        'Investor Communication',
        'Financial Strategy',
      ],
      requirements: [
        'Access to Accounting Software',
        'Bank Statements',
        'Historical Financial Data',
        'Business Plan',
      ],
      deliverables: [
        'Monthly Financial Reports',
        'Cash Flow Projections',
        'Budget vs Actual Analysis',
        'Strategic Recommendations',
      ],
      provider: 'Pesha Finance',
      createdAt: DateTime(2024, 4, 1),
    ),
    ServiceModel(
      id: 'svc_annual_compliance',
      name: 'Annual Compliance Package',
      description:
          'Complete annual compliance management for Private Limited companies. Covers all mandatory ROC filings, board meetings, and statutory registers.',
      category: ServiceCategory.companyRegistration,
      price: 12999,
      currency: 'INR',
      pricingType: PricingType.annual,
      rating: 4.6,
      reviewCount: 156,
      isPopular: false,
      features: [
        'Annual Return (MGT-7)',
        'Financial Statements (AOC-4)',
        'Director KYC (DIR-3)',
        'Board Meeting Minutes',
        'Statutory Registers',
        'Compliance Calendar',
        'Advisory Support',
      ],
      requirements: [
        'Company Incorporation Docs',
        'Audited Financial Statements',
        'Board Resolutions',
        'Director Details',
      ],
      deliverables: [
        'Filed Annual Returns',
        'Board Meeting Minutes',
        'Updated Registers',
        'Compliance Certificate',
      ],
      provider: 'Pesha Corporate',
      createdAt: DateTime(2024, 1, 1),
    ),
    ServiceModel(
      id: 'svc_llp',
      name: 'LLP Registration',
      description:
          'Limited Liability Partnership incorporation with MCA. Ideal for professional services firms and small businesses seeking limited liability.',
      category: ServiceCategory.companyRegistration,
      price: 9999,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 12,
      rating: 4.5,
      reviewCount: 178,
      isPopular: false,
      features: [
        'Name Reservation',
        'DPIN for Partners',
        'Digital Signature Certificate',
        'LLP Agreement Drafting',
        'Filing with ROC',
        'PAN & TAN Registration',
      ],
      requirements: [
        'Partner Aadhaar & PAN',
        'Address Proof of Partners',
        'Registered Office Proof',
        'LLP Agreement Draft',
        'NOC from Landlord',
      ],
      deliverables: [
        'Certificate of Incorporation',
        'LLP Agreement',
        'PAN Card',
        'TAN Certificate',
      ],
      provider: 'Pesha Legal',
      createdAt: DateTime(2024, 2, 1),
    ),
    ServiceModel(
      id: 'svc_msme',
      name: 'MSME/Udyam Registration',
      description:
          'Free MSME registration under Udyam portal for micro, small, and medium enterprises. Unlock government schemes, credit guarantees, and procurement benefits.',
      category: ServiceCategory.companyRegistration,
      price: 999,
      currency: 'INR',
      pricingType: PricingType.fixed,
      turnaroundDays: 2,
      rating: 4.8,
      reviewCount: 567,
      isPopular: true,
      features: [
        'Udyam Portal Registration',
        'Classification Assessment',
        'Online Filing',
        'Udyam Certificate',
        'Benefits Guidance',
      ],
      requirements: [
        'Aadhaar Card',
        'PAN Card',
        'Business Details',
        'Bank Account Details',
        'Previous Year Turnover',
      ],
      deliverables: [
        'Udyam Registration Certificate',
        'Udyam Number',
        'Benefits Guide',
      ],
      provider: 'Pesha MSME',
      createdAt: DateTime(2024, 1, 1),
    ),
  ];
}
