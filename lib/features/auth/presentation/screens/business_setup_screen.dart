import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:pesha_app/core/theme/app_colors.dart';
import 'package:pesha_app/core/theme/app_spacing.dart';
import 'package:pesha_app/core/theme/app_typography.dart';
import 'package:pesha_app/core/router/route_names.dart';
import 'package:pesha_app/shared/widgets/pesha_button.dart';
import 'package:pesha_app/shared/widgets/pesha_text_field.dart';
import 'package:pesha_app/features/auth/domain/providers/auth_providers.dart';

/// Multi-step business setup screen.
///
/// Guides users through setting up their business profile with:
/// - Step 1: Company name and type
/// - Step 2: GST and PAN numbers
/// - Step 3: Industry selection
///
/// Each step has smooth transitions and progress indication.
class BusinessSetupScreen extends ConsumerStatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  ConsumerState<BusinessSetupScreen> createState() =>
      _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends ConsumerState<BusinessSetupScreen> {
  late PageController _pageController;
  final _companyNameController = TextEditingController();
  final _gstController = TextEditingController();
  final _panController = TextEditingController();

  static const _totalSteps = 3;

  static const _businessTypes = [
    'Sole Proprietor',
    'Partnership',
    'Private Limited',
    'LLP',
    'Public Limited',
    'NGO/Trust',
  ];

  static const _industries = [
    'Technology',
    'Healthcare',
    'Finance & Banking',
    'Manufacturing',
    'Retail & E-commerce',
    'Real Estate',
    'Education',
    'Consulting',
    'Food & Hospitality',
    'Transportation',
    'Agriculture',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _companyNameController.dispose();
    _gstController.dispose();
    _panController.dispose();
    super.dispose();
  }

  void _onNext() {
    final currentStep = ref.read(businessSetupStepProvider);
    if (currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
      ref.read(businessSetupStepProvider.notifier).state = currentStep + 1;
    } else {
      _onComplete();
    }
  }

  void _onBack() {
    final currentStep = ref.read(businessSetupStepProvider);
    if (currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
      ref.read(businessSetupStepProvider.notifier).state = currentStep - 1;
    } else {
      context.pop();
    }
  }

  void _onComplete() {
    // Navigate to dashboard after setup
    context.go(RouteNames.dashboardPath);
  }

  void _onSkip() {
    context.go(RouteNames.dashboardPath);
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = ref.watch(businessSetupStepProvider);
    final businessData = ref.watch(businessSetupProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLastStep = currentStep == _totalSteps - 1;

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
          onPressed: _onBack,
        ),
        actions: [
          TextButton(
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
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.lg,
              ),
              child: _StepProgressBar(
                currentStep: currentStep,
                totalSteps: _totalSteps,
                isDark: isDark,
              ),
            ),

            // Step content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StepCompanyInfo(
                    companyNameController: _companyNameController,
                    selectedType: businessData.businessType,
                    businessTypes: _businessTypes,
                    isDark: isDark,
                    onTypeSelected: (type) {
                      ref
                          .read(businessSetupProvider.notifier)
                          .updateBusinessType(type);
                    },
                    onNameChanged: (name) {
                      ref
                          .read(businessSetupProvider.notifier)
                          .updateCompanyName(name);
                    },
                  ),
                  _StepTaxInfo(
                    gstController: _gstController,
                    panController: _panController,
                    isDark: isDark,
                    onGstChanged: (value) {
                      ref
                          .read(businessSetupProvider.notifier)
                          .updateGstNumber(value);
                    },
                    onPanChanged: (value) {
                      ref
                          .read(businessSetupProvider.notifier)
                          .updatePanNumber(value);
                    },
                  ),
                  _StepIndustry(
                    selectedIndustry: businessData.industry,
                    industries: _industries,
                    isDark: isDark,
                    onIndustrySelected: (industry) {
                      ref
                          .read(businessSetupProvider.notifier)
                          .updateIndustry(industry);
                    },
                  ),
                ],
              ),
            ),

            // Bottom action
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: PeshaButton(
                label: isLastStep ? 'Complete setup' : 'Continue',
                onPressed: _onNext,
                variant: isLastStep
                    ? PeshaButtonVariant.gold
                    : PeshaButtonVariant.primary,
                isFullWidth: true,
                size: PeshaButtonSize.large,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated step progress bar.
class _StepProgressBar extends StatelessWidget {
  const _StepProgressBar({
    required this.currentStep,
    required this.totalSteps,
    required this.isDark,
  });

  final int currentStep;
  final int totalSteps;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step ${currentStep + 1} of $totalSteps',
          style: AppTypography.labelMedium.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: List.generate(totalSteps, (index) {
            final isCompleted = index < currentStep;
            final isActive = index == currentStep;

            return Expanded(
              child: Container(
                margin: EdgeInsets.only(
                  right: index < totalSteps - 1 ? AppSpacing.xs : 0,
                ),
                height: 3,
                decoration: BoxDecoration(
                  color: isCompleted || isActive
                      ? AppColors.softGold
                      : isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Step 1: Company name and type.
class _StepCompanyInfo extends StatelessWidget {
  const _StepCompanyInfo({
    required this.companyNameController,
    required this.selectedType,
    required this.businessTypes,
    required this.isDark,
    required this.onTypeSelected,
    required this.onNameChanged,
  });

  final TextEditingController companyNameController;
  final String selectedType;
  final List<String> businessTypes;
  final bool isDark;
  final ValueChanged<String> onTypeSelected;
  final ValueChanged<String> onNameChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Tell us about\nyour company',
            style: AppTypography.displaySmall.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'This helps us customize your compliance experience.',
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          PeshaTextField(
            controller: companyNameController,
            label: 'Company name',
            hint: 'e.g. Kamau Enterprises Ltd',
            prefixIcon: Icons.business_outlined,
            textCapitalization: TextCapitalization.words,
            onChanged: onNameChanged,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Business type',
            style: AppTypography.labelLarge.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: businessTypes.map((type) {
              final isSelected = selectedType == type;
              return ChoiceChip(
                label: Text(type),
                selected: isSelected,
                onSelected: (_) => onTypeSelected(type),
                selectedColor: AppColors.softGold.withOpacity(0.15),
                backgroundColor: isDark
                    ? AppColors.darkSurfaceElevated
                    : Colors.white,
                labelStyle: AppTypography.labelMedium.copyWith(
                  color: isSelected
                      ? AppColors.softGold
                      : isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                ),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.softGold
                      : isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Step 2: Tax information (GST, PAN).
class _StepTaxInfo extends StatelessWidget {
  const _StepTaxInfo({
    required this.gstController,
    required this.panController,
    required this.isDark,
    required this.onGstChanged,
    required this.onPanChanged,
  });

  final TextEditingController gstController;
  final TextEditingController panController;
  final bool isDark;
  final ValueChanged<String> onGstChanged;
  final ValueChanged<String> onPanChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Tax & compliance\ndetails',
            style: AppTypography.displaySmall.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Optional, but helps us pre-fill compliance requirements.',
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          PeshaTextField(
            controller: gstController,
            label: 'GST number',
            hint: 'e.g. 22AAAAA0000A1Z5',
            prefixIcon: Icons.receipt_long_outlined,
            textCapitalization: TextCapitalization.characters,
            onChanged: onGstChanged,
          ),
          const SizedBox(height: AppSpacing.lg),
          PeshaTextField(
            controller: panController,
            label: 'PAN number',
            hint: 'e.g. ABCDE1234F',
            prefixIcon: Icons.badge_outlined,
            textCapitalization: TextCapitalization.characters,
            onChanged: onPanChanged,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.05),
              borderRadius: AppSpacing.borderRadiusMd,
              border: Border.all(
                color: AppColors.info.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 20,
                  color: AppColors.info,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'You can add these details later from your profile settings.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.info,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Step 3: Industry selection.
class _StepIndustry extends StatelessWidget {
  const _StepIndustry({
    required this.selectedIndustry,
    required this.industries,
    required this.isDark,
    required this.onIndustrySelected,
  });

  final String selectedIndustry;
  final List<String> industries;
  final bool isDark;
  final ValueChanged<String> onIndustrySelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'What industry\nare you in?',
            style: AppTypography.displaySmall.copyWith(
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'We will show you relevant compliance requirements.',
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          ...industries.map((industry) {
            final isSelected = selectedIndustry == industry;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onIndustrySelected(industry),
                  borderRadius: AppSpacing.borderRadiusSm,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.softGold.withOpacity(0.08)
                          : isDark
                              ? AppColors.darkSurfaceElevated
                              : Colors.white,
                      borderRadius: AppSpacing.borderRadiusSm,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.softGold
                            : isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            industry,
                            style: AppTypography.bodyLarge.copyWith(
                              color: isSelected
                                  ? AppColors.softGold
                                  : isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            size: 20,
                            color: AppColors.softGold,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
