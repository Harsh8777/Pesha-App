import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';
import 'package:pesha_app/shared/widgets/pesha_button.dart';
import 'package:pesha_app/shared/widgets/pesha_text_field.dart';
import 'package:pesha_app/features/auth/presentation/widgets/auth_header.dart';
import 'package:pesha_app/features/auth/domain/providers/auth_providers.dart';
import 'package:pesha_app/features/auth/domain/models/auth_state.dart';

/// Forgot password screen with email input.
///
/// Allows users to request a password reset link. Shows a success
/// state after submission with clear next steps.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(authNotifierProvider.notifier).sendPasswordReset(
          email: _emailController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen<AuthenticationState>(authNotifierProvider, (prev, next) {
      if (next.status == AuthStatus.resetEmailSent) {
        setState(() {
          _emailSent = true;
        });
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: _emailSent
              ? _SuccessState(
                  email: _emailController.text.trim(),
                  isDark: isDark,
                  onBackToLogin: () => context.pop(),
                )
              : Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.xxl),

                      const AuthHeader(
                        title: 'Reset password',
                        subtitle:
                            "Enter your email and we'll send you a link to reset your password.",
                        showLogo: false,
                      ),
                      const SizedBox(height: AppSpacing.xxxl),

                      PeshaTextField(
                        controller: _emailController,
                        label: 'Email address',
                        hint: 'you@company.com',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxxl),

                      PeshaButton(
                        label: 'Send reset link',
                        onPressed: _onSubmit,
                        isLoading: authState.isLoading,
                        isFullWidth: true,
                        size: PeshaButtonSize.large,
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      Center(
                        child: TextButton(
                          onPressed: () => context.pop(),
                          child: Text(
                            'Back to sign in',
                            style: AppTypography.bodyMedium.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// Success state shown after email is sent.
class _SuccessState extends StatelessWidget {
  const _SuccessState({
    required this.email,
    required this.isDark,
    required this.onBackToLogin,
  });

  final String email;
  final bool isDark;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_outline,
            size: 36,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(
          'Check your email',
          style: AppTypography.headingLarge.copyWith(
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'We sent a password reset link to\n$email',
          textAlign: TextAlign.center,
          style: AppTypography.bodyLarge.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: AppSpacing.xxxl),
        PeshaButton(
          label: 'Back to sign in',
          onPressed: onBackToLogin,
          isFullWidth: true,
          variant: PeshaButtonVariant.outline,
          size: PeshaButtonSize.large,
        ),
      ],
    );
  }
}
