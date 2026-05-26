import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';
import 'package:pesha_app/core/router/route_names.dart';
import 'package:pesha_app/shared/widgets/pesha_button.dart';
import 'package:pesha_app/features/auth/domain/providers/auth_providers.dart';

/// Premium 3-step onboarding screen.
///
/// Introduces the app's core value propositions with smooth page
/// transitions and premium illustrations. Steps:
/// 1. Compliance tracking
/// 2. Document management
/// 3. Business growth
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  static const _pages = [
    _OnboardingData(
      title: 'Stay Compliant,\nStay Ahead',
      description:
          'Track all your business compliance requirements in one place. '
          'Never miss a deadline or filing again.',
      icon: Icons.verified_outlined,
      accentColor: AppColors.softGold,
    ),
    _OnboardingData(
      title: 'Documents,\nOrganized',
      description:
          'Securely store, manage, and share your business documents. '
          'Access them anywhere, anytime.',
      icon: Icons.folder_outlined,
      accentColor: AppColors.info,
    ),
    _OnboardingData(
      title: 'Grow Your\nBusiness',
      description:
          'Get expert guidance, discover services, and make informed '
          'decisions to scale with confidence.',
      icon: Icons.trending_up_outlined,
      accentColor: AppColors.success,
    ),
  ];

  void _onNext() {
    final currentPage = ref.read(onboardingPageProvider);
    if (currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
      ref.read(onboardingPageProvider.notifier).state = currentPage + 1;
    } else {
      _onGetStarted();
    }
  }

  void _onGetStarted() {
    context.go(RouteNames.loginPath);
  }

  void _onSkip() {
    context.go(RouteNames.loginPath);
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(onboardingPageProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLastPage = currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.premiumOffWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          child: Column(
            children: [
              // Skip button
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: TextButton(
                    onPressed: _onSkip,
                    child: Text(
                      'Skip',
                      style: AppTypography.labelLarge.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                ),
              ),

              // Page content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    ref.read(onboardingPageProvider.notifier).state = index;
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final page = _pages[index];
                    return _OnboardingPage(
                      data: page,
                      isDark: isDark,
                    );
                  },
                ),
              ),

              // Page indicator
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xxl,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pages.length, (index) {
                    final isActive = index == currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      width: isActive ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.softGold
                            : isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // Action button
              PeshaButton(
                label: isLastPage ? 'Get Started' : 'Continue',
                onPressed: _onNext,
                variant: isLastPage
                    ? PeshaButtonVariant.gold
                    : PeshaButtonVariant.primary,
                isFullWidth: true,
                size: PeshaButtonSize.large,
              ),
              const SizedBox(height: AppSpacing.massive),
            ],
          ),
        ),
      ),
    );
  }
}

/// Data model for an onboarding page.
class _OnboardingData {
  const _OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
}

/// Individual onboarding page content.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.data,
    required this.isDark,
  });

  final _OnboardingData data;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Illustration placeholder
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            color: data.accentColor.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            data.icon,
            size: 80,
            color: data.accentColor,
          ),
        ),
        const SizedBox(height: AppSpacing.huge),

        // Title
        Text(
          data.title,
          textAlign: TextAlign.center,
          style: AppTypography.displaySmall.copyWith(
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Description
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            data.description,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}
