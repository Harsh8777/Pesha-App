import 'package:pesha_app/shared/models/user_model.dart';

/// Abstract interface for authentication operations.
///
/// Defines the contract for all auth-related data operations.
/// Implementations can be swapped for testing or different backends.
abstract class AuthRepository {
  /// Signs in with email and password.
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  });

  /// Signs in with phone number (sends OTP).
  Future<void> signInWithPhone({required String phone});

  /// Verifies the OTP code.
  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  });

  /// Signs in with Google OAuth.
  Future<UserModel> signInWithGoogle();

  /// Registers a new user.
  Future<UserModel> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    String? businessType,
  });

  /// Sends a password reset email.
  Future<void> sendPasswordReset({required String email});

  /// Completes business setup for a user.
  Future<UserModel> completeBusinessSetup({
    required String userId,
    required String companyName,
    required String businessType,
    required String gstNumber,
    required String panNumber,
    required String industry,
  });

  /// Signs out the current user.
  Future<void> signOut();

  /// Checks if a user session exists.
  Future<UserModel?> getCurrentUser();
}

/// Mock implementation of [AuthRepository] for development.
///
/// Simulates network delays and returns mock data.
/// Replace with real API implementation in production.
class MockAuthRepository implements AuthRepository {
  /// Simulated delay to mimic network latency.
  static const _networkDelay = Duration(milliseconds: 1200);

  @override
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_networkDelay);

    // Simulate validation
    if (email.isEmpty || password.isEmpty) {
      throw AuthException('Email and password are required');
    }

    if (password.length < 6) {
      throw AuthException('Invalid credentials');
    }

    return _mockUser(email: email);
  }

  @override
  Future<void> signInWithPhone({required String phone}) async {
    await Future<void>.delayed(_networkDelay);

    if (phone.isEmpty || phone.length < 10) {
      throw AuthException('Please enter a valid phone number');
    }

    // OTP sent successfully (mock)
  }

  @override
  Future<UserModel> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    await Future<void>.delayed(_networkDelay);

    // Accept any 6-digit code in mock mode
    if (otp.length != 6) {
      throw AuthException('Please enter a valid 6-digit code');
    }

    // Mock: "123456" always works
    if (otp != '123456') {
      throw AuthException('Invalid verification code. Please try again.');
    }

    return _mockUser(phone: phone);
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    await Future<void>.delayed(_networkDelay);

    return _mockUser(
      email: 'john.kamau@gmail.com',
      firstName: 'John',
      lastName: 'Kamau',
    );
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    String? businessType,
  }) async {
    await Future<void>.delayed(_networkDelay);

    if (email.isEmpty || password.isEmpty) {
      throw AuthException('All fields are required');
    }

    if (password.length < 8) {
      throw AuthException('Password must be at least 8 characters');
    }

    return UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      role: UserRole.businessOwner,
      companyName: null,
      isEmailVerified: false,
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(_networkDelay);

    if (email.isEmpty || !email.contains('@')) {
      throw AuthException('Please enter a valid email address');
    }

    // Password reset email sent (mock)
  }

  @override
  Future<UserModel> completeBusinessSetup({
    required String userId,
    required String companyName,
    required String businessType,
    required String gstNumber,
    required String panNumber,
    required String industry,
  }) async {
    await Future<void>.delayed(_networkDelay);

    return _mockUser(
      companyName: companyName,
    );
  }

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // No persisted session in mock mode
    return null;
  }

  /// Creates a mock user for development.
  UserModel _mockUser({
    String email = 'john@kamau-enterprises.co.ke',
    String firstName = 'John',
    String lastName = 'Kamau',
    String? phone,
    String? companyName,
  }) {
    return UserModel(
      id: 'usr_001',
      email: email,
      firstName: firstName,
      lastName: lastName,
      phone: phone ?? '+254700000000',
      role: UserRole.businessOwner,
      companyName: companyName ?? 'Kamau Enterprises Ltd',
      profileImageUrl: null,
      isEmailVerified: true,
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );
  }
}

/// Exception thrown by auth operations.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
