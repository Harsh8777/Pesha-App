import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/chat_message_model.dart';

/// Styled message bubble for sent and received messages.
///
/// Sent messages use gold/dark styling, received messages use light styling.
/// Includes timestamp, read status indicators (single/double check), and
/// bubble tail for visual distinction.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isSent,
    this.showTimestamp = true,
    this.showAvatar = false,
  });

  /// The message to display.
  final ChatMessageModel message;

  /// Whether this is a sent message (current user).
  final bool isSent;

  /// Whether to show the timestamp.
  final bool showTimestamp;

  /// Whether to show the sender avatar.
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (message.isSystemMessage) {
      return _buildSystemMessage(context, isDark);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxs,
      ),
      child: Row(
        mainAxisAlignment:
            isSent ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isSent && showAvatar)
            _buildAvatar(context, isDark)
          else if (!isSent)
            const SizedBox(width: 32),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isSent ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: _getBubbleColor(isDark),
                    borderRadius: _getBubbleRadius(),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // File attachment
                      if (message.hasAttachments)
                        _buildAttachment(context, isDark),
                      // Message content
                      if (message.content.isNotEmpty &&
                          message.type != MessageType.file)
                        Text(
                          message.content,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: _getTextColor(isDark),
                                    height: 1.4,
                                  ),
                        ),
                    ],
                  ),
                ),
                // Timestamp and read status
                if (showTimestamp) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _formatTime(message.createdAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                            ),
                      ),
                      if (isSent) ...[
                        const SizedBox(width: 3),
                        _buildReadStatus(isDark),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemMessage(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.sm,
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurfaceElevated
                : AppColors.lightGray.withOpacity(0.5),
            borderRadius: AppSpacing.borderRadiusXl,
          ),
          child: Text(
            message.content,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiaryLight,
                  fontStyle: FontStyle.italic,
                ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, bool isDark) {
    return CircleAvatar(
      radius: 14,
      backgroundColor: AppColors.softGold.withOpacity(0.2),
      child: Text(
        (message.senderName ?? 'U')[0].toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.darkGold,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Widget _buildAttachment(BuildContext context, bool isDark) {
    final attachment = message.attachments.first;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: isSent
            ? Colors.white.withOpacity(0.1)
            : (isDark
                ? AppColors.darkSurface.withOpacity(0.3)
                : AppColors.warmBeige.withOpacity(0.5)),
        borderRadius: AppSpacing.borderRadiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.insert_drive_file,
            size: 20,
            color: isSent ? Colors.white70 : AppColors.softGold,
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: _getTextColor(isDark),
                        fontWeight: FontWeight.w500,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _formatFileSize(attachment.fileSize),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getTextColor(isDark).withOpacity(0.7),
                        fontSize: 10,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadStatus(bool isDark) {
    if (message.isRead) {
      return Icon(
        Icons.done_all,
        size: 14,
        color: AppColors.softGold,
      );
    }
    return Icon(
      Icons.done,
      size: 14,
      color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
    );
  }

  Color _getBubbleColor(bool isDark) {
    if (isSent) {
      return isDark ? const Color(0xFF2D2520) : const Color(0xFF1A1A1A);
    }
    return isDark ? AppColors.darkSurfaceElevated : AppColors.premiumOffWhite;
  }

  Color _getTextColor(bool isDark) {
    if (isSent) return Colors.white;
    return isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  }

  BorderRadius _getBubbleRadius() {
    if (isSent) {
      return const BorderRadius.only(
        topLeft: Radius.circular(AppSpacing.radiusMd),
        topRight: Radius.circular(AppSpacing.radiusMd),
        bottomLeft: Radius.circular(AppSpacing.radiusMd),
        bottomRight: Radius.circular(AppSpacing.radiusXs),
      );
    }
    return const BorderRadius.only(
      topLeft: Radius.circular(AppSpacing.radiusXs),
      topRight: Radius.circular(AppSpacing.radiusMd),
      bottomLeft: Radius.circular(AppSpacing.radiusMd),
      bottomRight: Radius.circular(AppSpacing.radiusMd),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
