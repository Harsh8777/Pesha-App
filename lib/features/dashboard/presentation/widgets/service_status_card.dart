import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/providers/dashboard_providers.dart';

/// Active services card with progress indicators.
class ServiceStatusCard extends ConsumerWidget {
  const ServiceStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(activeServicesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Active Services',
          actionLabel: 'View All',
          onAction: () {},
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.md),
        servicesAsync.when(
          data: (services) => PeshaCard(
            variant: PeshaCardVariant.standard,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: services.asMap().entries.map((entry) {
                final index = entry.key;
                final service = entry.value;
                return _ServiceItem(
                  service: service,
                  isLast: index == services.length - 1,
                );
              }).toList(),
            ),
          ),
          loading: () => const PeshaCard(
            variant: PeshaCardVariant.standard,
            child: Column(
              children: [
                SkeletonListItem(),
                SkeletonListItem(),
                SkeletonListItem(),
              ],
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _ServiceItem extends StatelessWidget {
  const _ServiceItem({
    required this.service,
    this.isLast = false,
  });

  final ActiveService service;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  service.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: service.status.color.withOpacity(0.12),
                  borderRadius: AppSpacing.borderRadiusXl,
                ),
                child: Text(
                  service.status.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: service.status.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Progress bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: AppSpacing.borderRadiusXs,
                  child: LinearProgressIndicator(
                    value: service.progress,
                    backgroundColor:
                        isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      service.status.color,
                    ),
                    minHeight: 4,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                '${(service.progress * 100).toInt()}%',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: service.status.color,
                    ),
              ),
            ],
          ),
          if (service.assignedTo != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Assigned to ${service.assignedTo}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
