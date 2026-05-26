import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';
import 'package:pesha_app/core/router/route_names.dart';

/// Premium animated splash screen.
///
/// Displays the Pesha logo with a scale and fade-in animation,
/// then transitions to the onboarding or main screen.
/// The animation conveys professionalism and polish.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _subtitleFadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.8, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    // Navigate after animation completes
    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        context.go(RouteNames.onboardingPath);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.premiumOffWhite,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: _PeshaLogo(isDark: isDark),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                // Brand name
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    'Pesha',
                    style: AppTypography.displayMedium.copyWith(
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                      letterSpacing: -1.5,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                // Tagline
                FadeTransition(
                  opacity: _subtitleFadeAnimation,
                  child: Text(
                    'Business compliance, simplified.',
                    style: AppTypography.bodyLarge.copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Animated Pesha logo mark for the splash screen.
class _PeshaLogo extends StatelessWidget {
  const _PeshaLogo({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: AppSpacing.shadowGold,
      ),
      child: Center(
        child: Text(
          'P',
          style: AppTypography.displayLarge.copyWith(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
