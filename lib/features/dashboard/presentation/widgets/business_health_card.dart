import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/providers/dashboard_providers.dart';

/// Business health score card with circular progress indicator.
class BusinessHealthCard extends ConsumerWidget {
  const BusinessHealthCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(businessHealthScoreProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return healthAsync.when(
      data: (health) => PeshaCard(
        variant: PeshaCardVariant.gold,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Business Health',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        health.scoreLabel,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: health.scoreColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (health.trend != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Icon(
                              health.trend! >= 0
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              size: 14,
                              color: health.trend! >= 0
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '${health.trend! >= 0 ? '+' : ''}${health.trend!.toStringAsFixed(1)}% this month',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: health.trend! >= 0
                                        ? AppColors.success
                                        : AppColors.error,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                // Circular progress indicator
                _CircularHealthScore(
                  score: health.score,
                  maxScore: health.maxScore,
                  color: health.scoreColor,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // Breakdown indicators
            ...health.breakdown.map(
              (component) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _HealthBreakdownItem(
                  component: component,
                  isDark: isDark,
                ),
              ),
            ),
          ],
        ),
      ),
      loading: () => const PeshaCard(
        variant: PeshaCardVariant.standard,
        child: SkeletonLoader.card(height: 200),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _CircularHealthScore extends StatelessWidget {
  const _CircularHealthScore({
    required this.score,
    required this.maxScore,
    required this.color,
  });

  final int score;
  final int maxScore;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      height: 90,
      child: CustomPaint(
        painter: _CircularProgressPainter(
          progress: score / maxScore,
          color: color,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkBorder
              : AppColors.lightBorder,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
              ),
              Text(
                '/$maxScore',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  final double progress;
  final Color color;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    const strokeWidth = 8.0;

    // Background arc
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _HealthBreakdownItem extends StatelessWidget {
  const _HealthBreakdownItem({
    required this.component,
    required this.isDark,
  });

  final HealthScoreComponent component;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          component.icon,
          size: 14,
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            component.name,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
          ),
        ),
        SizedBox(
          width: 60,
          child: ClipRRect(
            borderRadius: AppSpacing.borderRadiusXs,
            child: LinearProgressIndicator(
              value: component.percentage,
              backgroundColor: isDark
                  ? AppColors.darkBorder
                  : AppColors.lightBorder,
              valueColor: AlwaysStoppedAnimation<Color>(
                component.percentage >= 0.8
                    ? AppColors.success
                    : component.percentage >= 0.6
                        ? AppColors.softGold
                        : AppColors.error,
              ),
              minHeight: 4,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '${component.score}',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
