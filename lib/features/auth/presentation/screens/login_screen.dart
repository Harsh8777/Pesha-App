import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';
import 'package:pesha_app/core/router/route_names.dart';
import 'package:pesha_app/shared/widgets/pesha_button.dart';
import 'package:pesha_app/shared/widgets/pesha_text_field.dart';
import 'package:pesha_app/features/auth/presentation/widgets/auth_header.dart';
import 'package:pesha_app/features/auth/presentation/widgets/social_login_button.dart';
import 'package:pesha_app/features/auth/domain/providers/auth_providers.dart';
import 'package:pesha_app/features/auth/domain/models/auth_state.dart';

/// Premium login screen inspired by Stripe/Mercury design.
///
/// Features clean minimal layout with email/phone input, Google social
/// login, and OTP login option. The design conveys trust and security
/// appropriate for a fintech compliance application.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isPhoneMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (!_formKey.currentState!.validate()) return;

    if (_isPhoneMode) {
      ref.read(authNotifierProvider.notifier).sendOtp(
            phone: _emailController.text.trim(),
          );
    } else {
      ref.read(authNotifierProvider.notifier).signInWithEmail(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
    }
  }

  void _onGoogleSignIn() {
    ref.read(authNotifierProvider.notifier).signInWithGoogle();
  }

  void _toggleInputMode() {
    setState(() {
      _isPhoneMode = !_isPhoneMode;
      _emailController.clear();
      _passwordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen for OTP sent state to navigate
    ref.listen<AuthenticationState>(authNotifierProvider, (prev, next) {
      if (next.status == AuthStatus.otpSent) {
        final contact = Uri.encodeComponent(_emailController.text.trim());
        context.push('${RouteNames.otpPath}?contact=$contact');
      }
      if (next.status == AuthStatus.authenticated) {
        context.go(RouteNames.dashboardPath);
      }
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.premiumOffWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSpacing.gigantic),

                  // Header
                  const AuthHeader(
                    title: 'Welcome back',
                    subtitle: 'Sign in to manage your business compliance',
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Social login
                  SocialLoginButton(
                    label: 'Continue with Google',
                    icon: Icons.g_mobiledata_rounded,
                    provider: SocialProvider.google,
                    onPressed: _onGoogleSignIn,
                    isLoading: authState.isLoading,
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Divider
                  _OrDivider(isDark: isDark),
                  const SizedBox(height: AppSpacing.xxl),

                  // Email/Phone field
                  PeshaTextField(
                    controller: _emailController,
                    label: _isPhoneMode ? 'Phone number' : 'Email address',
                    hint: _isPhoneMode
                        ? '+254 700 000 000'
                        : 'you@company.com',
                    prefixIcon: _isPhoneMode
                        ? Icons.phone_outlined
                        : Icons.email_outlined,
                    keyboardType: _isPhoneMode
                        ? TextInputType.phone
                        : TextInputType.emailAddress,
                    textInputAction: _isPhoneMode
                        ? TextInputAction.done
                        : TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _isPhoneMode
                            ? 'Please enter your phone number'
                            : 'Please enter your email';
                      }
                      if (!_isPhoneMode && !value.contains('@')) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),

                  // Password field (only in email mode)
                  if (!_isPhoneMode) ...[
                    const SizedBox(height: AppSpacing.lg),
                    PeshaTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Enter your password',
                      prefixIcon: Icons.lock_outlined,
                      obscureText: _obscurePassword,
                      suffixIcon: _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      onSuffixTap: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),

                    // Forgot password link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          context.push(RouteNames.forgotPasswordPath);
                        },
                        child: Text(
                          'Forgot password?',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.softGold,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),

                  // Sign in button
                  PeshaButton(
                    label: _isPhoneMode ? 'Send OTP' : 'Sign in',
                    onPressed: _onLogin,
                    isLoading: authState.isLoading,
                    isFullWidth: true,
                    size: PeshaButtonSize.large,
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Toggle mode
                  Center(
                    child: TextButton(
                      onPressed: _toggleInputMode,
                      child: Text(
                        _isPhoneMode
                            ? 'Sign in with email instead'
                            : 'Sign in with phone OTP',
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Register link
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: AppTypography.bodyMedium.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.push(RouteNames.registerPath);
                          },
                          child: Text(
                            'Sign up',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.softGold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.huge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "or" divider between social login and email login.
class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Row(
      children: [
        Expanded(child: Divider(color: dividerColor, height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            'or',
            style: AppTypography.bodySmall.copyWith(
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiaryLight,
            ),
          ),
        ),
        Expanded(child: Divider(color: dividerColor, height: 1)),
      ],
    );
  }
}
