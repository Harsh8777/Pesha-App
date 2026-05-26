import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';

/// Authentication state provider.
///
/// Manages user authentication state throughout the application.
/// Provides reactive auth status for route guards and UI.
final authStateProvider =
    StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  return AuthStateNotifier();
});

/// State notifier for authentication management.
class AuthStateNotifier extends StateNotifier<AuthState> {
  AuthStateNotifier() : super(const AuthState.unauthenticated());

  /// Signs in the user with the given credentials.
  /// In production, this would call an API.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();

    try {
      // Simulate API call delay
      await Future<void>.delayed(const Duration(seconds: 1));

      // Stub: create a mock user for development
      final user = UserModel(
        id: 'usr_001',
        email: email,
        firstName: 'John',
        lastName: 'Kamau',
        phone: '+254700000000',
        role: UserRole.businessOwner,
        companyName: 'Kamau Enterprises Ltd',
        profileImageUrl: null,
        isEmailVerified: true,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
      );

      state = AuthState.authenticated(user: user);
    } catch (e) {
      state = AuthState.error(message: e.toString());
    }
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    state = const AuthState.loading();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    state = const AuthState.unauthenticated();
  }

  /// Sets the authentication state to authenticated with the given user.
  /// Called by the feature-level auth notifier to bridge state.
  void setAuthenticated(UserModel user) {
    state = AuthState.authenticated(user: user);
  }

  /// Clears the authentication state back to unauthenticated.
  /// Called by the feature-level auth notifier on sign out.
  void clearAuthentication() {
    state = const AuthState.unauthenticated();
  }

  /// Updates the current user data.
  void updateUser(UserModel user) {
    if (state.isAuthenticated) {
      state = AuthState.authenticated(user: user);
    }
  }
}

/// Authentication state sealed class.
class AuthState {
  const AuthState._({
    this.user,
    this.isLoading = false,
    this.errorMessage,
  });

  const AuthState.unauthenticated()
      : this._(user: null, isLoading: false);

  const AuthState.loading()
      : this._(user: null, isLoading: true);

  const AuthState.authenticated({required UserModel user})
      : this._(user: user, isLoading: false);

  const AuthState.error({required String message})
      : this._(user: null, isLoading: false, errorMessage: message);

  /// The current authenticated user (null if not authenticated).
  final UserModel? user;

  /// Whether authentication is in progress.
  final bool isLoading;

  /// Error message from failed authentication.
  final String? errorMessage;

  /// Whether the user is currently authenticated.
  bool get isAuthenticated => user != null;

  /// Whether the state has an error.
  bool get hasError => errorMessage != null;
}
