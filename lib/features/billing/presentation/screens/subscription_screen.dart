import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/providers/billing_providers.dart';
import '../widgets/plan_card.dart';
import '../widgets/renewal_reminder_card.dart';

/// Subscription management screen with current plan highlight,
/// plan comparison cards, and upgrade CTAs.
class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final plansAsync = ref.watch(plansProvider);
    final subscriptionAsync = ref.watch(currentSubscriptionProvider);
    final daysUntilRenewalAsync = ref.watch(daysUntilRenewalProvider);
    final billingPeriod = ref.watch(billingPeriodProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.warmBeige,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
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
                                'Subscription & Billing',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                'Manage your plan and payments',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        // Invoice history button
                        GestureDetector(
                          onTap: () => context.push('/billing/invoices'),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceElevated
                                  : AppColors.premiumOffWhite,
                              borderRadius: AppSpacing.borderRadiusSm,
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                              ),
                            ),
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Renewal reminder
            SliverToBoxAdapter(
              child: daysUntilRenewalAsync.when(
                data: (days) => subscriptionAsync.when(
                  data: (subscription) => Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.sm,
                      bottom: AppSpacing.lg,
                    ),
                    child: RenewalReminderCard(
                      daysUntilRenewal: days,
                      planName: subscription.planName,
                      amount: subscription.amount,
                      currency: subscription.currency,
                    ),
                  ),
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            // Billing period toggle
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: _BillingPeriodToggle(
                  billingPeriod: billingPeriod,
                  isDark: isDark,
                  onChanged: (period) => ref
                      .read(billingPeriodProvider.notifier)
                      .state = period,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.lg),
            ),
            // Plan cards
            SliverToBoxAdapter(
              child: plansAsync.when(
                data: (plans) => subscriptionAsync.when(
                  data: (subscription) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      children: plans.map((plan) {
                        final isCurrent =
                            plan.id == subscription.planId;
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.lg,
                          ),
                          child: PlanCard(
                            plan: plan,
                            isCurrentPlan: isCurrent,
                            showMonthly:
                                billingPeriod == BillingPeriod.monthly,
                            onSelect: isCurrent ? null : () {},
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.softGold,
                    ),
                  ),
                  error: (_, __) => const Center(
                    child: Text('Failed to load subscription'),
                  ),
                ),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.huge),
                    child: CircularProgressIndicator(
                      color: AppColors.softGold,
                    ),
                  ),
                ),
                error: (_, __) => const Center(
                  child: Text('Failed to load plans'),
                ),
              ),
            ),
            // Bottom spacing
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.gigantic),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillingPeriodToggle extends StatelessWidget {
  const _BillingPeriodToggle({
    required this.billingPeriod,
    required this.isDark,
    required this.onChanged,
  });

  final BillingPeriod billingPeriod;
  final bool isDark;
  final void Function(BillingPeriod) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightGray,
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: _PeriodTab(
              label: 'Monthly',
              isActive: billingPeriod == BillingPeriod.monthly,
              isDark: isDark,
              onTap: () => onChanged(BillingPeriod.monthly),
            ),
          ),
          Expanded(
            child: _PeriodTab(
              label: 'Annual (Save 17%)',
              isActive: billingPeriod == BillingPeriod.annual,
              isDark: isDark,
              onTap: () => onChanged(BillingPeriod.annual),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  const _PeriodTab({
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? (isDark ? AppColors.darkSurface : AppColors.premiumOffWhite)
              : Colors.transparent,
          borderRadius: AppSpacing.borderRadiusXs,
          boxShadow: isActive ? AppSpacing.shadowSm : null,
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isActive
                      ? AppColors.softGold
                      : (isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight),
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}
