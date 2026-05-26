import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../data/repositories/admin_repository.dart';
import '../../domain/providers/admin_providers.dart';

/// Revenue line chart showing monthly revenue over 12 months.
///
/// Uses fl_chart with gradient fill, tooltips, and comparison
/// to the previous period. Gold color scheme for premium look.
class RevenueChart extends ConsumerWidget {
  const RevenueChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final revenueAsync = ref.watch(revenueDataProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PeshaCard(
      variant: PeshaCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Revenue Overview',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Monthly revenue vs previous period',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                  ),
                ],
              ),
              // Legend
              Row(
                children: [
                  _LegendDot(
                    color: AppColors.softGold,
                    label: 'Current',
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _LegendDot(
                    color: AppColors.mediumGray.withOpacity(0.5),
                    label: 'Previous',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),

          // Chart
          SizedBox(
            height: 240,
            child: revenueAsync.when(
              data: (data) => _buildChart(context, data, isDark),
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: AppColors.softGold,
                ),
              ),
              error: (_, __) => const Center(
                child: Text('Failed to load revenue data'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(
    BuildContext context,
    List<MonthlyRevenue> data,
    bool isDark,
  ) {
    final currentSpots = data.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.revenue / 100000);
    }).toList();

    final previousSpots = data.asMap().entries.map((entry) {
      return FlSpot(
          entry.key.toDouble(), entry.value.previousRevenue / 100000);
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 2,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDark
                  ? AppColors.darkBorder
                  : AppColors.lightBorder,
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}L',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                        fontSize: 10,
                      ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < data.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      data[index].month,
                      style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? AppColors.textTertiaryDark
                                    : AppColors.textTertiaryLight,
                                fontSize: 10,
                              ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          // Current period line
          LineChartBarData(
            spots: currentSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.softGold,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.softGold.withOpacity(0.3),
                  AppColors.softGold.withOpacity(0.0),
                ],
              ),
            ),
          ),
          // Previous period line
          LineChartBarData(
            spots: previousSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.mediumGray.withOpacity(0.5),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            dashArray: [5, 5],
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final isCurrentLine = spot.barIndex == 0;
                return LineTooltipItem(
                  '\u20B9${(spot.y * 100000).toInt().toString().replaceAllMapped(
                        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                        (match) => '${match[1]},',
                      )}',
                  TextStyle(
                    color: isCurrentLine
                        ? AppColors.softGold
                        : AppColors.mediumGray,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
        minY: 4,
        maxY: 12,
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.mediumGray,
                fontSize: 11,
              ),
        ),
      ],
    );
  }
}
