import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pesha_app/features/auth/data/repositories/auth_repository.dart';
import 'package:pesha_app/features/auth/domain/models/auth_state.dart';
import 'package:pesha_app/shared/models/user_model.dart';
import 'package:pesha_app/shared/providers/auth_provider.dart';

/// Provider for the auth repository instance.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

/// Provider for the authentication state notifier.
///
/// This provider bridges the feature-level auth state with the shared
/// [authStateProvider] used by the router for auth guards.
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthenticationState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final sharedAuthNotifier = ref.read(authStateProvider.notifier);
  return AuthNotifier(repository, sharedAuthNotifier);
});

/// Provider for the current onboarding page index.
final onboardingPageProvider = StateProvider<int>((ref) => 0);

/// Provider for the business setup form data.
final businessSetupProvider =
    StateNotifierProvider<BusinessSetupNotifier, BusinessSetupData>((ref) {
  return BusinessSetupNotifier();
});

/// Provider for the current business setup step.
final businessSetupStepProvider = StateProvider<int>((ref) => 0);

/// Provider for OTP countdown timer value.
final otpCountdownProvider = StateProvider<int>((ref) => 30);

/// Provider for whether OTP can be resent.
final canResendOtpProvider = Provider<bool>((ref) {
  final countdown = ref.watch(otpCountdownProvider);
  return countdown <= 0;
});

/// Manages authentication state transitions.
///
/// Handles login, registration, OTP verification, password reset,
/// and business setup through the [AuthRepository].
/// Bridges with the shared [AuthStateNotifier] so the router's auth
/// guard is updated on successful authentication.
class AuthNotifier extends StateNotifier<AuthenticationState> {
  AuthNotifier(this._repository, this._sharedAuthNotifier)
      : super(const AuthenticationState.initial());

  final AuthRepository _repository;
  final AuthStateNotifier _sharedAuthNotifier;

  /// Syncs the authenticated user to the shared auth state provider
  /// so the router guard recognizes the user as authenticated.
  void _syncToSharedAuth(UserModel user) {
    _sharedAuthNotifier.setAuthenticated(user);
  }

  /// Signs in with email and password.
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthenticationState.loading();

    try {
      final user = await _repository.signInWithEmail(
        email: email,
        password: password,
      );
      _syncToSharedAuth(user);
      state = AuthenticationState.authenticated(user: user);
    } on AuthException catch (e) {
      state = AuthenticationState.error(message: e.message);
    } catch (e) {
      state = AuthenticationState.error(
        message: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  /// Sends OTP to the given phone number.
  Future<void> sendOtp({required String phone}) async {
    state = const AuthenticationState.loading();

    try {
      await _repository.signInWithPhone(phone: phone);
      state = const AuthenticationState.otpSent();
    } on AuthException catch (e) {
      state = AuthenticationState.error(message: e.message);
    } catch (e) {
      state = AuthenticationState.error(
        message: 'Failed to send OTP. Please try again.',
      );
    }
  }

  /// Verifies the OTP code.
  Future<void> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    state = const AuthenticationState.loading();

    try {
      final user = await _repository.verifyOtp(phone: phone, otp: otp);
      _syncToSharedAuth(user);
      state = AuthenticationState.authenticated(user: user);
    } on AuthException catch (e) {
      state = AuthenticationState.error(message: e.message);
    } catch (e) {
      state = AuthenticationState.error(
        message: 'Verification failed. Please try again.',
      );
    }
  }

  /// Signs in with Google OAuth.
  Future<void> signInWithGoogle() async {
    state = const AuthenticationState.loading();

    try {
      final user = await _repository.signInWithGoogle();
      _syncToSharedAuth(user);
      state = AuthenticationState.authenticated(user: user);
    } on AuthException catch (e) {
      state = AuthenticationState.error(message: e.message);
    } catch (e) {
      state = AuthenticationState.error(
        message: 'Google sign-in failed. Please try again.',
      );
    }
  }

  /// Registers a new user.
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    String? businessType,
  }) async {
    state = const AuthenticationState.loading();

    try {
      final user = await _repository.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        businessType: businessType,
      );
      _syncToSharedAuth(user);
      state = AuthenticationState.authenticated(user: user);
    } on AuthException catch (e) {
      state = AuthenticationState.error(message: e.message);
    } catch (e) {
      state = AuthenticationState.error(
        message: 'Registration failed. Please try again.',
      );
    }
  }

  /// Sends a password reset email.
  Future<void> sendPasswordReset({required String email}) async {
    state = const AuthenticationState.loading();

    try {
      await _repository.sendPasswordReset(email: email);
      state = const AuthenticationState.resetEmailSent();
    } on AuthException catch (e) {
      state = AuthenticationState.error(message: e.message);
    } catch (e) {
      state = AuthenticationState.error(
        message: 'Failed to send reset email. Please try again.',
      );
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    state = const AuthenticationState.loading();
    await _repository.signOut();
    _sharedAuthNotifier.clearAuthentication();
    state = const AuthenticationState.unauthenticated();
  }

  /// Resets state to initial.
  void reset() {
    state = const AuthenticationState.initial();
  }
}

/// Manages business setup form data across steps.
class BusinessSetupNotifier extends StateNotifier<BusinessSetupData> {
  BusinessSetupNotifier() : super(const BusinessSetupData());

  void updateCompanyName(String value) {
    state = state.copyWith(companyName: value);
  }

  void updateBusinessType(String value) {
    state = state.copyWith(businessType: value);
  }

  void updateGstNumber(String value) {
    state = state.copyWith(gstNumber: value);
  }

  void updatePanNumber(String value) {
    state = state.copyWith(panNumber: value);
  }

  void updateIndustry(String value) {
    state = state.copyWith(industry: value);
  }

  void reset() {
    state = const BusinessSetupData();
  }
}
