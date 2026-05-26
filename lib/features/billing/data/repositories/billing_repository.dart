import '../../../../shared/models/subscription_model.dart';

/// Repository for billing, subscription, and payment data.
///
/// Provides mock plans, invoices, and payment history for development.
class BillingRepository {
  /// Fetches available subscription plans.
  Future<List<PlanModel>> getPlans() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockPlans;
  }

  /// Fetches the current user subscription.
  Future<SubscriptionModel> getCurrentSubscription() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _currentSubscription;
  }

  /// Fetches all invoices.
  Future<List<InvoiceModel>> getInvoices() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockInvoices;
  }

  /// Fetches a single invoice by ID.
  Future<InvoiceModel?> getInvoiceById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockInvoices.firstWhere((inv) => inv.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Fetches payment history.
  Future<List<PaymentRecord>> getPaymentHistory() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _mockPayments;
  }

  /// Gets invoice line items for detail view.
  Future<InvoiceDetail> getInvoiceDetail(String invoiceId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return _mockInvoiceDetails[invoiceId] ?? _defaultInvoiceDetail;
  }

  // Mock subscription plans
  static final List<PlanModel> _mockPlans = [
    PlanModel(
      id: 'plan_starter',
      name: 'Starter',
      description: 'Perfect for small businesses just getting started',
      monthlyPrice: 1999,
      annualPrice: 19990,
      currency: 'INR',
      features: [
        'Up to 5 compliance items',
        'Basic document storage (1 GB)',
        'Email support',
        'Single user access',
        'Monthly compliance reminders',
        'Basic dashboard',
      ],
      isPopular: false,
    ),
    PlanModel(
      id: 'plan_growth',
      name: 'Growth',
      description: 'Ideal for growing businesses with multiple filings',
      monthlyPrice: 4999,
      annualPrice: 49990,
      currency: 'INR',
      features: [
        'Unlimited compliance items',
        'Document storage (10 GB)',
        'Priority email & chat support',
        'Up to 5 team members',
        'Dedicated Relationship Manager',
        'Advanced analytics & reports',
        'Compliance calendar sync',
        'Automated reminders',
      ],
      isPopular: true,
    ),
    PlanModel(
      id: 'plan_enterprise',
      name: 'Enterprise',
      description: 'For established businesses needing full compliance coverage',
      monthlyPrice: 14999,
      annualPrice: 149990,
      currency: 'INR',
      features: [
        'Everything in Growth',
        'Unlimited document storage',
        '24/7 phone, email & chat support',
        'Unlimited team members',
        'Senior RM + Tax Consultant',
        'Custom compliance workflows',
        'API access & integrations',
        'White-label reports',
        'Audit support',
        'SLA guarantee (99.9%)',
      ],
      isPopular: false,
    ),
  ];

  // Current subscription
  static final SubscriptionModel _currentSubscription = SubscriptionModel(
    id: 'sub_001',
    userId: 'current_user',
    planId: 'plan_growth',
    planName: 'Growth',
    status: SubscriptionStatus.active,
    amount: 4999,
    currency: 'INR',
    billingCycle: BillingCycle.monthly,
    startDate: DateTime.now().subtract(const Duration(days: 60)),
    nextBillingDate: DateTime.now().add(const Duration(days: 12)),
    features: [
      'Unlimited compliance items',
      'Document storage (10 GB)',
      'Priority email & chat support',
      'Up to 5 team members',
      'Dedicated Relationship Manager',
      'Advanced analytics & reports',
    ],
    createdAt: DateTime.now().subtract(const Duration(days: 60)),
  );

  // Mock invoices
  static final List<InvoiceModel> _mockInvoices = [
    InvoiceModel(
      id: 'inv_001',
      subscriptionId: 'sub_001',
      amount: 5898.82,
      currency: 'INR',
      status: InvoiceStatus.paid,
      description: 'Growth Plan - November 2024',
      invoiceNumber: 'INV-2024-0011',
      issuedAt: DateTime.now().subtract(const Duration(days: 5)),
      paidAt: DateTime.now().subtract(const Duration(days: 4)),
      dueDate: DateTime.now().subtract(const Duration(days: 0)),
    ),
    InvoiceModel(
      id: 'inv_002',
      subscriptionId: 'sub_001',
      amount: 5898.82,
      currency: 'INR',
      status: InvoiceStatus.paid,
      description: 'Growth Plan - October 2024',
      invoiceNumber: 'INV-2024-0010',
      issuedAt: DateTime.now().subtract(const Duration(days: 35)),
      paidAt: DateTime.now().subtract(const Duration(days: 34)),
      dueDate: DateTime.now().subtract(const Duration(days: 30)),
    ),
    InvoiceModel(
      id: 'inv_003',
      subscriptionId: 'sub_001',
      amount: 5898.82,
      currency: 'INR',
      status: InvoiceStatus.paid,
      description: 'Growth Plan - September 2024',
      invoiceNumber: 'INV-2024-0009',
      issuedAt: DateTime.now().subtract(const Duration(days: 65)),
      paidAt: DateTime.now().subtract(const Duration(days: 64)),
      dueDate: DateTime.now().subtract(const Duration(days: 60)),
    ),
    InvoiceModel(
      id: 'inv_004',
      subscriptionId: 'sub_001',
      amount: 5898.82,
      currency: 'INR',
      status: InvoiceStatus.pending,
      description: 'Growth Plan - December 2024',
      invoiceNumber: 'INV-2024-0012',
      issuedAt: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 12)),
    ),
    InvoiceModel(
      id: 'inv_005',
      subscriptionId: 'sub_001',
      amount: 2359.53,
      currency: 'INR',
      status: InvoiceStatus.paid,
      description: 'Starter Plan - August 2024',
      invoiceNumber: 'INV-2024-0008',
      issuedAt: DateTime.now().subtract(const Duration(days: 95)),
      paidAt: DateTime.now().subtract(const Duration(days: 94)),
      dueDate: DateTime.now().subtract(const Duration(days: 90)),
    ),
    InvoiceModel(
      id: 'inv_006',
      subscriptionId: 'sub_001',
      amount: 2359.53,
      currency: 'INR',
      status: InvoiceStatus.paid,
      description: 'Starter Plan - July 2024',
      invoiceNumber: 'INV-2024-0007',
      issuedAt: DateTime.now().subtract(const Duration(days: 125)),
      paidAt: DateTime.now().subtract(const Duration(days: 124)),
      dueDate: DateTime.now().subtract(const Duration(days: 120)),
    ),
  ];

  // Mock payment records
  static final List<PaymentRecord> _mockPayments = [
    PaymentRecord(
      id: 'pay_001',
      invoiceId: 'inv_001',
      amount: 5898.82,
      currency: 'INR',
      method: PaymentMethod.upi,
      status: PaymentRecordStatus.success,
      description: 'Growth Plan - November 2024',
      date: DateTime.now().subtract(const Duration(days: 4)),
      reference: 'UPI/2024/11/PAY001',
    ),
    PaymentRecord(
      id: 'pay_002',
      invoiceId: 'inv_002',
      amount: 5898.82,
      currency: 'INR',
      method: PaymentMethod.creditCard,
      status: PaymentRecordStatus.success,
      description: 'Growth Plan - October 2024',
      date: DateTime.now().subtract(const Duration(days: 34)),
      reference: 'CC/2024/10/PAY002',
    ),
    PaymentRecord(
      id: 'pay_003',
      invoiceId: 'inv_003',
      amount: 5898.82,
      currency: 'INR',
      method: PaymentMethod.upi,
      status: PaymentRecordStatus.success,
      description: 'Growth Plan - September 2024',
      date: DateTime.now().subtract(const Duration(days: 64)),
      reference: 'UPI/2024/09/PAY003',
    ),
    PaymentRecord(
      id: 'pay_004',
      invoiceId: 'inv_005',
      amount: 2359.53,
      currency: 'INR',
      method: PaymentMethod.netBanking,
      status: PaymentRecordStatus.success,
      description: 'Starter Plan - August 2024',
      date: DateTime.now().subtract(const Duration(days: 94)),
      reference: 'NB/2024/08/PAY004',
    ),
    PaymentRecord(
      id: 'pay_005',
      invoiceId: 'inv_006',
      amount: 2359.53,
      currency: 'INR',
      method: PaymentMethod.netBanking,
      status: PaymentRecordStatus.success,
      description: 'Starter Plan - July 2024',
      date: DateTime.now().subtract(const Duration(days: 124)),
      reference: 'NB/2024/07/PAY005',
    ),
  ];

  // Mock invoice details with line items and GST
  static final Map<String, InvoiceDetail> _mockInvoiceDetails = {
    'inv_001': InvoiceDetail(
      lineItems: [
        LineItem(
          description: 'Growth Plan - Monthly Subscription',
          quantity: 1,
          unitPrice: 4999.00,
          amount: 4999.00,
        ),
      ],
      subtotal: 4999.00,
      cgst: 449.91,
      sgst: 449.91,
      igst: 0,
      total: 5898.82,
      paymentMethod: 'UPI - PhonePe',
      billingAddress: 'Tech Solutions Pvt. Ltd.\n123 Connaught Place\nNew Delhi - 110001',
      gstin: '07AXXXX1234X1Z5',
    ),
    'inv_004': InvoiceDetail(
      lineItems: [
        LineItem(
          description: 'Growth Plan - Monthly Subscription',
          quantity: 1,
          unitPrice: 4999.00,
          amount: 4999.00,
        ),
      ],
      subtotal: 4999.00,
      cgst: 449.91,
      sgst: 449.91,
      igst: 0,
      total: 5898.82,
      paymentMethod: 'Pending',
      billingAddress: 'Tech Solutions Pvt. Ltd.\n123 Connaught Place\nNew Delhi - 110001',
      gstin: '07AXXXX1234X1Z5',
    ),
  };

  static final InvoiceDetail _defaultInvoiceDetail = InvoiceDetail(
    lineItems: [
      LineItem(
        description: 'Subscription Plan - Monthly',
        quantity: 1,
        unitPrice: 4999.00,
        amount: 4999.00,
      ),
    ],
    subtotal: 4999.00,
    cgst: 449.91,
    sgst: 449.91,
    igst: 0,
    total: 5898.82,
    paymentMethod: 'UPI',
    billingAddress: 'Tech Solutions Pvt. Ltd.\n123 Connaught Place\nNew Delhi - 110001',
    gstin: '07AXXXX1234X1Z5',
  );
}

/// Subscription plan model for plan comparison.
class PlanModel {
  const PlanModel({
    required this.id,
    required this.name,
    required this.description,
    required this.monthlyPrice,
    required this.annualPrice,
    required this.currency,
    required this.features,
    this.isPopular = false,
  });

  final String id;
  final String name;
  final String description;
  final double monthlyPrice;
  final double annualPrice;
  final String currency;
  final List<String> features;
  final bool isPopular;

  String get formattedMonthlyPrice =>
      '$currency ${monthlyPrice.toStringAsFixed(0)}';
  String get formattedAnnualPrice =>
      '$currency ${annualPrice.toStringAsFixed(0)}';
}

/// Payment record model.
class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.currency,
    required this.method,
    required this.status,
    required this.description,
    required this.date,
    this.reference,
  });

  final String id;
  final String invoiceId;
  final double amount;
  final String currency;
  final PaymentMethod method;
  final PaymentRecordStatus status;
  final String description;
  final DateTime date;
  final String? reference;

  String get formattedAmount => '$currency ${amount.toStringAsFixed(2)}';
}

/// Invoice detail with line items and tax breakdown.
class InvoiceDetail {
  const InvoiceDetail({
    required this.lineItems,
    required this.subtotal,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.total,
    required this.paymentMethod,
    required this.billingAddress,
    required this.gstin,
  });

  final List<LineItem> lineItems;
  final double subtotal;
  final double cgst;
  final double sgst;
  final double igst;
  final double total;
  final String paymentMethod;
  final String billingAddress;
  final String gstin;

  bool get isIntraState => igst == 0;
}

/// Invoice line item.
class LineItem {
  const LineItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.amount,
  });

  final String description;
  final int quantity;
  final double unitPrice;
  final double amount;
}

/// Payment method enum.
enum PaymentMethod {
  creditCard,
  debitCard,
  upi,
  netBanking,
  wallet,
}

/// Payment record status.
enum PaymentRecordStatus {
  success,
  failed,
  pending,
  refunded,
}
