import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/compliance_model.dart';
import '../../domain/providers/compliance_providers.dart';
import '../widgets/calendar_view.dart';
import '../widgets/compliance_filter_bar.dart';
import '../widgets/compliance_list_view.dart';
import '../widgets/smart_alert_banner.dart';

/// Main compliance calendar screen with toggle between calendar and list views.
///
/// Features a smart alert banner for critical deadlines, filter chips for
/// type and status filtering, and a toggle to switch between calendar
/// and list view modes.
class ComplianceCalendarScreen extends ConsumerWidget {
  const ComplianceCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final viewMode = ref.watch(complianceViewModeProvider);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.warmBeige,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Compliance',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Track deadlines and filings',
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
                    // View mode toggle
                    _ViewModeToggle(
                      viewMode: viewMode,
                      onChanged: (mode) => ref
                          .read(complianceViewModeProvider.notifier)
                          .state = mode,
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),
            // Smart alert banner
            SliverToBoxAdapter(
              child: SmartAlertBanner(
                onAction: () {
                  final criticalAsync = ref.read(criticalDeadlineProvider);
                  criticalAsync.whenData((item) {
                    if (item != null) {
                      context.push('/compliance/${item.id}');
                    }
                  });
                },
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.md),
            ),
            // Filter bar
            const SliverToBoxAdapter(
              child: ComplianceFilterBar(),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.lg),
            ),
            // Content based on view mode
            SliverToBoxAdapter(
              child: viewMode == ComplianceViewMode.calendar
                  ? CalendarView(
                      onItemTap: (item) =>
                          context.push('/compliance/${item.id}'),
                    )
                  : ComplianceListView(
                      onItemTap: (item) =>
                          context.push('/compliance/${item.id}'),
                    ),
            ),
            // Bottom padding
            const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.massive),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({
    required this.viewMode,
    required this.onChanged,
    required this.isDark,
  });

  final ComplianceViewMode viewMode;
  final void Function(ComplianceViewMode) onChanged;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceElevated : AppColors.lightGray,
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleButton(
            icon: Icons.calendar_month_outlined,
            isActive: viewMode == ComplianceViewMode.calendar,
            onTap: () => onChanged(ComplianceViewMode.calendar),
            isDark: isDark,
          ),
          const SizedBox(width: AppSpacing.xxs),
          _ToggleButton(
            icon: Icons.view_list_outlined,
            isActive: viewMode == ComplianceViewMode.list,
            onTap: () => onChanged(ComplianceViewMode.list),
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.isDark,
  });

  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isActive
              ? (isDark ? AppColors.darkSurface : AppColors.premiumOffWhite)
              : Colors.transparent,
          borderRadius: AppSpacing.borderRadiusXs,
          boxShadow: isActive ? AppSpacing.shadowSm : null,
        ),
        child: Icon(
          icon,
          size: 20,
          color: isActive
              ? AppColors.softGold
              : (isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiaryLight),
        ),
      ),
    );
  }
}
