/// Service/product data model for the Pesha application.
///
/// Represents a compliance service or product offering
/// available on the platform.
class ServiceModel {
  const ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    this.currency = 'KES',
    this.pricingType = PricingType.fixed,
    this.duration,
    this.features = const [],
    this.requirements = const [],
    this.deliverables = const [],
    this.provider,
    this.rating,
    this.reviewCount = 0,
    this.isPopular = false,
    this.isAvailable = true,
    this.imageUrl,
    this.turnaroundDays,
    required this.createdAt,
  });

  /// Unique service identifier.
  final String id;

  /// Service name.
  final String name;

  /// Detailed description of the service.
  final String description;

  /// Service category.
  final ServiceCategory category;

  /// Service price.
  final double price;

  /// Currency code.
  final String currency;

  /// Pricing model (fixed, hourly, monthly).
  final PricingType pricingType;

  /// Service duration (if applicable).
  final String? duration;

  /// List of service features/inclusions.
  final List<String> features;

  /// Requirements from the client.
  final List<String> requirements;

  /// What the client receives.
  final List<String> deliverables;

  /// Service provider name.
  final String? provider;

  /// Average rating (1-5).
  final double? rating;

  /// Number of reviews.
  final int reviewCount;

  /// Whether this service is marked as popular.
  final bool isPopular;

  /// Whether this service is currently available.
  final bool isAvailable;

  /// Service image URL.
  final String? imageUrl;

  /// Estimated turnaround in business days.
  final int? turnaroundDays;

  /// Creation timestamp.
  final DateTime createdAt;

  /// Formatted price string.
  String get formattedPrice {
    if (pricingType == PricingType.custom) return 'Custom Quote';
    final priceStr = price.toStringAsFixed(0);
    switch (pricingType) {
      case PricingType.fixed:
        return '$currency $priceStr';
      case PricingType.hourly:
        return '$currency $priceStr/hr';
      case PricingType.monthly:
        return '$currency $priceStr/mo';
      case PricingType.annual:
        return '$currency $priceStr/yr';
      case PricingType.custom:
        return 'Custom Quote';
    }
  }

  /// Creates a copy with the given fields overridden.
  ServiceModel copyWith({
    String? id,
    String? name,
    String? description,
    ServiceCategory? category,
    double? price,
    String? currency,
    PricingType? pricingType,
    String? duration,
    List<String>? features,
    List<String>? requirements,
    List<String>? deliverables,
    String? provider,
    double? rating,
    int? reviewCount,
    bool? isPopular,
    bool? isAvailable,
    String? imageUrl,
    int? turnaroundDays,
    DateTime? createdAt,
  }) {
    return ServiceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      pricingType: pricingType ?? this.pricingType,
      duration: duration ?? this.duration,
      features: features ?? this.features,
      requirements: requirements ?? this.requirements,
      deliverables: deliverables ?? this.deliverables,
      provider: provider ?? this.provider,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isPopular: isPopular ?? this.isPopular,
      isAvailable: isAvailable ?? this.isAvailable,
      imageUrl: imageUrl ?? this.imageUrl,
      turnaroundDays: turnaroundDays ?? this.turnaroundDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Creates a ServiceModel from a JSON map.
  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: ServiceCategory.fromString(json['category'] as String),
      price: (json['price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'KES',
      pricingType:
          PricingType.fromString(json['pricing_type'] as String? ?? 'fixed'),
      duration: json['duration'] as String?,
      features: (json['features'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      requirements: (json['requirements'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      deliverables: (json['deliverables'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      provider: json['provider'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      reviewCount: json['review_count'] as int? ?? 0,
      isPopular: json['is_popular'] as bool? ?? false,
      isAvailable: json['is_available'] as bool? ?? true,
      imageUrl: json['image_url'] as String?,
      turnaroundDays: json['turnaround_days'] as int?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  /// Converts the model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category.value,
      'price': price,
      'currency': currency,
      'pricing_type': pricingType.value,
      'duration': duration,
      'features': features,
      'requirements': requirements,
      'deliverables': deliverables,
      'provider': provider,
      'rating': rating,
      'review_count': reviewCount,
      'is_popular': isPopular,
      'is_available': isAvailable,
      'image_url': imageUrl,
      'turnaround_days': turnaroundDays,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Service category enumeration.
enum ServiceCategory {
  companyRegistration('company_registration'),
  taxCompliance('tax_compliance'),
  permits('permits'),
  licenses('licenses'),
  insurance('insurance'),
  legalServices('legal_services'),
  accounting('accounting'),
  hrCompliance('hr_compliance'),
  environmentalCompliance('environmental_compliance'),
  other('other');

  const ServiceCategory(this.value);
  final String value;

  static ServiceCategory fromString(String value) {
    return ServiceCategory.values.firstWhere(
      (c) => c.value == value,
      orElse: () => ServiceCategory.other,
    );
  }

  String get label {
    switch (this) {
      case ServiceCategory.companyRegistration:
        return 'Company Registration';
      case ServiceCategory.taxCompliance:
        return 'Tax Compliance';
      case ServiceCategory.permits:
        return 'Permits';
      case ServiceCategory.licenses:
        return 'Licenses';
      case ServiceCategory.insurance:
        return 'Insurance';
      case ServiceCategory.legalServices:
        return 'Legal Services';
      case ServiceCategory.accounting:
        return 'Accounting';
      case ServiceCategory.hrCompliance:
        return 'HR Compliance';
      case ServiceCategory.environmentalCompliance:
        return 'Environmental';
      case ServiceCategory.other:
        return 'Other';
    }
  }
}

/// Pricing type enumeration.
enum PricingType {
  fixed('fixed'),
  hourly('hourly'),
  monthly('monthly'),
  annual('annual'),
  custom('custom');

  const PricingType(this.value);
  final String value;

  static PricingType fromString(String value) {
    return PricingType.values.firstWhere(
      (p) => p.value == value,
      orElse: () => PricingType.fixed,
    );
  }
}
