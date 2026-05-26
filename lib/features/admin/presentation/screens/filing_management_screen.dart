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

/// Filing management screen showing all filings across users.
///
/// Features: bulk status update, assign to staff, filter by type/status/date.
/// Table view with sorting capabilities.
class FilingManagementScreen extends ConsumerWidget {
  const FilingManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filingsAsync = ref.watch(adminFilingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedFilings = ref.watch(selectedFilingsProvider);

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
                    _buildHeader(context, isDark, selectedFilings.length),
                    const SizedBox(height: AppSpacing.xxl),

                    // Filters
                    _buildFilters(context, ref, isDark),
                    const SizedBox(height: AppSpacing.lg),

                    // Table
                    filingsAsync.when(
                      data: (filings) =>
                          _buildTable(context, ref, filings, isDark),
                      loading: () => const SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.softGold,
                          ),
                        ),
                      ),
                      error: (_, __) => const Center(
                        child: Text('Failed to load filings'),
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

  Widget _buildHeader(BuildContext context, bool isDark, int selectedCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filing Management',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'All filings across users',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ),
        if (selectedCount > 0)
          Row(
            children: [
              Text(
                '$selectedCount selected',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.softGold,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(width: AppSpacing.md),
              FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.softGold,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Bulk Update'),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildFilters(BuildContext context, WidgetRef ref, bool isDark) {
    final typeFilter = ref.watch(filingTypeFilterProvider);
    final statusFilter = ref.watch(filingStatusFilterProvider);

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        _DropdownFilter(
          label: typeFilter.isEmpty ? 'All Types' : typeFilter,
          options: const [
            '',
            'GST Return',
            'Income Tax',
            'TDS Filing',
            'ROC Annual',
            'PF Return',
            'ESI Return',
          ],
          optionLabels: const [
            'All Types',
            'GST Return',
            'Income Tax',
            'TDS Filing',
            'ROC Annual',
            'PF Return',
            'ESI Return',
          ],
          onSelected: (value) =>
              ref.read(filingTypeFilterProvider.notifier).state = value,
        ),
        _DropdownFilter(
          label: statusFilter.isEmpty ? 'All Status' : statusFilter,
          options: const [
            '',
            'Pending',
            'In Progress',
            'Under Review',
            'Completed',
            'Overdue',
          ],
          optionLabels: const [
            'All Status',
            'Pending',
            'In Progress',
            'Under Review',
            'Completed',
            'Overdue',
          ],
          onSelected: (value) =>
              ref.read(filingStatusFilterProvider.notifier).state = value,
        ),
      ],
    );
  }

  Widget _buildTable(
    BuildContext context,
    WidgetRef ref,
    List<AdminFiling> filings,
    bool isDark,
  ) {
    final selectedFilings = ref.watch(selectedFilingsProvider);
    final isMobile = ResponsiveUtils.isMobile(context);

    if (isMobile) {
      return _buildMobileList(context, filings, isDark);
    }

    return AdminDataTable<AdminFiling>(
      columns: const [
        AdminTableColumn(title: 'Client', flex: 2, sortable: true),
        AdminTableColumn(title: 'Type', flex: 2, sortable: true),
        AdminTableColumn(title: 'Status', flex: 1, sortable: true),
        AdminTableColumn(
            title: 'Due Date', flex: 1, sortable: true, hideOnMobile: true),
        AdminTableColumn(
            title: 'Assigned To', flex: 2, hideOnMobile: true),
        AdminTableColumn(title: 'Actions', flex: 1),
      ],
      rows: filings,
      selectable: true,
      selectedIds: selectedFilings,
      idExtractor: (filing) => filing.id,
      onSelectionChanged: (ids) =>
          ref.read(selectedFilingsProvider.notifier).state = ids,
      cellBuilder: (filing, columnIndex) {
        switch (columnIndex) {
          case 0:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  filing.userName,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  filing.company,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                        fontSize: 11,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );
          case 1:
            return Text(
              filing.type,
              style: Theme.of(context).textTheme.bodySmall,
            );
          case 2:
            return StatusBadge(
              label: filing.status,
              status: _getFilingStatusType(filing.status),
            );
          case 3:
            return Text(
              '${filing.dueDate.day}/${filing.dueDate.month}/${filing.dueDate.year}',
              style: Theme.of(context).textTheme.bodySmall,
            );
          case 4:
            return Text(
              filing.assignedTo ?? 'Unassigned',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: filing.assignedTo == null
                        ? AppColors.warning
                        : null,
                    fontWeight: filing.assignedTo == null
                        ? FontWeight.w500
                        : null,
                  ),
            );
          case 5:
            return Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.person_add_outlined, size: 16),
                  tooltip: 'Assign',
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  padding: EdgeInsets.zero,
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  tooltip: 'Edit',
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            );
          default:
            return const SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildMobileList(
    BuildContext context,
    List<AdminFiling> filings,
    bool isDark,
  ) {
    return Column(
      children: filings.take(15).map((filing) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: PeshaCard(
            variant: PeshaCardVariant.standard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        filing.userName,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    StatusBadge(
                      label: filing.status,
                      status: _getFilingStatusType(filing.status),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${filing.type} - ${filing.company}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Due: ${filing.dueDate.day}/${filing.dueDate.month}/${filing.dueDate.year}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                          ),
                    ),
                    Text(
                      filing.assignedTo ?? 'Unassigned',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: filing.assignedTo == null
                                ? AppColors.warning
                                : AppColors.softGold,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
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

  StatusType _getFilingStatusType(String status) {
    switch (status) {
      case 'Completed':
        return StatusType.success;
      case 'In Progress':
        return StatusType.info;
      case 'Under Review':
        return StatusType.warning;
      case 'Overdue':
        return StatusType.error;
      case 'Pending':
      default:
        return StatusType.neutral;
    }
  }
}

class _DropdownFilter extends StatelessWidget {
  const _DropdownFilter({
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          borderRadius: AppSpacing.borderRadiusSm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}
