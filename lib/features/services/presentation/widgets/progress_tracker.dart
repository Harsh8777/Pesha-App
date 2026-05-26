import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/service_application_model.dart';

/// Horizontal stepper showing application progress.
///
/// Displays steps: Applied > In Review > Processing > Completed
/// with color-coded indicators for completed, active, and pending states.
class ProgressTracker extends StatelessWidget {
  const ProgressTracker({
    super.key,
    required this.currentStatus,
  });

  /// Current progress status.
  final ApplicationProgressStatus currentStatus;

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepData(
        label: 'Applied',
        icon: Icons.send_outlined,
        status: ApplicationProgressStatus.applied,
      ),
      _StepData(
        label: 'In Review',
        icon: Icons.visibility_outlined,
        status: ApplicationProgressStatus.inReview,
      ),
      _StepData(
        label: 'Processing',
        icon: Icons.settings_outlined,
        status: ApplicationProgressStatus.processing,
      ),
      _StepData(
        label: 'Completed',
        icon: Icons.check_circle_outline,
        status: ApplicationProgressStatus.completed,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Application Progress',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: List.generate(steps.length * 2 - 1, (index) {
            if (index.isOdd) {
              // Connector line
              final stepIndex = index ~/ 2;
              final isCompleted =
                  steps[stepIndex].status.index < currentStatus.index;
              return Expanded(
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.softGold
                        : AppColors.lightGray,
                    borderRadius: AppSpacing.borderRadiusXl,
                  ),
                ),
              );
            } else {
              final stepIndex = index ~/ 2;
              final step = steps[stepIndex];
              final isCompleted =
                  step.status.index < currentStatus.index;
              final isActive = step.status == currentStatus;
              return _StepIndicator(
                step: step,
                isCompleted: isCompleted,
                isActive: isActive,
              );
            }
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: steps.map((step) {
            final isCompleted =
                step.status.index < currentStatus.index;
            final isActive = step.status == currentStatus;
            return SizedBox(
              width: 70,
              child: Text(
                step.label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isCompleted || isActive
                          ? AppColors.softGold
                          : AppColors.mediumGray,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.step,
    required this.isCompleted,
    required this.isActive,
  });

  final _StepData step;
  final bool isCompleted;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.softGold
            : isActive
                ? AppColors.softGold.withOpacity(0.15)
                : AppColors.lightGray,
        shape: BoxShape.circle,
        border: isActive
            ? Border.all(color: AppColors.softGold, width: 2)
            : null,
        boxShadow: isActive ? AppSpacing.shadowGold : null,
      ),
      child: Icon(
        isCompleted ? Icons.check : step.icon,
        size: 18,
        color: isCompleted
            ? Colors.white
            : isActive
                ? AppColors.softGold
                : AppColors.mediumGray,
      ),
    );
  }
}

class _StepData {
  const _StepData({
    required this.label,
    required this.icon,
    required this.status,
  });

  final String label;
  final IconData icon;
  final ApplicationProgressStatus status;
}

/// Application step tracker for the multi-step form.
///
/// Shows progress through: Details > Documents > Review > Submit
class ApplicationStepTracker extends StatelessWidget {
  const ApplicationStepTracker({
    super.key,
    required this.currentStep,
  });

  /// Current application step.
  final ApplicationStep currentStep;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final steps = ['Details', 'Documents', 'Review', 'Submit'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            final stepIndex = index ~/ 2;
            final isCompleted = stepIndex < currentStep.index;
            return Expanded(
              child: Container(
                height: 2,
                margin:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                color:
                    isCompleted ? AppColors.softGold : AppColors.lightGray,
              ),
            );
          } else {
            final stepIndex = index ~/ 2;
            final isCompleted = stepIndex < currentStep.index;
            final isActive = stepIndex == currentStep.index;
            return Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.softGold
                        : isActive
                            ? AppColors.softGold.withOpacity(0.15)
                            : (isDark
                                ? AppColors.darkSurfaceHighest
                                : AppColors.lightGray),
                    shape: BoxShape.circle,
                    border: isActive
                        ? Border.all(
                            color: AppColors.softGold,
                            width: 2,
                          )
                        : null,
                  ),
                  child: Center(
                    child: isCompleted
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : Text(
                            '${stepIndex + 1}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isActive
                                      ? AppColors.softGold
                                      : AppColors.mediumGray,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  steps[stepIndex],
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isCompleted || isActive
                            ? AppColors.softGold
                            : AppColors.mediumGray,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 9,
                      ),
                ),
              ],
            );
          }
        }),
      ),
    );
  }
}
