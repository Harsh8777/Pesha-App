import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/responsive_utils.dart';
import '../../../../shared/widgets/pesha_card.dart';
import '../../data/repositories/admin_repository.dart';
import '../../domain/providers/admin_providers.dart';

/// Notification management screen for creating notifications,
/// managing templates, sending to segments, and viewing history.
class NotificationManagementScreen extends ConsumerWidget {
  const NotificationManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(adminNotificationsProvider);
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

                    // Create notification card
                    _CreateNotificationCard(),
                    const SizedBox(height: AppSpacing.xxl),

                    // Templates section
                    _NotificationTemplates(),
                    const SizedBox(height: AppSpacing.xxl),

                    // History
                    Text(
                      'Notification History',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    notificationsAsync.when(
                      data: (notifications) =>
                          _buildHistory(context, notifications, isDark),
                      loading: () => const SizedBox(
                        height: 200,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.softGold,
                          ),
                        ),
                      ),
                      error: (_, __) => const Center(
                        child: Text('Failed to load notifications'),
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
              'Notifications',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Create and manage push notifications',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistory(
    BuildContext context,
    List<AdminNotification> notifications,
    bool isDark,
  ) {
    return Column(
      children: notifications.map((notif) {
        final readRate =
            ((notif.readCount / notif.totalSent) * 100).toStringAsFixed(1);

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
                        notif.title,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softGold.withOpacity(0.12),
                        borderRadius: AppSpacing.borderRadiusXs,
                      ),
                      child: Text(
                        notif.segment,
                        style:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.softGold,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 10,
                                ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  notif.body,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Icon(
                      Icons.send_outlined,
                      size: 12,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '${notif.totalSent} sent',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiaryLight,
                          ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Icon(
                      Icons.visibility_outlined,
                      size: 12,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '$readRate% read rate',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: AppColors.success,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      _formatTime(notif.sentAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiaryLight,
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

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _CreateNotificationCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PeshaCard(
      variant: PeshaCardVariant.gold,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Notification',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          // Title input
          TextField(
            decoration: InputDecoration(
              labelText: 'Title',
              hintText: 'Enter notification title',
              border: OutlineInputBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Body input
          TextField(
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Message',
              hintText: 'Enter notification message',
              border: OutlineInputBorder(
                borderRadius: AppSpacing.borderRadiusSm,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Segment selector
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Target Segment',
                    border: OutlineInputBorder(
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'all', child: Text('All Users')),
                    DropdownMenuItem(
                        value: 'starter', child: Text('Starter Plan')),
                    DropdownMenuItem(
                        value: 'professional',
                        child: Text('Professional Plan')),
                    DropdownMenuItem(
                        value: 'enterprise',
                        child: Text('Enterprise Plan')),
                    DropdownMenuItem(
                        value: 'custom', child: Text('Custom Segment')),
                  ],
                  onChanged: (value) {},
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.send, size: 18),
                label: const Text('Send'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.softGold,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(100, 48),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NotificationTemplates extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final templates = [
      _Template(
        name: 'Filing Reminder',
        description: 'Remind users about upcoming filing deadlines',
        icon: Icons.event_note_outlined,
      ),
      _Template(
        name: 'Payment Due',
        description: 'Alert users about pending payments',
        icon: Icons.payment_outlined,
      ),
      _Template(
        name: 'New Feature',
        description: 'Announce new features and updates',
        icon: Icons.new_releases_outlined,
      ),
      _Template(
        name: 'Promotional Offer',
        description: 'Send promotional discounts and offers',
        icon: Icons.local_offer_outlined,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Templates',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: templates.map((template) {
            return SizedBox(
              width: ResponsiveUtils.isMobile(context)
                  ? double.infinity
                  : 240,
              child: PeshaCard(
                variant: PeshaCardVariant.outlined,
                onTap: () {},
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.softGold.withOpacity(0.12),
                        borderRadius: AppSpacing.borderRadiusSm,
                      ),
                      child: Icon(
                        template.icon,
                        size: 18,
                        color: AppColors.softGold,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            template.name,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            template.description,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiaryLight,
                                  fontSize: 10,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _Template {
  const _Template({
    required this.name,
    required this.description,
    required this.icon,
  });

  final String name;
  final String description;
  final IconData icon;
}
