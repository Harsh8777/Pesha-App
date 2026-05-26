/// User data model for the Pesha application.
///
/// Represents an authenticated user with their profile information,
/// role, and company association.
class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.role,
    this.companyName,
    this.companyId,
    this.profileImageUrl,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    required this.createdAt,
    this.lastLoginAt,
  });

  /// Unique user identifier.
  final String id;

  /// User's email address.
  final String email;

  /// User's first name.
  final String firstName;

  /// User's last name.
  final String lastName;

  /// User's phone number.
  final String? phone;

  /// User's role in the system.
  final UserRole role;

  /// Associated company name.
  final String? companyName;

  /// Associated company ID.
  final String? companyId;

  /// URL to the user's profile image.
  final String? profileImageUrl;

  /// Whether the user's email is verified.
  final bool isEmailVerified;

  /// Whether the user's phone is verified.
  final bool isPhoneVerified;

  /// Account creation timestamp.
  final DateTime createdAt;

  /// Last login timestamp.
  final DateTime? lastLoginAt;

  /// Full name of the user.
  String get fullName => '$firstName $lastName';

  /// User's initials (e.g., "JK" for "John Kamau").
  String get initials {
    final first = firstName.isNotEmpty ? firstName[0] : '';
    final last = lastName.isNotEmpty ? lastName[0] : '';
    return '$first$last'.toUpperCase();
  }

  /// Whether the user has admin privileges.
  bool get isAdmin => role == UserRole.admin || role == UserRole.superAdmin;

  /// Creates a copy with the given fields overridden.
  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phone,
    UserRole? role,
    String? companyName,
    String? companyId,
    String? profileImageUrl,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      companyName: companyName ?? this.companyName,
      companyId: companyId ?? this.companyId,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  /// Creates a UserModel from a JSON map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      phone: json['phone'] as String?,
      role: UserRole.fromString(json['role'] as String),
      companyName: json['company_name'] as String?,
      companyId: json['company_id'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      isPhoneVerified: json['is_phone_verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
    );
  }

  /// Converts the model to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'role': role.value,
      'company_name': companyName,
      'company_id': companyId,
      'profile_image_url': profileImageUrl,
      'is_email_verified': isEmailVerified,
      'is_phone_verified': isPhoneVerified,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }
}

/// User role enumeration.
enum UserRole {
  /// Standard business owner user.
  businessOwner('business_owner'),

  /// Staff member of a business.
  staff('staff'),

  /// Compliance consultant.
  consultant('consultant'),

  /// Platform administrator.
  admin('admin'),

  /// Super administrator with full access.
  superAdmin('super_admin');

  const UserRole(this.value);

  /// String value for serialization.
  final String value;

  /// Creates a UserRole from its string value.
  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.businessOwner,
    );
  }

  /// Display-friendly label.
  String get label {
    switch (this) {
      case UserRole.businessOwner:
        return 'Business Owner';
      case UserRole.staff:
        return 'Staff';
      case UserRole.consultant:
        return 'Consultant';
      case UserRole.admin:
        return 'Administrator';
      case UserRole.superAdmin:
        return 'Super Admin';
    }
  }
}
