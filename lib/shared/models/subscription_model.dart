/// Subscription/billing data model for the Pesha application.
///
/// Represents a user's subscription plan, billing history,
/// and payment information.
class SubscriptionModel {
  const SubscriptionModel({
    required this.id,
    required this.userId,
    required this.planId,
    required this.planName,
    required this.status,
    required this.amount,
    this.currency = 'KES',
    required this.billingCycle,
    required this.startDate,
    this.endDate,
    this.nextBillingDate,
    this.cancelledAt,
    this.features = const [],
    this.paymentMethodId,
    required this.createdAt,
  });

  /// Unique subscription identifier.
  final String id;

  /// Associated user ID.
  final String userId;

  /// Plan identifier.
  final String planId;

  /// Plan display name.
  final String planName;

  /// Current subscription status.
  final SubscriptionStatus status;

  /// Subscription amount per billing cycle.
  final double amount;

  /// Currency code.
  final String currency;

  /// Billing cycle frequency.
  final BillingCycle billingCycle;

  /// Subscription start date.
  final DateTime startDate;

  /// Subscription end date (if cancelled or expired).
  final DateTime? endDate;

  /// Next billing date.
  final DateTime? nextBillingDate;

  /// Cancellation timestamp.
  final DateTime? cancelledAt;

  /// Features included in this plan.
  final List<String> features;

  /// Payment method ID.
  final String? paymentMethodId;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Whether the subscription is currently active.
  bool get isActive => status == SubscriptionStatus.active;

  /// Formatted price with billing cycle.
  String get formattedPrice {
    final priceStr = amount.toStringAsFixed(0);
    switch (billingCycle) {
      case BillingCycle.monthly:
        return '$currency $priceStr/month';
      case BillingCycle.quarterly:
        return '$currency $priceStr/quarter';
      case BillingCycle.annual:
        return '$currency $priceStr/year';
      case BillingCycle.oneTime:
        return '$currency $priceStr';
    }
  }

  /// Creates a copy with the given fields overridden.
  SubscriptionModel copyWith({
    String? id,
    String? userId,
    String? planId,
    String? planName,
    SubscriptionStatus? status,
    double? amount,
    String? currency,
    BillingCycle? billingCycle,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? nextBillingDate,
    DateTime? cancelledAt,
    List<String>? features,
    String? paymentMethodId,
    DateTime? createdAt,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      planId: planId ?? this.planId,
      planName: planName ?? this.planName,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      billingCycle: billingCycle ?? this.billingCycle,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      nextBillingDate: nextBillingDate ?? this.nextBillingDate,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      features: features ?? this.features,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Creates a SubscriptionModel from a JSON map.
  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      planId: json['plan_id'] as String,
      planName: json['plan_name'] as String,
      status: SubscriptionStatus.fromString(json['status'] as String),
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'KES',
      billingCycle:
          BillingCycle.fromString(json['billing_cycle'] as String),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
      nextBillingDate: json['next_billing_date'] != null
          ? DateTime.parse(json['next_billing_date'] as String)
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.parse(json['cancelled_at'] as String)
          : null,
      features: (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      paymentMethodId: json['payment_method_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Converts the model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'plan_id': planId,
      'plan_name': planName,
      'status': status.value,
      'amount': amount,
      'currency': currency,
      'billing_cycle': billingCycle.value,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'next_billing_date': nextBillingDate?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'features': features,
      'payment_method_id': paymentMethodId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Invoice model for billing history.
class InvoiceModel {
  const InvoiceModel({
    required this.id,
    required this.subscriptionId,
    required this.amount,
    this.currency = 'KES',
    required this.status,
    this.description,
    this.invoiceNumber,
    this.pdfUrl,
    required this.issuedAt,
    this.paidAt,
    this.dueDate,
  });

  final String id;
  final String subscriptionId;
  final double amount;
  final String currency;
  final InvoiceStatus status;
  final String? description;
  final String? invoiceNumber;
  final String? pdfUrl;
  final DateTime issuedAt;
  final DateTime? paidAt;
  final DateTime? dueDate;

  String get formattedAmount => '$currency ${amount.toStringAsFixed(2)}';

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['id'] as String,
      subscriptionId: json['subscription_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'KES',
      status: InvoiceStatus.fromString(json['status'] as String),
      description: json['description'] as String?,
      invoiceNumber: json['invoice_number'] as String?,
      pdfUrl: json['pdf_url'] as String?,
      issuedAt: DateTime.parse(json['issued_at'] as String),
      paidAt: json['paid_at'] != null
          ? DateTime.parse(json['paid_at'] as String)
          : null,
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subscription_id': subscriptionId,
      'amount': amount,
      'currency': currency,
      'status': status.value,
      'description': description,
      'invoice_number': invoiceNumber,
      'pdf_url': pdfUrl,
      'issued_at': issuedAt.toIso8601String(),
      'paid_at': paidAt?.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
    };
  }
}

/// Subscription status enumeration.
enum SubscriptionStatus {
  active('active'),
  trial('trial'),
  pastDue('past_due'),
  cancelled('cancelled'),
  expired('expired'),
  paused('paused');

  const SubscriptionStatus(this.value);
  final String value;

  static SubscriptionStatus fromString(String value) {
    return SubscriptionStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => SubscriptionStatus.active,
    );
  }

  String get label {
    switch (this) {
      case SubscriptionStatus.active:
        return 'Active';
      case SubscriptionStatus.trial:
        return 'Trial';
      case SubscriptionStatus.pastDue:
        return 'Past Due';
      case SubscriptionStatus.cancelled:
        return 'Cancelled';
      case SubscriptionStatus.expired:
        return 'Expired';
      case SubscriptionStatus.paused:
        return 'Paused';
    }
  }
}

/// Billing cycle enumeration.
enum BillingCycle {
  monthly('monthly'),
  quarterly('quarterly'),
  annual('annual'),
  oneTime('one_time');

  const BillingCycle(this.value);
  final String value;

  static BillingCycle fromString(String value) {
    return BillingCycle.values.firstWhere(
      (c) => c.value == value,
      orElse: () => BillingCycle.monthly,
    );
  }

  String get label {
    switch (this) {
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.quarterly:
        return 'Quarterly';
      case BillingCycle.annual:
        return 'Annual';
      case BillingCycle.oneTime:
        return 'One-time';
    }
  }
}

/// Invoice status enumeration.
enum InvoiceStatus {
  paid('paid'),
  pending('pending'),
  overdue('overdue'),
  void_('void'),
  refunded('refunded');

  const InvoiceStatus(this.value);
  final String value;

  static InvoiceStatus fromString(String value) {
    return InvoiceStatus.values.firstWhere(
      (s) => s.value == value,
      orElse: () => InvoiceStatus.pending,
    );
  }

  String get label {
    switch (this) {
      case InvoiceStatus.paid:
        return 'Paid';
      case InvoiceStatus.pending:
        return 'Pending';
      case InvoiceStatus.overdue:
        return 'Overdue';
      case InvoiceStatus.void_:
        return 'Void';
      case InvoiceStatus.refunded:
        return 'Refunded';
    }
  }
}
