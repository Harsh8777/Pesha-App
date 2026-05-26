import 'package:pesha_app/shared/models/user_model.dart';

/// Authentication state for the auth feature module.
///
/// Represents all possible states during the authentication flow
/// including loading, success, error, and various verification states.
class AuthenticationState {
  const AuthenticationState._({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.isLoading = false,
    this.otpSent = false,
    this.otpVerified = false,
    this.resetEmailSent = false,
  });

  const AuthenticationState.initial() : this._();

  const AuthenticationState.loading()
      : this._(status: AuthStatus.loading, isLoading: true);

  const AuthenticationState.authenticated({required UserModel user})
      : this._(status: AuthStatus.authenticated, user: user);

  const AuthenticationState.unauthenticated()
      : this._(status: AuthStatus.unauthenticated);

  const AuthenticationState.otpSent()
      : this._(status: AuthStatus.otpSent, otpSent: true);

  const AuthenticationState.otpVerified()
      : this._(status: AuthStatus.otpVerified, otpVerified: true);

  const AuthenticationState.resetEmailSent()
      : this._(status: AuthStatus.resetEmailSent, resetEmailSent: true);

  const AuthenticationState.error({required String message})
      : this._(status: AuthStatus.error, errorMessage: message);

  /// Current authentication status.
  final AuthStatus status;

  /// The authenticated user, if any.
  final UserModel? user;

  /// Error message from a failed operation.
  final String? errorMessage;

  /// Whether an auth operation is in progress.
  final bool isLoading;

  /// Whether an OTP has been sent.
  final bool otpSent;

  /// Whether the OTP was verified successfully.
  final bool otpVerified;

  /// Whether a password reset email was sent.
  final bool resetEmailSent;

  /// Whether the user is authenticated.
  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;

  /// Whether there is an error.
  bool get hasError => status == AuthStatus.error && errorMessage != null;

  AuthenticationState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    bool? isLoading,
    bool? otpSent,
    bool? otpVerified,
    bool? resetEmailSent,
  }) {
    return AuthenticationState._(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
      otpSent: otpSent ?? this.otpSent,
      otpVerified: otpVerified ?? this.otpVerified,
      resetEmailSent: resetEmailSent ?? this.resetEmailSent,
    );
  }
}

/// All possible authentication statuses.
enum AuthStatus {
  /// Initial state before any auth check.
  initial,

  /// An auth operation is in progress.
  loading,

  /// User is authenticated.
  authenticated,

  /// User is not authenticated.
  unauthenticated,

  /// OTP has been sent to the user.
  otpSent,

  /// OTP was verified successfully.
  otpVerified,

  /// Password reset email was sent.
  resetEmailSent,

  /// An error occurred during authentication.
  error,
}

/// Business setup data collected during onboarding.
class BusinessSetupData {
  const BusinessSetupData({
    this.companyName = '',
    this.businessType = '',
    this.gstNumber = '',
    this.panNumber = '',
    this.industry = '',
  });

  final String companyName;
  final String businessType;
  final String gstNumber;
  final String panNumber;
  final String industry;

  BusinessSetupData copyWith({
    String? companyName,
    String? businessType,
    String? gstNumber,
    String? panNumber,
    String? industry,
  }) {
    return BusinessSetupData(
      companyName: companyName ?? this.companyName,
      businessType: businessType ?? this.businessType,
      gstNumber: gstNumber ?? this.gstNumber,
      panNumber: panNumber ?? this.panNumber,
      industry: industry ?? this.industry,
    );
  }

  bool get isComplete =>
      companyName.isNotEmpty &&
      businessType.isNotEmpty &&
      industry.isNotEmpty;
}
