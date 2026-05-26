import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';

/// Reusable data table widget with column sorting, row selection,
/// pagination, and search. Responsive: hides columns on mobile.
class AdminDataTable<T> extends StatefulWidget {
  const AdminDataTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.cellBuilder,
    this.onSort,
    this.onRowTap,
    this.selectable = false,
    this.selectedIds = const {},
    this.onSelectionChanged,
    this.idExtractor,
    this.pageSize = 10,
    this.searchHint,
    this.onSearchChanged,
    this.actions,
  });

  /// Column definitions.
  final List<AdminTableColumn> columns;

  /// Row data.
  final List<T> rows;

  /// Builder for cell content given a row and column index.
  final Widget Function(T row, int columnIndex) cellBuilder;

  /// Callback when a column header is tapped for sorting.
  final void Function(int columnIndex, bool ascending)? onSort;

  /// Callback when a row is tapped.
  final void Function(T row)? onRowTap;

  /// Whether rows are selectable with checkboxes.
  final bool selectable;

  /// Currently selected row IDs.
  final Set<String> selectedIds;

  /// Callback when selection changes.
  final void Function(Set<String>)? onSelectionChanged;

  /// Extracts an ID from a row for selection tracking.
  final String Function(T row)? idExtractor;

  /// Number of rows per page.
  final int pageSize;

  /// Search field hint text.
  final String? searchHint;

  /// Callback when search text changes.
  final void Function(String)? onSearchChanged;

  /// Optional action widgets (e.g., filter buttons, bulk actions).
  final List<Widget>? actions;

  @override
  State<AdminDataTable<T>> createState() => _AdminDataTableState<T>();
}

class _AdminDataTableState<T> extends State<AdminDataTable<T>> {
  int _currentPage = 0;
  int? _sortColumnIndex;
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = ResponsiveUtils.isMobile(context);

    // Filter visible columns based on screen size
    final visibleColumns = widget.columns
        .where((col) => !isMobile || !col.hideOnMobile)
        .toList();

    final totalPages = (widget.rows.length / widget.pageSize).ceil();
    final startIndex = _currentPage * widget.pageSize;
    final endIndex = (startIndex + widget.pageSize).clamp(0, widget.rows.length);
    final pageRows = widget.rows.sublist(startIndex, endIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search and actions toolbar
        if (widget.searchHint != null || widget.actions != null)
          _buildToolbar(context, isDark),
        const SizedBox(height: AppSpacing.md),

        // Table
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          child: ClipRRect(
            borderRadius: AppSpacing.borderRadiusMd,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: isMobile ? 0 : MediaQuery.sizeOf(context).width - 96,
                ),
                child: Column(
                  children: [
                    // Header
                    _buildHeader(context, visibleColumns, isDark),
                    // Rows
                    ...pageRows.map((row) =>
                        _buildRow(context, row, visibleColumns, isDark)),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Pagination
        if (totalPages > 1) ...[
          const SizedBox(height: AppSpacing.lg),
          _buildPagination(context, totalPages, isDark),
        ],
      ],
    );
  }

  Widget _buildToolbar(BuildContext context, bool isDark) {
    return Row(
      children: [
        if (widget.searchHint != null)
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                onChanged: widget.onSearchChanged,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search, size: 18),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppSpacing.borderRadiusSm,
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppSpacing.borderRadiusSm,
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (widget.actions != null) ...[
          const SizedBox(width: AppSpacing.md),
          ...widget.actions!,
        ],
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    List<AdminTableColumn> columns,
    bool isDark,
  ) {
    return Container(
      color: isDark
          ? AppColors.darkSurfaceHighest
          : AppColors.warmBeige.withOpacity(0.5),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          if (widget.selectable)
            SizedBox(
              width: 40,
              child: Checkbox(
                value: widget.selectedIds.length == widget.rows.length &&
                    widget.rows.isNotEmpty,
                onChanged: (value) {
                  if (value == true && widget.idExtractor != null) {
                    widget.onSelectionChanged?.call(
                      widget.rows.map(widget.idExtractor!).toSet(),
                    );
                  } else {
                    widget.onSelectionChanged?.call({});
                  }
                },
                activeColor: AppColors.softGold,
              ),
            ),
          ...columns.asMap().entries.map((entry) {
            final index = entry.key;
            final column = entry.value;
            return Expanded(
              flex: column.flex,
              child: InkWell(
                onTap: column.sortable
                    ? () {
                        setState(() {
                          if (_sortColumnIndex == index) {
                            _sortAscending = !_sortAscending;
                          } else {
                            _sortColumnIndex = index;
                            _sortAscending = true;
                          }
                        });
                        widget.onSort?.call(index, _sortAscending);
                      }
                    : null,
                child: Row(
                  children: [
                    Text(
                      column.title,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                    ),
                    if (column.sortable && _sortColumnIndex == index) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        _sortAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 12,
                        color: AppColors.softGold,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    T row,
    List<AdminTableColumn> columns,
    bool isDark,
  ) {
    final rowId = widget.idExtractor?.call(row);
    final isSelected = rowId != null && widget.selectedIds.contains(rowId);

    return InkWell(
      onTap: () => widget.onRowTap?.call(row),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.softGold.withOpacity(0.08)
              : Colors.transparent,
          border: Border(
            bottom: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            if (widget.selectable)
              SizedBox(
                width: 40,
                child: Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    if (rowId == null) return;
                    final newSelection = Set<String>.from(widget.selectedIds);
                    if (value == true) {
                      newSelection.add(rowId);
                    } else {
                      newSelection.remove(rowId);
                    }
                    widget.onSelectionChanged?.call(newSelection);
                  },
                  activeColor: AppColors.softGold,
                ),
              ),
            ...columns.asMap().entries.map((entry) {
              final colIndex = widget.columns.indexOf(entry.value);
              return Expanded(
                flex: entry.value.flex,
                child: widget.cellBuilder(row, colIndex),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination(
    BuildContext context,
    int totalPages,
    bool isDark,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _currentPage > 0
              ? () => setState(() => _currentPage--)
              : null,
          icon: const Icon(Icons.chevron_left, size: 20),
          color: AppColors.softGold,
        ),
        ...List.generate(
          totalPages.clamp(0, 5),
          (index) {
            final pageIndex = _currentPage < 3
                ? index
                : _currentPage + index - 2;
            if (pageIndex >= totalPages) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              child: InkWell(
                onTap: () => setState(() => _currentPage = pageIndex),
                borderRadius: AppSpacing.borderRadiusXs,
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: pageIndex == _currentPage
                        ? AppColors.softGold
                        : Colors.transparent,
                    borderRadius: AppSpacing.borderRadiusXs,
                  ),
                  child: Text(
                    '${pageIndex + 1}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: pageIndex == _currentPage
                              ? Colors.white
                              : (isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight),
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ),
            );
          },
        ),
        IconButton(
          onPressed: _currentPage < totalPages - 1
              ? () => setState(() => _currentPage++)
              : null,
          icon: const Icon(Icons.chevron_right, size: 20),
          color: AppColors.softGold,
        ),
      ],
    );
  }
}

/// Column definition for AdminDataTable.
class AdminTableColumn {
  const AdminTableColumn({
    required this.title,
    this.flex = 1,
    this.sortable = false,
    this.hideOnMobile = false,
  });

  /// Column header title.
  final String title;

  /// Flex factor for column width.
  final int flex;

  /// Whether the column supports sorting.
  final bool sortable;

  /// Whether to hide this column on mobile.
  final bool hideOnMobile;
}
