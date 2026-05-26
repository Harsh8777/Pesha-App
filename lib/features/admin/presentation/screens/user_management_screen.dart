import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/repositories/admin_repository.dart';
import '../../domain/providers/admin_providers.dart';
import '../widgets/admin_data_table.dart';

/// User management screen with searchable, filterable user table.
///
/// Responsive: cards on mobile, table on desktop.
/// Features: search, filter by plan/status, edit/disable actions.
class UserManagementScreen extends ConsumerWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = ResponsiveUtils.isMobile(context);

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
                    // Header
                    _buildHeader(context, isDark),
                    const SizedBox(height: AppSpacing.xxl),

                    // Filters
                    _buildFilters(context, ref, isDark),
                    const SizedBox(height: AppSpacing.lg),

                    // Content
                    usersAsync.when(
                      data: (users) => isMobile
                          ? _buildMobileList(context, users, isDark)
                          : _buildDesktopTable(context, ref, users, isDark),
                      loading: () => const SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.softGold,
                          ),
                        ),
                      ),
                      error: (_, __) => const Center(
                        child: Text('Failed to load users'),
                      ),
                    ),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User Management',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Manage all registered users',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ),
        FilledButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.person_add, size: 18),
          label: const Text('Add User'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.softGold,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, WidgetRef ref, bool isDark) {
    final planFilter = ref.watch(userPlanFilterProvider);
    final statusFilter = ref.watch(userStatusFilterProvider);

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        // Search
        SizedBox(
          width: 240,
          height: 40,
          child: TextField(
            onChanged: (value) =>
                ref.read(userSearchQueryProvider.notifier).state = value,
            decoration: InputDecoration(
              hintText: 'Search users...',
              prefixIcon: const Icon(Icons.search, size: 18),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              border: OutlineInputBorder(
                borderRadius: AppSpacing.borderRadiusSm,
                borderSide: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
          ),
        ),
        // Plan filter
        _FilterChip(
          label: planFilter.isEmpty ? 'All Plans' : planFilter,
          options: const ['', 'Starter', 'Professional', 'Enterprise', 'Custom'],
          optionLabels: const [
            'All Plans',
            'Starter',
            'Professional',
            'Enterprise',
            'Custom'
          ],
          onSelected: (value) =>
              ref.read(userPlanFilterProvider.notifier).state = value,
        ),
        // Status filter
        _FilterChip(
          label: statusFilter.isEmpty ? 'All Status' : statusFilter,
          options: const ['', 'Active', 'Inactive', 'Suspended'],
          optionLabels: const [
            'All Status',
            'Active',
            'Inactive',
            'Suspended'
          ],
          onSelected: (value) =>
              ref.read(userStatusFilterProvider.notifier).state = value,
        ),
      ],
    );
  }

  Widget _buildMobileList(
    BuildContext context,
    List<AdminUser> users,
    bool isDark,
  ) {
    return Column(
      children: users.map((user) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: PeshaCard(
            variant: PeshaCardVariant.standard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.softGold.withOpacity(0.12),
                      child: Text(
                        user.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.softGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            user.company,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: user.status,
                      status: _getStatusType(user.status),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      user.plan,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.softGold,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.block_outlined, size: 18),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          color: AppColors.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDesktopTable(
    BuildContext context,
    WidgetRef ref,
    List<AdminUser> users,
    bool isDark,
  ) {
    final selectedIds = ref.watch(selectedUsersProvider);

    return AdminDataTable<AdminUser>(
      columns: const [
        AdminTableColumn(title: 'Name', flex: 2, sortable: true),
        AdminTableColumn(title: 'Company', flex: 2, sortable: true),
        AdminTableColumn(
            title: 'Plan', flex: 1, sortable: true, hideOnMobile: true),
        AdminTableColumn(title: 'Status', flex: 1, sortable: true),
        AdminTableColumn(
            title: 'Joined', flex: 1, sortable: true, hideOnMobile: true),
        AdminTableColumn(title: 'Actions', flex: 1),
      ],
      rows: users,
      selectable: true,
      selectedIds: selectedIds,
      idExtractor: (user) => user.id,
      onSelectionChanged: (ids) =>
          ref.read(selectedUsersProvider.notifier).state = ids,
      cellBuilder: (user, columnIndex) {
        switch (columnIndex) {
          case 0:
            return Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.softGold.withOpacity(0.12),
                  child: Text(
                    user.name.substring(0, 1),
                    style: const TextStyle(
                      color: AppColors.softGold,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                              fontSize: 11,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            );
          case 1:
            return Text(
              user.company,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            );
          case 2:
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: AppColors.softGold.withOpacity(0.12),
                borderRadius: AppSpacing.borderRadiusXs,
              ),
              child: Text(
                user.plan,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.softGold,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
              ),
            );
          case 3:
            return StatusBadge(
              label: user.status,
              status: _getStatusType(user.status),
            );
          case 4:
            return Text(
              '${user.joinedDate.day}/${user.joinedDate.month}/${user.joinedDate.year}',
              style: Theme.of(context).textTheme.bodySmall,
            );
          case 5:
            return Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.block_outlined, size: 16),
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  padding: EdgeInsets.zero,
                  iconSize: 16,
                  color: AppColors.error,
                ),
              ],
            );
          default:
            return const SizedBox.shrink();
        }
      },
    );
  }

  StatusType _getStatusType(String status) {
    switch (status) {
      case 'Active':
        return StatusType.success;
      case 'Inactive':
        return StatusType.neutral;
      case 'Suspended':
        return StatusType.error;
      default:
        return StatusType.neutral;
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.options,
    required this.optionLabels,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final List<String> optionLabels;
  final void Function(String) onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (context) => options.asMap().entries.map((entry) {
        return PopupMenuItem<String>(
          value: entry.value,
          child: Text(optionLabels[entry.key]),
        );
      }).toList(),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkBorder
                : AppColors.lightBorder,
          ),
          borderRadius: AppSpacing.borderRadiusSm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}
