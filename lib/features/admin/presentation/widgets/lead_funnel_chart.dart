import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../data/repositories/admin_repository.dart';
import '../../domain/providers/admin_providers.dart';

/// Lead funnel visualization showing conversion stages.
///
/// Displays: Inquiry (100%) > Consultation (65%) > Proposal (40%) > Closed Won (25%)
/// Each stage shows count and conversion rate with progressive width reduction.
class LeadFunnelChart extends ConsumerWidget {
  const LeadFunnelChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final funnelAsync = ref.watch(funnelDataProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PeshaCard(
      variant: PeshaCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lead Funnel',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Conversion pipeline overview',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          funnelAsync.when(
            data: (stages) => _buildFunnel(context, stages, isDark),
            loading: () => const SizedBox(
              height: 200,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.softGold),
              ),
            ),
            error: (_, __) => const Center(
              child: Text('Failed to load funnel data'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFunnel(
    BuildContext context,
    List<FunnelStage> stages,
    bool isDark,
  ) {
    final colors = [
      AppColors.softGold,
      AppColors.info,
      AppColors.warning,
      AppColors.success,
    ];

    return Column(
      children: stages.asMap().entries.map((entry) {
        final index = entry.key;
        final stage = entry.value;
        final color = colors[index % colors.length];
        final widthFraction = stage.percentage / 100;

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Column(
            children: [
              // Stage header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    stage.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Row(
                    children: [
                      Text(
                        '${stage.count}',
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: AppSpacing.borderRadiusXs,
                        ),
                        child: Text(
                          '${stage.percentage.toStringAsFixed(0)}%',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              // Funnel bar
              Align(
                alignment: Alignment.center,
                child: FractionallySizedBox(
                  widthFactor: widthFraction,
                  child: Container(
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withOpacity(0.8),
                          color.withOpacity(0.5),
                        ],
                      ),
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                  ),
                ),
              ),
              // Conversion arrow
              if (index < stages.length - 1) ...[
                const SizedBox(height: AppSpacing.xs),
                Icon(
                  Icons.arrow_downward_rounded,
                  size: 16,
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiaryLight,
                ),
                Text(
                  '${stage.conversionRate.toStringAsFixed(1)}% conversion',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                        fontSize: 10,
                      ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}
