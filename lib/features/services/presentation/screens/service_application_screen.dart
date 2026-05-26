import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/service_model.dart';
import '../../../../shared/widgets/pesha_button.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../domain/models/service_application_model.dart';
import '../../domain/providers/service_providers.dart';
import '../widgets/progress_tracker.dart';
import '../widgets/requirement_checklist.dart';

/// Multi-step service application form.
///
/// Flow: Details > Documents > Review > Submit
/// Features step tracking, form validation, document upload UI,
/// and submission confirmation.
class ServiceApplicationScreen extends ConsumerStatefulWidget {
  const ServiceApplicationScreen({
    super.key,
    required this.serviceId,
  });

  /// Service ID being applied for.
  final String serviceId;

  @override
  ConsumerState<ServiceApplicationScreen> createState() =>
      _ServiceApplicationScreenState();
}

class _ServiceApplicationScreenState
    extends ConsumerState<ServiceApplicationScreen> {
  final _businessNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize application if not already started
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final serviceAsync =
          ref.read(selectedServiceProvider(widget.serviceId));
      serviceAsync.whenData((service) {
        if (service != null) {
          final appState = ref.read(serviceApplicationProvider);
          if (appState == null || appState.serviceId != widget.serviceId) {
            ref.read(serviceApplicationProvider.notifier).startApplication(
                  service.id,
                  service.name,
                  service.requirements,
                );
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final application = ref.watch(serviceApplicationProvider);

    if (application == null) {
      return Scaffold(
        backgroundColor:
            isDark ? AppColors.darkSurface : AppColors.warmBeige,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.softGold),
        ),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            _AppHeader(
              title: 'Apply for Service',
              subtitle: application.serviceName,
            ),
            // Step tracker
            const SizedBox(height: AppSpacing.sm),
            ApplicationStepTracker(currentStep: application.currentStep),
            const SizedBox(height: AppSpacing.lg),
            // Content
            Expanded(
              child: application.isSubmitted
                  ? _SuccessState(
                      serviceName: application.serviceName,
                    )
                  : _buildStepContent(context, application, isDark),
            ),
            // Bottom navigation
            if (!application.isSubmitted)
              _BottomNav(
                application: application,
                onNext: _handleNext,
                onPrevious: _handlePrevious,
                isDark: isDark,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(
    BuildContext context,
    ServiceApplicationModel application,
    bool isDark,
  ) {
    switch (application.currentStep) {
      case ApplicationStep.details:
        return _DetailsStep(
          businessNameController: _businessNameController,
          contactController: _contactController,
          emailController: _emailController,
          phoneController: _phoneController,
          notesController: _notesController,
          onChanged: _updateDetails,
          isDark: isDark,
        );
      case ApplicationStep.documents:
        return _DocumentsStep(
          documents: application.documents,
          onUpload: (docId) => ref
              .read(serviceApplicationProvider.notifier)
              .uploadDocument(docId),
          isDark: isDark,
        );
      case ApplicationStep.review:
        return _ReviewStep(
          application: application,
          isDark: isDark,
        );
      case ApplicationStep.submit:
        return _SubmittingState();
    }
  }

  void _updateDetails() {
    ref.read(serviceApplicationProvider.notifier).updateDetails(
          businessName: _businessNameController.text,
          contactPerson: _contactController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          additionalNotes: _notesController.text,
        );
  }

  void _handleNext() {
    final app = ref.read(serviceApplicationProvider);
    if (app == null) return;

    if (app.currentStep == ApplicationStep.review) {
      ref.read(serviceApplicationProvider.notifier).submitApplication();
    } else {
      ref.read(serviceApplicationProvider.notifier).nextStep();
    }
  }

  void _handlePrevious() {
    ref.read(serviceApplicationProvider.notifier).previousStep();
  }
}

class _AppHeader extends StatelessWidget {
  const _AppHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkSurfaceElevated
                    : AppColors.premiumOffWhite,
                borderRadius: AppSpacing.borderRadiusSm,
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
                ),
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 16),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.softGold,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsStep extends StatelessWidget {
  const _DetailsStep({
    required this.businessNameController,
    required this.contactController,
    required this.emailController,
    required this.phoneController,
    required this.notesController,
    required this.onChanged,
    required this.isDark,
  });

  final TextEditingController businessNameController;
  final TextEditingController contactController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController notesController;
  final VoidCallback onChanged;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Business Details',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _FormField(
            label: 'Business Name',
            controller: businessNameController,
            hint: 'Enter your business name',
            onChanged: (_) => onChanged(),
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.lg),
          _FormField(
            label: 'Contact Person',
            controller: contactController,
            hint: 'Full name of contact person',
            onChanged: (_) => onChanged(),
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.lg),
          _FormField(
            label: 'Email',
            controller: emailController,
            hint: 'business@example.com',
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => onChanged(),
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.lg),
          _FormField(
            label: 'Phone',
            controller: phoneController,
            hint: '+91 XXXXX XXXXX',
            keyboardType: TextInputType.phone,
            onChanged: (_) => onChanged(),
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.lg),
          _FormField(
            label: 'Additional Notes (Optional)',
            controller: notesController,
            hint: 'Any specific requirements or questions...',
            maxLines: 3,
            onChanged: (_) => onChanged(),
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.isDark,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final bool isDark;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.premiumOffWhite,
            borderRadius: AppSpacing.borderRadiusSm,
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
              border: InputBorder.none,
              contentPadding: AppSpacing.inputPadding,
            ),
          ),
        ),
      ],
    );
  }
}

class _DocumentsStep extends StatelessWidget {
  const _DocumentsStep({
    required this.documents,
    required this.onUpload,
    required this.isDark,
  });

  final List<DocumentUpload> documents;
  final void Function(String) onUpload;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: RequirementChecklist(
        documents: documents,
        onUpload: onUpload,
      ),
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    required this.application,
    required this.isDark,
  });

  final ServiceApplicationModel application;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review Application',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PeshaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Service',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.mediumGray,
                      ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  application.serviceName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.lg),
                _ReviewRow(
                  label: 'Business',
                  value: application.businessName,
                ),
                _ReviewRow(
                  label: 'Contact',
                  value: application.contactPerson,
                ),
                _ReviewRow(
                  label: 'Email',
                  value: application.email,
                ),
                _ReviewRow(
                  label: 'Phone',
                  value: application.phone,
                ),
                if (application.additionalNotes.isNotEmpty)
                  _ReviewRow(
                    label: 'Notes',
                    value: application.additionalNotes,
                  ),
                const SizedBox(height: AppSpacing.lg),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.lg),
                _ReviewRow(
                  label: 'Tier',
                  value: application.selectedTier.name.toUpperCase(),
                ),
                _ReviewRow(
                  label: 'Documents',
                  value:
                      '${application.documents.where((d) => d.status == UploadStatus.uploaded || d.status == UploadStatus.verified).length}/${application.documents.length} uploaded',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.mediumGray,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessState extends StatelessWidget {
  const _SuccessState({required this.serviceName});

  final String serviceName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                size: 48,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'Application Submitted!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Your application for $serviceName has been submitted successfully. Our team will review it and get back to you soon.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.mediumGray,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: AppSpacing.xxxl),
            PeshaButton(
              label: 'Back to Services',
              variant: PeshaButtonVariant.gold,
              isFullWidth: true,
              onPressed: () => context.go('/services'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmittingState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.softGold),
          SizedBox(height: AppSpacing.lg),
          Text('Submitting your application...'),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.application,
    required this.onNext,
    required this.onPrevious,
    required this.isDark,
  });

  final ServiceApplicationModel application;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final isFirstStep = application.currentStep == ApplicationStep.details;
    final isLastStep = application.currentStep == ApplicationStep.review;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.premiumOffWhite,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: Row(
        children: [
          if (!isFirstStep)
            Expanded(
              child: PeshaButton(
                label: 'Back',
                variant: PeshaButtonVariant.outline,
                isFullWidth: true,
                onPressed: onPrevious,
              ),
            ),
          if (!isFirstStep) const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: isFirstStep ? 1 : 1,
            child: PeshaButton(
              label: isLastStep ? 'Submit Application' : 'Continue',
              variant: PeshaButtonVariant.gold,
              isFullWidth: true,
              isLoading: application.isSubmitting,
              trailingIcon:
                  isLastStep ? Icons.send_rounded : Icons.arrow_forward,
              onPressed: application.isSubmitting ? null : onNext,
            ),
          ),
        ],
      ),
    );
  }
}
