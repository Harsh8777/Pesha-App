import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/compliance_model.dart';
import '../../domain/providers/compliance_providers.dart';
import 'compliance_item_card.dart';

/// Monthly calendar view using table_calendar with colored dots
/// indicating compliance due dates.
///
/// Color coding:
/// - Red: overdue items
/// - Amber: upcoming within 7 days
/// - Green: completed items
/// - Blue: scheduled/pending items
class CalendarView extends ConsumerWidget {
  const CalendarView({
    super.key,
    this.onItemTap,
  });

  /// Callback when a compliance item card is tapped.
  final void Function(ComplianceModel)? onItemTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedDate = ref.watch(selectedDateProvider);
    final focusedMonth = ref.watch(focusedMonthProvider);
    final itemsAsync = ref.watch(complianceItemsProvider);

    return Column(
      children: [
        // Calendar widget
        Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.premiumOffWhite,
            borderRadius: AppSpacing.borderRadiusMd,
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            boxShadow: AppSpacing.shadowSm,
          ),
          child: TableCalendar<ComplianceModel>(
            firstDay: DateTime.now().subtract(const Duration(days: 365)),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: focusedMonth,
            selectedDayPredicate: (day) => isSameDay(selectedDate, day),
            onDaySelected: (selected, focused) {
              ref.read(selectedDateProvider.notifier).state = selected;
              ref.read(focusedMonthProvider.notifier).state = focused;
            },
            onPageChanged: (focused) {
              ref.read(focusedMonthProvider.notifier).state = focused;
            },
            eventLoader: (day) {
              return ref.read(complianceEventsProvider(day));
            },
            calendarStyle: CalendarStyle(
              // Today styling
              todayDecoration: BoxDecoration(
                color: AppColors.softGold.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
              // Selected day styling
              selectedDecoration: const BoxDecoration(
                color: AppColors.softGold,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: const TextStyle(
                color: AppColors.matteBlack,
                fontWeight: FontWeight.w600,
              ),
              // Default day styling
              defaultTextStyle: TextStyle(
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
              weekendTextStyle: TextStyle(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
              outsideTextStyle: TextStyle(
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiaryLight,
              ),
              // Marker styling
              markersMaxCount: 3,
              markerSize: 6,
              markerDecoration: const BoxDecoration(
                color: AppColors.info,
                shape: BoxShape.circle,
              ),
              markersAlignment: Alignment.bottomCenter,
              markerMargin: const EdgeInsets.symmetric(horizontal: 1),
            ),
            calendarBuilders: CalendarBuilders<ComplianceModel>(
              markerBuilder: (context, date, events) {
                if (events.isEmpty) return null;
                return Positioned(
                  bottom: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: events.take(3).map((event) {
                      return Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: _getEventColor(event),
                          shape: BoxShape.circle,
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              leftChevronIcon: Icon(
                Icons.chevron_left,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
              rightChevronIcon: Icon(
                Icons.chevron_right,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
              titleTextStyle: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600) ??
                  const TextStyle(),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                      ) ??
                  const TextStyle(),
              weekendStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                      ) ??
                  const TextStyle(),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Legend row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: AppColors.error, label: 'Overdue'),
              const SizedBox(width: AppSpacing.lg),
              _LegendDot(color: AppColors.warning, label: 'Due Soon'),
              const SizedBox(width: AppSpacing.lg),
              _LegendDot(color: AppColors.success, label: 'Completed'),
              const SizedBox(width: AppSpacing.lg),
              _LegendDot(color: AppColors.info, label: 'Scheduled'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        // Events for selected date
        _SelectedDateEvents(
          selectedDate: selectedDate,
          onItemTap: onItemTap,
        ),
      ],
    );
  }

  Color _getEventColor(ComplianceModel item) {
    if (item.status == ComplianceStatus.compliant) {
      return AppColors.success;
    }
    if (item.isExpired) {
      return AppColors.error;
    }
    if (item.isExpiringSoon) {
      return AppColors.warning;
    }
    return AppColors.info;
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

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
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.mediumGray,
              ),
        ),
      ],
    );
  }
}

class _SelectedDateEvents extends ConsumerWidget {
  const _SelectedDateEvents({
    required this.selectedDate,
    this.onItemTap,
  });

  final DateTime selectedDate;
  final void Function(ComplianceModel)? onItemTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(complianceEventsProvider(selectedDate));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 40,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiaryLight,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'No compliance due on this date',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiaryLight,
                  ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Due on ${_formatDate(selectedDate)}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...events.map((event) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ComplianceItemCard(
                  item: event,
                  onTap: () => onItemTap?.call(event),
                ),
              )),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
