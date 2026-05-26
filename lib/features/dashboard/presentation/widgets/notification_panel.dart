import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/providers/dashboard_providers.dart';

/// Slide-out notification panel overlay.
class NotificationPanel extends ConsumerWidget {
  const NotificationPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isVisible = ref.watch(notificationPanelVisibleProvider);
    final notificationsAsync = ref.watch(dashboardNotificationsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!isVisible) return const SizedBox.shrink();

    return Stack(
      children: [
        // Backdrop
        GestureDetector(
          onTap: () {
            ref.read(notificationPanelVisibleProvider.notifier).state = false;
          },
          child: Container(
            color: Colors.black.withOpacity(0.4),
          ),
        ),
        // Panel
        Positioned(
          top: 0,
          right: 0,
          bottom: 0,
          width: MediaQuery.of(context).size.width > 400 ? 380 : MediaQuery.of(context).size.width * 0.85,
          child: Material(
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.premiumOffWhite,
            elevation: 16,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Text(
                          'Notifications',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {
                            ref
                                .read(
                                    notificationPanelVisibleProvider.notifier)
                                .state = false;
                          },
                          icon: const Icon(Icons.close),
                          iconSize: 20,
                        ),
                      ],
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                  // Notifications list
                  Expanded(
                    child: notificationsAsync.when(
                      data: (notifications) => ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        itemCount: notifications.length,
                        separatorBuilder: (_, __) => Divider(
                          height: 1,
                          indent: AppSpacing.lg,
                          endIndent: AppSpacing.lg,
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                        itemBuilder: (context, index) {
                          return _NotificationItem(
                            notification: notifications[index],
                          );
                        },
                      ),
                      loading: () => const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            SkeletonListItem(),
                            SizedBox(height: AppSpacing.md),
                            SkeletonListItem(),
                            SizedBox(height: AppSpacing.md),
                            SkeletonListItem(),
                          ],
                        ),
                      ),
                      error: (_, __) => const Center(
                        child: Text('Failed to load notifications'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({required this.notification});

  final DashboardNotification notification;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      color: notification.isRead
          ? null
          : (isDark
              ? AppColors.darkSurfaceHighest.withOpacity(0.5)
              : AppColors.warmBeige.withOpacity(0.5)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: notification.type.color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              notification.type.icon,
              size: 18,
              color: notification.type.color,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: notification.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!notification.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.softGold,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  notification.message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notification.timeAgo,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                        fontSize: 11,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
