import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../data/repositories/admin_repository.dart';
import '../../domain/providers/admin_providers.dart';
import '../widgets/customer_insights_card.dart';
import '../widgets/lead_funnel_chart.dart';
import '../widgets/revenue_chart.dart';
import '../widgets/service_analytics_card.dart';

/// Full analytics screen with revenue trends, MRR growth,
/// service popularity, customer acquisition, and retention metrics.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(
                  ResponsiveUtils.horizontalPadding(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, isDark),
                    const SizedBox(height: AppSpacing.xxl),

                    // MRR summary cards
                    _MrrSummaryRow(),
                    const SizedBox(height: AppSpacing.xxl),

                    // Revenue chart
                    const RevenueChart(),
                    const SizedBox(height: AppSpacing.xxl),

                    // Service popularity bar chart
                    _ServicePopularityChart(),
                    const SizedBox(height: AppSpacing.xxl),

                    // Two column: funnel + insights
                    ResponsiveBuilder(
                      mobile: Column(
                        children: const [
                          LeadFunnelChart(),
                          SizedBox(height: AppSpacing.xxl),
                          CustomerInsightsCard(),
                        ],
                      ),
                      tablet: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Expanded(child: LeadFunnelChart()),
                          SizedBox(width: AppSpacing.lg),
                          Expanded(child: CustomerInsightsCard()),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Service analytics
                    const ServiceAnalyticsCard(),
                    const SizedBox(height: AppSpacing.xxl),

                    // Retention metrics
                    _RetentionMetrics(),
                    const SizedBox(height: AppSpacing.gigantic),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Analytics',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Comprehensive business metrics and insights',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
        ),
      ],
    );
  }
}

class _MrrSummaryRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cards = [
      _MrrCard(
        title: 'MRR',
        value: '\u20B98.9L',
        change: '+8.3%',
        isPositive: true,
      ),
      _MrrCard(
        title: 'ARR',
        value: '\u20B91.07Cr',
        change: '+15.2%',
        isPositive: true,
      ),
      _MrrCard(
        title: 'ARPU',
        value: '\u20B97,150',
        change: '+3.1%',
        isPositive: true,
      ),
      _MrrCard(
        title: 'Churn Rate',
        value: '2.1%',
        change: '-0.4%',
        isPositive: true,
      ),
    ];

    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: cards[2]),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    }

    return Row(
      children: cards
          .expand((card) => [Expanded(child: card), const SizedBox(width: AppSpacing.lg)])
          .toList()
        ..removeLast(),
    );
  }
}

class _MrrCard extends StatelessWidget {
  const _MrrCard({
    required this.title,
    required this.value,
    required this.change,
    required this.isPositive,
  });

  final String title;
  final String value;
  final String change;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PeshaCard(
      variant: PeshaCardVariant.standard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(
                isPositive ? Icons.trending_up : Icons.trending_down,
                size: 14,
                color: isPositive ? AppColors.success : AppColors.error,
              ),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                change,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isPositive ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServicePopularityChart extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(serviceAnalyticsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PeshaCard(
      variant: PeshaCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Popularity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Revenue by service category',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SizedBox(
            height: 200,
            child: analyticsAsync.when(
              data: (services) => _buildBarChart(context, services, isDark),
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.softGold),
              ),
              error: (_, __) => const Center(
                child: Text('Failed to load data'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(
    BuildContext context,
    List<ServiceAnalytics> services,
    bool isDark,
  ) {
    final maxRevenue = services
        .map((s) => s.revenue)
        .reduce((a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxRevenue / 1000 * 1.2,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxRevenue / 1000 / 4,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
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
                  '${value.toInt()}K',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 10,
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                      ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < services.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      services[index].name.split(' ').first,
                      style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 9,
                                color: isDark
                                    ? AppColors.textTertiaryDark
                                    : AppColors.textTertiaryLight,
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
        barGroups: services.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.revenue / 1000,
                color: AppColors.softGold,
                width: 24,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(4),
                ),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.softGold.withOpacity(0.6),
                    AppColors.softGold,
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _RetentionMetrics extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final metrics = [
      _RetentionItem(
        label: '30-day Retention',
        value: '94.2%',
        isGood: true,
      ),
      _RetentionItem(
        label: '90-day Retention',
        value: '87.5%',
        isGood: true,
      ),
      _RetentionItem(
        label: 'Customer LTV',
        value: '\u20B985,600',
        isGood: true,
      ),
      _RetentionItem(
        label: 'NPS Score',
        value: '72',
        isGood: true,
      ),
    ];

    return PeshaCard(
      variant: PeshaCardVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Retention Metrics',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.xxl,
            runSpacing: AppSpacing.lg,
            children: metrics.map((metric) {
              return SizedBox(
                width: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      metric.value,
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: metric.isGood
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _RetentionItem {
  const _RetentionItem({
    required this.label,
    required this.value,
    required this.isGood,
  });

  final String label;
  final String value;
  final bool isGood;
}
