import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';
import 'package:pesha_app/core/router/route_names.dart';
import 'package:pesha_app/shared/widgets/pesha_button.dart';
import 'package:pesha_app/features/auth/presentation/widgets/auth_header.dart';
import 'package:pesha_app/features/auth/presentation/widgets/otp_input_field.dart';
import 'package:pesha_app/features/auth/domain/providers/auth_providers.dart';
import 'package:pesha_app/features/auth/domain/models/auth_state.dart';

/// OTP verification screen with 6-digit auto-focus input.
///
/// Features a countdown timer for resend, auto-submit on completion,
/// and clear error feedback. Designed to feel secure and frictionless.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    this.phoneOrEmail,
  });

  /// The phone number or email the OTP was sent to.
  final String? phoneOrEmail;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState
    extends ConsumerState<OtpVerificationScreen> {
  Timer? _countdownTimer;
  int _secondsRemaining = 30;
  bool _canResend = false;
  bool _hasError = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    setState(() {
      _secondsRemaining = 30;
      _canResend = false;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_secondsRemaining <= 1) {
          timer.cancel();
          setState(() {
            _secondsRemaining = 0;
            _canResend = true;
          });
        } else {
          setState(() {
            _secondsRemaining--;
          });
        }
      },
    );
  }

  void _onOtpCompleted(String otp) {
    setState(() {
      _hasError = false;
      _errorText = null;
    });

    ref.read(authNotifierProvider.notifier).verifyOtp(
          phone: widget.phoneOrEmail ?? '',
          otp: otp,
        );
  }

  void _onResend() {
    if (!_canResend) return;

    _startCountdown();
    ref.read(authNotifierProvider.notifier).sendOtp(
          phone: widget.phoneOrEmail ?? '',
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen for state changes
    ref.listen<AuthenticationState>(authNotifierProvider, (prev, next) {
      if (next.status == AuthStatus.authenticated) {
        context.go(RouteNames.dashboardPath);
      }
      if (next.hasError) {
        setState(() {
          _hasError = true;
          _errorText = next.errorMessage;
        });
      }
    });

    final maskedContact = _maskContact(widget.phoneOrEmail ?? '');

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xxl),

              // Header
              AuthHeader(
                title: 'Verify your identity',
                subtitle: 'Enter the 6-digit code sent to $maskedContact',
                showLogo: false,
              ),
              const SizedBox(height: AppSpacing.huge),

              // OTP Input
              OtpInputField(
                onCompleted: _onOtpCompleted,
                hasError: _hasError,
                errorText: _errorText,
              ),
              const SizedBox(height: AppSpacing.xxxl),

              // Countdown / Resend
              Center(
                child: _canResend
                    ? TextButton(
                        onPressed: _onResend,
                        child: Text(
                          'Resend code',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.softGold,
                          ),
                        ),
                      )
                    : Text(
                        'Resend code in ${_secondsRemaining}s',
                        style: AppTypography.bodyMedium.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
              ),

              const Spacer(),

              // Verify button
              PeshaButton(
                label: 'Verify',
                onPressed: authState.isLoading ? null : () {},
                isLoading: authState.isLoading,
                isFullWidth: true,
                size: PeshaButtonSize.large,
              ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
    );
  }

  /// Masks a phone/email for display.
  String _maskContact(String contact) {
    if (contact.contains('@')) {
      final parts = contact.split('@');
      if (parts[0].length <= 2) return contact;
      return '${parts[0].substring(0, 2)}***@${parts[1]}';
    }
    if (contact.length > 4) {
      return '${contact.substring(0, contact.length - 4)}****';
    }
    return contact;
  }
}
